import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
//import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:get/get.dart';

class ReviewSignaturePage extends StatelessWidget {
  final Uint8List signature;
  const ReviewSignaturePage({Key? key, required this.signature})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.teal,
        appBar: AppBar(
          backgroundColor: Colors.teal,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.close),
          ),
          actions: [
            IconButton(
              onPressed: () => saveSignature(context),
              icon: const Icon(Icons.save),
            ),
          ],
          centerTitle: true,
          title: const Text('Save Signature'),
        ),
        body: Center(
          child: Image.memory(signature),
        ));
  }

  Future? saveSignature(BuildContext context) async {
    final status = await Permission.storage.status;

    if (!status.isGranted) {
      await Permission.storage.request();
    }

    //making signature name unique
    final time = DateTime.now().toIso8601String().replaceAll('.', ':');
    final name = 'signature_$time';
    print(name);

    final result = saveImage(signature);
    if(!result.isNull){
      Navigator.pop(context);
         Get.snackbar('Success', 'Signature saved to device',
             backgroundColor: Colors.white, colorText: Colors.green);
    }else{
      Get.snackbar('Success', 'Signature saved to device',
             backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  //Save to App Storage (Internal/Temporary)
  Future<File> saveUint8ListToFile(Uint8List imageBytes, String fileName) async {
    // Get the app's documents directory (or use getTemporaryDirectory() for cache)
    final directory = await getApplicationDocumentsDirectory();

    // Create the file path
    final filePath = '${directory.path}/$fileName.png';
    final file = File(filePath);

    // Write the bytes to the file
    return await file.writeAsBytes(imageBytes);
  }

  //Save to the Device Photo Gallery
  Future<String> saveImage(Uint8List bytes) async {
    String path = "";
    int timestampSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    try {
      Directory root = await getTemporaryDirectory();
      String directoryPath = '${root.path}/appName';
      // Create the directory if it doesn't exist
      await Directory(directoryPath).create(recursive: true);
      String filePath = '$directoryPath/$timestampSec.jpg';
      final file = await File(filePath).writeAsBytes(bytes);
      path = file.path;
    } catch (e) {
      debugPrint(e.toString());
    }
    return path;
  }

}
