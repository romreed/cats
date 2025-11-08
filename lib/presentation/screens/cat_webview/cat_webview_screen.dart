import 'dart:io';
import 'package:flutter/material.dart';

class CatWebViewScreen extends StatelessWidget {
  final String path;

  const CatWebViewScreen({
    super.key,
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    final file = File(path);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browser Cat Viewer'),
      ),
      body: file.existsSync()
          ? Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.file(
                  file,
                  fit: BoxFit.contain,
                ),
              ),
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Local file not found'),
                ],
              ),
            ),
    );
  }
}
