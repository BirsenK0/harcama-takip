// Her ay belli bir günde kesilen ödeme (Netflix, Spotify gibi)
class Abonelik {
  final String id;
  final String ad;
  final double tutar;
  final int gun; // ayın kaçında ödeniyor, 1-31

  Abonelik({
    required this.id,
    required this.ad,
    required this.tutar,
    required this.gun,
  });

  Map<String, dynamic> toMap() {
    return {'ad': ad, 'tutar': tutar, 'gun': gun};
  }

  factory Abonelik.fromMap(String id, Map<String, dynamic> map) {
    return Abonelik(
      id: id,
      ad: map['ad'] ?? '',
      tutar: (map['tutar'] as num).toDouble(),
      gun: map['gun'] ?? 1,
    );
  }
}
