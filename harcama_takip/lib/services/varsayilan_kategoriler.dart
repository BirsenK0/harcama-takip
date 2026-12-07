import '../models/kategori.dart';

// Uygulama ilk açıldığında veritabanına eklenecek kategoriler.
// Sonradan Kategoriler ekranından değiştirilebilir.
final List<Kategori> varsayilanKategoriler = [
  // giderler
  Kategori(id: 'birsen', ad: 'Birsen <3', renk: 0xFFF06595, tip: 'gider'),
  Kategori(id: 'aile', ad: 'Aile', renk: 0xFF0B7A5C, tip: 'gider'),
  Kategori(id: 'market', ad: 'Market', renk: 0xFF2F6FEB, tip: 'gider'),
  Kategori(id: 'yeme_icme', ad: 'Yeme-İçme', renk: 0xFFE8590C, tip: 'gider'),
  Kategori(id: 'ulasim', ad: 'Ulaşım', renk: 0xFF0F9D76, tip: 'gider'),
  Kategori(id: 'faturalar', ad: 'Faturalar', renk: 0xFF7048E8, tip: 'gider'),
  Kategori(id: 'giyim', ad: 'Giyim', renk: 0xFF9C3D54, tip: 'gider'),
  Kategori(id: 'diger_gider', ad: 'Diğer', renk: 0xFF9A9A9A, tip: 'gider'),
  Kategori(
    id: 'ek_is_zarar',
    ad: 'Ek Gelir/Zarar',
    renk: 0xFF5F5F5F,
    tip: 'gider',
  ),
  // gelirler
  Kategori(id: 'maas', ad: 'Maaş', renk: 0xFF2F6FEB, tip: 'gelir'),
  Kategori(id: 'ek_gelir', ad: 'Ek Gelir', renk: 0xFFE8590C, tip: 'gelir'),
  Kategori(id: 'diger_gelir', ad: 'Diğer', renk: 0xFF9A9A9A, tip: 'gelir'),
];
