import '../models/kategori.dart';

// Uygulama ilk açıldığında veritabanına eklenecek kategoriler.
// Sonradan Kategoriler ekranından değiştirilebilir.
final List<Kategori> varsayilanKategoriler = [
  // giderler
  Kategori(id: 'birsen', ad: 'Birsen <3', renk: 0xFFF06595, tip: 'gider'),
  Kategori(id: 'market', ad: 'Market', renk: 0xFF2F6FEB, tip: 'gider'),
  Kategori(id: 'yeme_icme', ad: 'Yeme-İçme', renk: 0xFFE8590C, tip: 'gider'),
  Kategori(id: 'ulasim', ad: 'Ulaşım', renk: 0xFF0F9D76, tip: 'gider'),
  Kategori(id: 'faturalar', ad: 'Faturalar', renk: 0xFF7048E8, tip: 'gider'),
  Kategori(id: 'giyim', ad: 'Giyim', renk: 0xFFD6336C, tip: 'gider'),
  Kategori(
    id: 'abonelikler',
    ad: 'Abonelikler',
    renk: 0xFF1098AD,
    tip: 'gider',
  ),
  Kategori(id: 'diger_gider', ad: 'Diğer', renk: 0xFF9A9A9A, tip: 'gider'),

  // gelirler
  Kategori(id: 'maas', ad: 'Maaş', renk: 0xFF2F6FEB, tip: 'gelir'),
  Kategori(id: 'aile', ad: 'Aile', renk: 0xFF0B7A5C, tip: 'gelir'),
  Kategori(id: 'ek_is', ad: 'Ek iş', renk: 0xFFE8590C, tip: 'gelir'),
  Kategori(id: 'diger_gelir', ad: 'Diğer', renk: 0xFF9A9A9A, tip: 'gelir'),
];

// sonradan eklenenler. eski hesaplarda yoksa depo kendisi ekliyor
final List<Kategori> ekKategoriler = [
  Kategori(id: 'kayit_disi', ad: 'Kayıt dışı', renk: 0xFF9A948A, tip: 'gider'),
  Kategori(
    id: 'banka_ucreti',
    ad: 'Banka ücreti',
    renk: 0xFFA8432A,
    tip: 'gider',
  ),
];
