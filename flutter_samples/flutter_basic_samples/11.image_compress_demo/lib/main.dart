import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  File? imageFile;
  final imagePicker = ImagePicker();
  late File _imageFile;

  Future<void> showPictureDialog() async {
    await showDialog<void>(
        context: context,
        builder: (BuildContext context) {
          return SimpleDialog(
            title: const Text('Select Action'),
            children: [
              SimpleDialogOption(
                onPressed: () {
                  getFromCamera();
                  Navigator.of(context).pop();
                },
                child: const Text('Open Camera'),
              ),
              SimpleDialogOption(
                onPressed: () {
                  getFromGallery();
                  Navigator.of(context).pop();
                },
                child: const Text('Open Gallery'),
              ),
            ],
          );
        });
  }

  // get from gallery
  getFromGallery() async {
    Future<String?>  newPath  = getAndroidDataPath();
    String newStringPath = (await newPath) ?? '';

    final pickedFile = await imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      maxHeight: 1800,
    );
    if (pickedFile != null) {
      File? outFile = await compressAndSaveImage(pickedFile, newStringPath);
      if(outFile!=null){
        setState(() {
          imageFile = File(pickedFile.path);
        });
      }else{
        SnackBar(
          content: Text('Failed to compressed file)'),
        );
      }
    }
  }

  // get from camera
  getFromCamera() async {
    Future<String?>  newPath = getInternalAppPath();
    String newStringPath = (await newPath) ?? '';

    final pickedFile = await imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1800,
      maxHeight: 1800,
    );
    if (pickedFile != null) {
      File? outFile = await compressAndSaveImage(pickedFile, newStringPath);
      if(outFile!=null){
        setState(() {
          imageFile = File(pickedFile.path);
        });
      }else{
        SnackBar(
          content: Text('Failed to compressed file)'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('Permissions Demo'),
            Container(
              margin: const EdgeInsets.all(20),
              width: MediaQuery.sizeOf(context).width,
              height: 250,
              child: DottedBorder(
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(12),
                  color: Colors.blueGrey,
                  strokeWidth: 1,
                  dashPattern: const [5, 5],
                  child: SizedBox.expand(
                    child: FittedBox(
                      child: imageFile != null
                          ? Image.file(File(imageFile!.path),
                          fit: BoxFit.cover)
                          : const Icon(
                        Icons.image_outlined,
                        color: Colors.blueGrey,
                      ),
                    ),
                  )),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showPictureDialog,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<String> getInternalAppPath() async {
    // Returns: /data/user/0/<package_name>/app_flutter
    final Directory appDocDir = await getApplicationDocumentsDirectory();
    return appDocDir.path;
  }

  Future<String?> getAndroidDataPath() async {
    // Returns: /storage/emulated/0/Android/data/<package_name>/files
    final Directory? externalDir = await getExternalStorageDirectory();
    return externalDir?.path;
  }

  Future<File?> compressAndSaveImage(XFile sourceFile, String folderName) async {
    // 1. Get the base app directory and create the target folder
    final Directory baseDir = await getApplicationDocumentsDirectory();
    final Directory targetDir = Directory(p.join(baseDir.path, folderName));

    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    // 2. Define the output file path (must end in .jpg, .png, or .webp)
    final String fileName = 'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String targetPath = p.join(targetDir.path, fileName);

    // 3. Compress and save directly to the target path
    final XFile? result = await FlutterImageCompress.compressAndGetFile(
      sourceFile.path,
      targetPath,
      quality: 80, // 0 to 100 (lower = smaller file size)
      minWidth: 1080, // Optional: resize dimensions to save more space
      minHeight: 1080,
      format: CompressFormat.jpeg,
    );

    return result != null ? File(result.path) : null;
  }

}
