import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF00695C),
          inputDecorationTheme:
              const InputDecorationTheme(border: OutlineInputBorder()),
        ),
        home: const FormPage(),
      );
}

class FormPage extends StatefulWidget {
  const FormPage({super.key});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  late final Future<Map<String, dynamic>> config = rootBundle
      .loadString('assets/form.json')
      .then((s) => jsonDecode(s) as Map<String, dynamic>);
  int version = 0; // changing this rebuilds an empty form

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: config,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(body: Center(child: Text('${snap.error}')));
          }
          if (!snap.hasData) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return Scaffold(
            appBar: AppBar(title: Text(snap.data!['title'])),
            body: SafeArea(
              child: JsonForm(
                key: ValueKey(version),
                config: snap.data!,
                onReset: () => setState(() => version++),
              ),
            ),
          );
        },
      );
}

class JsonForm extends StatefulWidget {
  const JsonForm({super.key, required this.config, required this.onReset});
  final Map<String, dynamic> config;
  final VoidCallback onReset;
  @override
  State<JsonForm> createState() => _JsonFormState();
}

class _JsonFormState extends State<JsonForm> {
  final formKey = GlobalKey<FormState>();
  final values = <String, dynamic>{};
  final controllers = <String, TextEditingController>{};
  final hidden = <String>{};
  String? originalPhoto;

