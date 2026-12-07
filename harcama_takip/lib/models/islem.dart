// Bir para hareketi: harcama da olabilir gelir de
class Islem {
  final String id;
  final double tutar;
  final String tip;        // "gider" ya da "gelir"
  final String kategoriId; // boşsa kategori seçilmemiş demek
  final DateTime tarih;
  final String not;
  final String kaynak;     // "elle", "kart", "transfer" ya da "abonelik"
  final String durum;      // "eklendi" ya da "bekliyor"

  Islem({
    required this.id,
    required this.tutar,
    required this.tip,
    required this.tarih,
    this.kategoriId = '',
    this.not = '',
    this.kaynak = 'elle',
    this.durum = 'eklendi',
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
    };
  }

  // Firebase'den okurken
  factory Islem.fromMap(String id, Map<String, dynamic> map) {
    return Islem(
      id: id,
      tutar: (map['tutar'] as num).toDouble(), // 150 gibi tam sayılar int gelebiliyor
      tip: map['tip'] ?? 'gider',
      tarih: DateTime.parse(map['tarih']),
      kategoriId: map['kategoriId'] ?? '',
      not: map['not'] ?? '',
      kaynak: map['kaynak'] ?? 'elle',
      durum: map['durum'] ?? 'eklendi',
    );
  }
}
