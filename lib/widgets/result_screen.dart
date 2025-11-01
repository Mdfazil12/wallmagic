import 'package:flutter/material.dart';
import 'dart:io';

class ResultScreen extends StatelessWidget {
  final File resultImage;

  const ResultScreen({Key? key, required this.resultImage}) : super(key: key);

  void _downloadResult(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloaded! 📥')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Magic Result'),
        backgroundColor: Colors.purple[500],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Image.file(resultImage, fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _downloadResult(context),
                    icon: const Icon(Icons.download),
                    label: const Text('Save Result'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[500],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
