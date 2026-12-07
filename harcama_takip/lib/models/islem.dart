//veri girişi: harcama da olabilir gider de
class Islem {
  final String id;
  final double tutar;
  final String tip; //gider ya da gelir
  final String kategoriId; //boşsa kategori seçilmedi
  final String not;
  final String kaynak; //"elle", "kart","transfer "
  final String durum; //"eklendi" ya da "bekliyor"
  final DateTime tarih; //güncel tarih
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
