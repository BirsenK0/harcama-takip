// Bir para hareketi: harcama da olabilir gelir de
class Islem {
  final String id;
  final double tutar;
  final String tip; // "gider", "gelir" ya da virman
  final String kategoriId; // boşsa kategori seçilmemiş demek
  final DateTime tarih;
  final String not;
  final String kaynak; // "elle", "kart", "transfer" ya da "abonelik"
  final String durum; // "eklendi" ya da "bekliyor"
  final String hesapId; // hangi karttan, boşsa kartsız
  final String hedefHesapId; // sadece virmanda: hangi karta gitti
  Islem({
    required this.id,
    required this.tutar,
    required this.tip,
    required this.tarih,
    this.kategoriId = '',
    this.not = '',
    this.kaynak = 'elle',
    this.durum = 'eklendi',
    this.hesapId = '',
    this.hedefHesapId = '',
  });

  // Firebase'e kaydederken
  Map<String, dynamic> toMap() {
    return {
      'tutar': tutar,
      'tip': tip,
      'kategoriId': kategoriId,
      'tarih': tarih.toIso8601String(),
      'not': not,
      'kaynak': kaynak,
      'durum': durum,
      'hesapId': hesapId,
      'hedefHesapId': hedefHesapId,
    };
  }

  // Firebase'den okurken
  factory Islem.fromMap(String id, Map<String, dynamic> map) {
    return Islem(
      id: id,
      tutar: (map['tutar'] as num)
          .toDouble(), // 150 gibi tam sayılar int gelebiliyor
      tip: map['tip'] ?? 'gider',
      tarih: DateTime.parse(map['tarih']),
      kategoriId: map['kategoriId'] ?? '',
      not: map['not'] ?? '',
      kaynak: map['kaynak'] ?? 'elle',
      durum: map['durum'] ?? 'eklendi',
      hesapId: map['hesapId'] ?? '',
      hedefHesapId: map['hedefHesapId'] ?? '',
    );
  }
}
