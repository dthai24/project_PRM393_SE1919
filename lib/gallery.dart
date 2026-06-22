import 'package:flutter/material.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Gallery', style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic)),
        backgroundColor: const Color(0xFF3D2658),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3D2658), Color(0xFF6B2F68), Color(0xFF9E3F7C)],
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // 3 cột ảnh thu nhỏ cực đẹp
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: 12, // Giả định có 12 ảnh hình đã gấp
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: const ClipRRect(
                child: Center(
                  child: Icon(Icons.star, color: Colors.amber, size: 30),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}