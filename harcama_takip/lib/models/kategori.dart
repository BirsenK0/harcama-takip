// Kullanıcının kendi ekleyip düzenleyebildiği kategoriler
class Kategori {
  final String id;
  final String ad;
  final int renk; // renk kodu, örn. 0xFF2F6FEB
  final String tip; // "gider" ya da "gelir"

  Kategori({
    required this.id,
    required this.ad,
    required this.renk,
    required this.tip,
  });

  Map<String, dynamic> toMap() {
    return {'ad': ad, 'renk': renk, 'tip': tip};
  }

  factory Kategori.fromMap(String id, Map<String, dynamic> map) {
    return Kategori(
      id: id,
      ad: map['ad'] ?? '',
      renk: map['renk'] ?? 0xFF9A9A9A,
      tip: map['tip'] ?? 'gider',
    );
  }
}
