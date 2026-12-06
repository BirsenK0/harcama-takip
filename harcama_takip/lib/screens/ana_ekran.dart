import 'package:flutter/material.dart';

import '../models/harcama.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    //deneme amaçlı tek bir harcama
    final deneme = Harcama(
      id: '1',
      tutar: 279.99,
      kategori: 'Online Alışveriş',
      tarih: DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Harcamalarım')),
      //
      body: Center(child: Text('${deneme.kategori} - ${deneme.tutar} TL')),
    );
  }
}
