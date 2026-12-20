// Kullanıcının kendi eklediği kart ya da cüzdan (Nakit gibi)
class Hesap {
  final String id;
  final String ad; // "TEB kartım", "Nakit"
  final int renk; // kartın rengi
  final String son4; // kartın son 4 hanesi, SMS eşleştirmesi için. boş olabilir
  final double baslangicBakiye; // kart eklenirken girilen bakiye
  final DateTime sonGuncelleme; // en son ne zaman bankayla karşılaştırıldı

  Hesap({
    required this.id,
    required this.ad,
    required this.renk,
    required this.baslangicBakiye,
    required this.sonGuncelleme,
    this.son4 = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'ad': ad,
      'renk': renk,
      'son4': son4,
      'baslangicBakiye': baslangicBakiye,
      'sonGuncelleme': sonGuncelleme.toIso8601String(),
    };
  }

  factory Hesap.fromMap(String id, Map<String, dynamic> map) {
    return Hesap(
      id: id,
      ad: map['ad'] ?? '',
      renk: map['renk'] ?? 0xFF1F5A4A,
      son4: map['son4'] ?? '',
      baslangicBakiye: (map['baslangicBakiye'] as num? ?? 0).toDouble(),
      sonGuncelleme: DateTime.parse(map['sonGuncelleme']),
    );
  }
}
