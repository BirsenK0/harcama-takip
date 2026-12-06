import 'package:flutter/material.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Harcamalarım')),
      //
      body: const Center(child: Text('Henüz Harcama yok')),
    );
  }
}
