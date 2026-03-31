import 'package:flutter/material.dart';

class DaySelectionScreen extends StatelessWidget {
  const DaySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gym')),
      body: const Center(child: Text('Gym Tab — Day Selection')),
    );
  }
}
