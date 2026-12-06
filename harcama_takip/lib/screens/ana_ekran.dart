import 'package:flutter/material.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    //deneme amaçlı tek bir harcama

    return Scaffold(
      appBar: AppBar(title: const Text('Harcamalarım')),
      //
      body: const Center(child: Text('Henüz harcama eklenmedi.')),
    );
  }
}
