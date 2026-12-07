import 'package:flutter/foundation.dart';
import '../models/abonelik.dart';
import '../models/islem.dart';
import '../models/kategori.dart';
import 'varsayilan_kategoriler.dart';

// Uygulamanın bütün verisi burada duruyor.
// Şimdilik hafızada, sayfa yenilenince sıfırlanır.
// Firebase'e geçince sadece bu dosyanın içi değişecek, ekranlar aynı kalacak.
class Depo extends ChangeNotifier {
  final List<Islem> islemler = [];
  final List<Kategori> kategoriler = List.of(varsayilanKategoriler);
  final List<Abonelik> abonelikler = [];

  int _sayac = 0;

  String yeniId() {
    _sayac++;
    return '${DateTime.now().millisecondsSinceEpoch}_$_sayac';
  }

  // ---------- işlemler ----------

  void islemEkle(Islem islem) {
    islemler.add(islem);
    notifyListeners();
  }

  void islemSil(String id) {
    islemler.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  // onay bekleyen gönderimi giderlere ekler
  void onayla(String id, String kategoriId) {
    _guncelle(id, kategoriId: kategoriId, durum: 'eklendi');
  }

  // kategorisi olmayan harcamaya kategori verir
  void kategoriAta(String id, String kategoriId) {
    _guncelle(id, kategoriId: kategoriId);
  }

  // Islem'in alanları final olduğu için yenisini oluşturup yerine koyuyoruz
  void _guncelle(String id, {String? kategoriId, String? durum}) {
    final index = islemler.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final eski = islemler[index];
    islemler[index] = Islem(
      id: eski.id,
      tutar: eski.tutar,
      tip: eski.tip,
      tarih: eski.tarih,
      kategoriId: kategoriId ?? eski.kategoriId,
      not: eski.not,
      kaynak: eski.kaynak,
      durum: durum ?? eski.durum,
    );
    notifyListeners();
  }

  List<Islem> get bekleyenler =>
      islemler.where((i) => i.durum == 'bekliyor').toList();

  // verilen ayın onaylanmış işlemleri
  List<Islem> ayinIslemleri(int yil, int ay) {
    return islemler
        .where((i) =>
            i.tarih.year == yil && i.tarih.month == ay && i.durum == 'eklendi')
        .toList();
  }

  double toplam(int yil, int ay, String tip, {String? kategoriId}) {
    double sonuc = 0;
    for (final islem in ayinIslemleri(yil, ay)) {
      if (islem.tip != tip) continue;
      if (kategoriId != null && islem.kategoriId != kategoriId) continue;
      sonuc += islem.tutar;
    }
    return sonuc;
  }

  // ---------- kategoriler ----------

  Kategori? kategoriBul(String id) {
    for (final k in kategoriler) {
      if (k.id == id) return k;
    }
    return null;
  }

  List<Kategori> tipinKategorileri(String tip) =>
      kategoriler.where((k) => k.tip == tip).toList();

  void kategoriEkle(Kategori kategori) {
    kategoriler.add(kategori);
    notifyListeners();
  }

  // silinen kategorideki işlemler "Kategori seç" olarak kalır
  void kategoriSil(String id) {
    kategoriler.removeWhere((k) => k.id == id);
    notifyListeners();
  }

  // ---------- abonelikler ----------

  void abonelikEkle(Abonelik abonelik) {
    abonelikler.add(abonelik);
    abonelikleriIsle();
    notifyListeners();
  }

  void abonelikSil(String id) {
    abonelikler.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // Ödeme günü gelmiş abonelikleri harcamalara ekler.
  // id'ye ay bilgisini koyduğumuz için aynı ay iki kere eklenmez.
  void abonelikleriIsle() {
    final bugun = DateTime.now();
    final ayinSonGunu = DateTime(bugun.year, bugun.month + 1, 0).day;
    final ay = bugun.month.toString().padLeft(2, '0');

    for (final a in abonelikler) {
      // 31'i olan abonelik Şubat'ta ayın son günü kesilsin
      final odemeGunu = a.gun > ayinSonGunu ? ayinSonGunu : a.gun;
      if (bugun.day < odemeGunu) continue;

      final id = 'abonelik_${a.id}_${bugun.year}-$ay';
      if (islemler.any((i) => i.id == id)) continue;

      islemler.add(Islem(
        id: id,
        tutar: a.tutar,
        tip: 'gider',
        kategoriId: 'abonelikler',
        tarih: DateTime(bugun.year, bugun.month, odemeGunu),
        not: a.ad,
        kaynak: 'abonelik',
      ));
    }
  }
}

// bütün ekranlar bu tek depoyu kullanıyor
final depo = Depo();
