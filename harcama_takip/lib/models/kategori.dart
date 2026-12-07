//kullanıcının kendi ekleyip düzenleyebileceği kategoriler
class Kategori {
  final String id;
  final String ad;
  final int renk; //renk kodu
  final String tip; //gider ya da gelir

  Kategori({
    required this.id,
    required this.ad,
    required this.renk,
    required this.tip,
  });
}
