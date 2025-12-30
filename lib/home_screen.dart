import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:object_detection/object_painter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? pickedImg;
  ObjectDetector? detector;
  List<DetectedObject> objects = [];
  Size? imgSize;

  void detectObject() async {
    InputImage inputImage = InputImage.fromFilePath(pickedImg!.path);
    objects = await detector!.processImage(inputImage);
    if (objects.isEmpty) {
      print('No object detected=================================>');
    }

    for (DetectedObject obj in objects) {
      print('Tracking ID=============================> ${obj.trackingId}');

      for (Label label in obj.labels) {
        print('Label: ${label.text}');
      }
    }

    setState(() {});
  }

  @override
  void initState() {
    detector = ObjectDetector(
      options: ObjectDetectorOptions(
        mode: DetectionMode.single,
        classifyObjects: true,
        multipleObjects: true,
      ),
    );
    super.initState();
  }

  @override
  void dispose() {
    detector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Object Detection App'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              final result = await ImagePicker().pickImage(
                source: ImageSource.gallery,
              );
              if (result != null) {
                pickedImg = File(result.path);
                final image = await decodeImageFromList(
                  pickedImg!.readAsBytesSync(),
                );
                imgSize = Size(image.width.toDouble(), image.height.toDouble());
                objects.clear();
                setState(() {});
              }
            },
            icon: Icon(Icons.add),
          ),
        ],
      ),

      body: Column(
        children: [
          pickedImg == null
              ? SizedBox()
              : FittedBox(
                  child: SizedBox(
                    height: imgSize!.height,
                    width: imgSize!.width,
                    child: Stack(
                      children: [
                        Image.file(pickedImg!),
                        CustomPaint(
                          size: imgSize!,
                          painter: ObjectPainter(objects, imgSize!),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 50,),
                Text('Press the button to detect objects in the image' , style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                SizedBox(height: 50,),
         Center(
           child: ElevatedButton.icon(
             onPressed: () {
               detectObject();
             },
             icon: Icon(Icons.center_focus_strong, color: Colors.white),
             label: Text(
               'Detect Object',
               style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
             ),
             style: ElevatedButton.styleFrom(
               padding: EdgeInsets.symmetric(horizontal: 22, vertical: 14),
               backgroundColor: Colors.deepPurple,
               elevation: 5,
               shape: RoundedRectangleBorder(
                 borderRadius: BorderRadius.circular(12),
               ),
             ),
           ),
         )

        ],
      ),
    );
  }
}
