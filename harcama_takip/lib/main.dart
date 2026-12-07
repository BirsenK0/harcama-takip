import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/ana_ekran.dart';
import 'services/depo.dart';
import 'tema.dart';

void main() {
  // ödeme günü gelen abonelikleri harcamalara ekle
  depo.abonelikleriIsle();
  runApp(const HarcamaUygulamasi());
}

class HarcamaUygulamasi extends StatelessWidget {
  const HarcamaUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harcama Takip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Renkler.kagit,
        colorScheme: ColorScheme.fromSeed(seedColor: Renkler.murekkep),
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
      home: const AnaEkran(),
    );
  }
}
