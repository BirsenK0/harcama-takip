// Bir para hareketi: harcama da olabilir gelir de
class Islem {
  final String id;
  final double tutar;
  final String tip; // "gider" ya da "gelir"
  final String kategoriId; // boşsa kategori seçilmemiş demek
  final DateTime tarih;
  final String not;
  final String kaynak; // "elle", "kart", "transfer" ya da "abonelik"
  final String durum; // "eklendi" ya da "bekliyor"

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
}
