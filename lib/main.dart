import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/post_generator_screen.dart';

void main() {
  runApp(const PostIGApp());
}

class PostIGApp extends StatelessWidget {
  const PostIGApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Post IG Generator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const PostGeneratorScreen(),
    );
  }
}
