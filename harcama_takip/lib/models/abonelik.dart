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
}
