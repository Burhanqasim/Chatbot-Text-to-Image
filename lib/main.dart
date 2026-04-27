import 'package:flutter/material.dart';
import 'package:wtf_text_to_image/image_generation_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: ImageGenerationScreen(),
    );
  }
}

// apiKey = "sk-OpQVH7MeHbBp49ADBXtCWJUrBMACW2k2KUvOONJju38u1wyi";