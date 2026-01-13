// FILE: lib/screens/interactive_diagram_screen.dart

import 'package:flutter/material.dart';
import 'photosynthesis_learning_advanced.dart';


class InteractiveDiagramScreen extends StatelessWidget {
  final String chapterTitle;
  const InteractiveDiagramScreen({
    Key? key,
    required this.chapterTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photosynthesis Learning',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const PhotosynthesisLearningAdvanced(),
    );
  }
}


