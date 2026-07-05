import 'package:flutter/material.dart';

class WayraApp extends StatelessWidget {
  const WayraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text(
            "WAYRA FUNZIONA",
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}