import 'package:flutter/material.dart';

class favorites_page extends StatelessWidget {
  const favorites_page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: const Center(
        child: Text('Favorites'),
      ),
    );
  }
}