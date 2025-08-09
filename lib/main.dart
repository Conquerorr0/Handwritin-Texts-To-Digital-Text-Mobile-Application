import 'package:flutter/material.dart';

import 'features/ocr/application/ocr_controller.dart';
import 'features/ocr/data/vision_service.dart';
import 'features/ocr/presentation/pages/ocr_page.dart';

/// Giriş noktası
void main() {
  final controller = OcrController(VisionService());
  runApp(MyApp(controller: controller));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.controller});
  final OcrController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vision OCR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: FutureBuilder(
        future: controller.init(),
        builder: (context, _) => OcrPage(controller: controller),
      ),
    );
  }
}