  TextEditingController ctrl(String key) => controllers.putIfAbsent(key, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    for (final f in widget.config['fields']) {
      if (f['type'] == 'password' || f['type'] == 'confirm') {
        hidden.add(f['key']);
      }
      if (f['type'] == 'phone') values['dialCode'] = f['codes'][0]['code'];
      if (f['type'] == 'switch' || f['type'] == 'agree') {
        values[f['key']] = false;
      }
    }
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? validateText(Map f, String? input) {
    final v = input ?? '';
    final label = f['label'];
    if (f['type'] == 'confirm') {
      if (v.isEmpty) return 'Confirm your password';
      return v == ctrl(f['match']).text ? null : 'Passwords do not match';
    }
    if (v.trim().isEmpty) {
      return f['required'] == true ? 'Enter $label' : null;
    }
    if (f['type'] == 'name' && !RegExp(r"^[A-Za-z][A-Za-z '\-]*$").hasMatch(v)) {
      return 'Use letters only';
    }
    if (f['type'] == 'email' &&
        !RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)*\.[A-Za-z]{2,}$').hasMatch(v)) {
      return 'Enter a valid email';
    }
    if (f['type'] == 'password') {
      final strong =
          RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9])\S+$');
      if (v.length < f['minLength'] || !strong.hasMatch(v)) {
        return '${f['minLength']}-${f['maxLength']} characters with upper, lower, number and symbol';
      }
    }
    return null;
  }

  Widget textField(Map f, {TextCapitalization caps = TextCapitalization.none}) {
    final key = f['key'] as String;
    final secret = f['type'] == 'password' || f['type'] == 'confirm';
    final comment = f['type'] == 'comment';
    final max = f['maxLength'] ??
        (secret
            ? (widget.config['fields'] as List)
                .firstWhere((x) => x['key'] == f['match'])['maxLength']
            : null);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: ctrl(key),
        maxLength: max,
        maxLines: comment ? 4 : 1,
        obscureText: hidden.contains(key),
        textCapitalization: caps,
        keyboardType: f['type'] == 'email'
            ? TextInputType.emailAddress
            : comment
                ? TextInputType.multiline
                : TextInputType.text,
        decoration: InputDecoration(
          labelText: f['label'],
          errorMaxLines: 3,
          suffixIcon: secret
              ? IconButton(
                  icon: Icon(hidden.contains(key)
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () => setState(() =>
                      hidden.contains(key) ? hidden.remove(key) : hidden.add(key)),
                )
              : null,
        ),
        validator: (v) => validateText(f, v),
        onSaved: (v) => values[key] = v?.trim(),
      ),
    );
  }

  Widget group(String label, FormFieldState state, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: InputDecorator(
          decoration:
              InputDecoration(labelText: label, errorText: state.errorText),
          child: child,
        ),
      );

  Future<void> crop(FormFieldState<String> state, String path) async {
    final result = await ImageCropper().cropImage(
      sourcePath: path,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: 'Edit photo', lockAspectRatio: false),
        IOSUiSettings(title: 'Edit photo'),
      ],
    );
    if (result == null || !mounted) return;
    originalPhoto = path;
    state.didChange(result.path);
  }

  Future<void> pick(FormFieldState<String> state, ImageSource source) async {
    try {
      final file = await ImagePicker()
          .pickImage(source: source, maxWidth: 1600, imageQuality: 90);
      if (file != null && mounted) await crop(state, file.path);
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not get the photo: ${e.message ?? e.code}')));
    }
  }

  Widget buildField(Map f) {
    final String key = f['key'], label = f['label'];
    final isRequired = f['required'] == true;
    switch (f['type']) {
      case 'name':
        return Column(children: [
          for (final p in f['parts'])
            textField({...p, 'type': 'name'}, caps: TextCapitalization.words),
        ]);
      case 'comment' || 'email' || 'password' || 'confirm':
        return textField(f);
      case 'radio':
        return FormField<String>(
          validator: (v) => isRequired && v == null ? 'Select $label' : null,
          onSaved: (v) => values[key] = v,
          builder: (s) => group(
            label,
            s,
            RadioGroup<String>(
              groupValue: s.value,
              onChanged: s.didChange,
              child: Column(children: [
                for (final String o in f['options'])
                  RadioListTile<String>(value: o, title: Text(o)),
              ]),
            ),
          ),
        );
      case 'date':
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextFormField(
            controller: ctrl(key),
            readOnly: true,
            decoration: InputDecoration(
                labelText: label,
                suffixIcon: const Icon(Icons.calendar_today)),
            validator: (v) => isRequired && v!.isEmpty ? 'Select $label' : null,
            onSaved: (v) => values[key] = v,
            onTap: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(ctrl(key).text) ?? DateTime(2000),
                firstDate: DateTime(1900),
                lastDate: now,
              );
              if (d != null && mounted) {
                ctrl(key).text = d.toIso8601String().split('T').first;
              }
            },
          ),
        );
      case 'phone':
        final List codes = f['codes'];
        final rule = codes.firstWhere((c) => c['code'] == values['dialCode']);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 140,
              child: DropdownButtonFormField<String>(
                initialValue: values['dialCode'],
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Code'),
                items: [
                  for (final c in codes)
                    DropdownMenuItem<String>(
                        value: c['code'],
                        child: Text('${c['country']} ${c['code']}')),
                ],
                onChanged: (v) => setState(() => values['dialCode'] = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: ctrl(key),
                maxLength: rule['max'],
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration:
                    InputDecoration(labelText: label, errorMaxLines: 2),
                validator: (v) {
                  if (v!.isEmpty) return isRequired ? 'Enter $label' : null;
                  return v.length < rule['min'] || v.length > rule['max']
                      ? 'Enter ${rule['min']} digits'
                      : null;
                },
                onSaved: (v) => values[key] = v,
              ),
            ),
          ]),
        );
      case 'dropdown':
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: InputDecoration(labelText: label),
            items: [
              for (final String o in f['options'])
                DropdownMenuItem(value: o, child: Text(o)),
            ],
            onChanged: (_) {},
            validator: (v) => isRequired && v == null ? 'Select $label' : null,
            onSaved: (v) => values[key] = v,
          ),
        );
      case 'checkboxes':
        return FormField<Set<String>>(
          initialValue: const {},
          validator: (v) =>
              isRequired && v!.isEmpty ? 'Select at least one service' : null,
          onSaved: (v) => values[key] = v!.toList(),
          builder: (s) => group(
            label,
            s,
            Column(children: [
              for (final String o in f['options'])
                CheckboxListTile(
                  title: Text(o),
                  value: s.value!.contains(o),
                  onChanged: (on) => s.didChange(
                      on! ? {...s.value!, o} : ({...s.value!}..remove(o))),
                ),
            ]),
          ),
        );
      case 'photo':
        return FormField<String>(
          validator: (v) => isRequired && v == null ? 'Add a photo' : null,
          onSaved: (v) => values[key] = v,
          builder: (s) => group(
            label,
            s,
            Column(children: [
              GestureDetector(
                onTap: () async {
                  final source = await showModalBottomSheet<ImageSource>(
                    context: context,
                    builder: (c) => SafeArea(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        ListTile(
                            leading: const Icon(Icons.photo_camera),
                            title: const Text('Camera'),
                            onTap: () => Navigator.pop(c, ImageSource.camera)),
                        ListTile(
                            leading: const Icon(Icons.photo_library),
                            title: const Text('Gallery'),
                            onTap: () => Navigator.pop(c, ImageSource.gallery)),
                      ]),
                    ),
                  );
                  if (source != null && mounted) await pick(s, source);
                },
                child: Container(
                  width: 180,
                  height: 180,
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: Border.all(
                        color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: s.value == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Icon(Icons.person, size: 80),
                              Text('Tap to add photo'),
                            ])
                      : Image.file(File(s.value!), fit: BoxFit.contain),
                ),
              ),
              Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                        onPressed: () => pick(s, ImageSource.camera),
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Camera')),
                    OutlinedButton.icon(
                        onPressed: () => pick(s, ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Gallery')),
                    FilledButton.tonalIcon(
                        onPressed: s.value == null
                            ? null
                            : () => crop(s, originalPhoto!),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit photo')),
                  ]),
            ]),
          ),
        );
      case 'agree':
        return FormField<bool>(
          initialValue: false,
          validator: (v) => v == true ? null : 'Accept the terms to continue',
          onSaved: (v) => values[key] = v,
          builder: (s) => CheckboxListTile(
            title: Text(label),
            subtitle: s.hasError
                ? Text(s.errorText!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error))
                : null,
            controlAffinity: ListTileControlAffinity.leading,
            value: s.value,
            onChanged: s.didChange,
          ),
        );
      case 'switch':
        return SwitchListTile(
          title: Text(label),
          value: values[key],
          onChanged: (v) => setState(() => values[key] = v),
        );
      default:
        return Text('Unknown field type: ${f['type']}');
    }
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fix the highlighted fields')));
      return;
    }
    formKey.currentState!.save();
    final output = Map.of(values)
      ..remove('password')
      ..remove('confirmPassword');
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Registration submitted'),
        content: SingleChildScrollView(
            child: Text(const JsonEncoder.withIndent('  ').convert(output))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(children: [
            for (final f in widget.config['fields']) buildField(f),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: widget.onReset,
                      child: Text(widget.config['cancel']))),
              const SizedBox(width: 12),
              Expanded(
                  child: FilledButton(
                      onPressed: submit,
                      child: Text(widget.config['submit']))),
            ]),
          ]),
        ),
      );
}
