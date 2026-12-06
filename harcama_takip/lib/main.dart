import 'package:flutter/material.dart';

import 'screens/ana_ekran.dart';

void main() {
  runApp(const HarcamaUygulamasi());
}

class HarcamaUygulamasi extends StatelessWidget {
  const HarcamaUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harcama Takip',
      debugShowCheckedModeBanner: false,
      home: const AnaEkran(),
    );
  }
}
