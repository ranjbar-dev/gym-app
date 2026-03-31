// TODO: App entry point — MultiProvider setup + runApp
import 'package:flutter/material.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'GymTracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('GymTracker — Skeleton')),
      ),
    ),
  );
}
