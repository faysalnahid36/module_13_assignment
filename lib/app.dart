import 'package:flutter/material.dart';
import 'home.dart';
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Always return a widget here
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: home(),
    );
  }
}