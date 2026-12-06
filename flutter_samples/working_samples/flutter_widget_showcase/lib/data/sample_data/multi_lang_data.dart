Map<String, String> multiLangData(){

    final Map<String, String> multiLangCode = {
      'dart': '''
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Text('Hello Flutter!');
  }
}
''',
      'csharp': '// C# code snippet',
      'c_lang': '// C code snippet',
    };

  return multiLangCode;
}