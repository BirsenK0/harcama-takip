import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'tema.dart';

// Birden fazla ekranda kullandığımız küçük şeyler

final _paraFormati = NumberFormat('#,##0.00', 'tr_TR');
final _tamFormat = NumberFormat('#,##0', 'tr_TR');

// 18250 -> "18.250", 279.99 -> "279,99"
String para(double tutar) {
  if (tutar == tutar.roundToDouble()) return _tamFormat.format(tutar);
  return _paraFormati.format(tutar);
}

// Türkçe büyük harf için ayrı liste, Dart 'i' harfini 'I' yapıyor
const aylarBuyuk = [
  'OCAK',
  'ŞUBAT',
  'MART',
  'NİSAN',
  'MAYIS',
  'HAZİRAN',
  'TEMMUZ',
  'AĞUSTOS',
  'EYLÜL',
  'EKİM',
  'KASIM',
  'ARALIK',
];

const aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

bool ayniGun(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// kullanıcının yazdığı "1.250,50" gibi metni sayıya çevirir
double? tutarOku(String metin) {
  final temiz = metin.trim().replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(temiz);
}

// rakamlar için daktilo fontu
// büyük rakamlar için
TextStyle rakam({
  double boyut = 15,
  FontWeight kalinlik = FontWeight.w700,
  Color renk = Renkler.murekkep,
}) {
  return GoogleFonts.getFont(
    'Bricolage Grotesque',
    fontSize: boyut,
    fontWeight: kalinlik,
    color: renk,
  );
}

// "BUGÜN", "KATEGORİ" gibi küçük gri etiketler
TextStyle etiket() {
  return GoogleFonts.jetBrainsMono(
    fontSize: 11,
    letterSpacing: 1,
    color: Renkler.gri,
  );
}

TextStyle baslik({double boyut = 20}) {
  return GoogleFonts.getFont(
    'Bricolage Grotesque',
    fontSize: boyut,
    fontWeight: FontWeight.w700,
    color: Renkler.murekkep,
  );
}
