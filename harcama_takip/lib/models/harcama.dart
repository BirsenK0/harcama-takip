class Harcama {
  final String id;
  final double tutar;
  final String kategori;
  final DateTime tarih;
  final String not;
  final String tur; //kart ya da transfer
  final String durum; //eklendi ya da bekliyor

  Harcama({
    required this.id,
    required this.tutar,
    required this.kategori,
    required this.tarih,
    this.not = '',
    this.tur = 'kart',
    this.durum = 'eklendi',
  });
}
