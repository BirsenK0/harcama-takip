import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/abonelik.dart';
import '../models/islem.dart';
import '../models/kategori.dart';
import 'sms_cozucu.dart';
import 'varsayilan_kategoriler.dart';

// Uygulamanın bütün verisi burada.
// Veriler Firebase'de, her kullanıcının kendi alanında duruyor:
//   kullanicilar/{uid}/islemler
//   kullanicilar/{uid}/kategoriler
//   kullanicilar/{uid}/abonelikler
//   kullanicilar/{uid}/smsler  (Kestirme buraya ham SMS yazıyor)
class Depo extends ChangeNotifier {
  List<Islem> islemler = [];
  List<Kategori> kategoriler = [];
  List<Abonelik> abonelikler = [];

  // ilk veriler gelene kadar ekranda yükleniyor göstereceğiz
  bool yuklendi = false;

  final _db = FirebaseFirestore.instance;
  String? _uid;
  final List<StreamSubscription> _dinleyiciler = [];
  bool _islemlerGeldi = false;
  bool _aboneliklerGeldi = false;

  CollectionReference<Map<String, dynamic>> _koleksiyon(String ad) {
    return _db.collection('kullanicilar').doc(_uid).collection(ad);
  }

  int _sayac = 0;

  String yeniId() {
    _sayac++;
    return '${DateTime.now().millisecondsSinceEpoch}_$_sayac';
  }

  // giriş yapılınca çağrılıyor
  Future<void> baslat(String uid) async {
    durdur();
    _uid = uid;

    // ilk girişte varsayılan kategorileri ekle
    final kontrol = await _koleksiyon('kategoriler').limit(1).get();
    if (kontrol.docs.isEmpty) {
      final toplu = _db.batch();
      for (final k in varsayilanKategoriler) {
        toplu.set(_koleksiyon('kategoriler').doc(k.id), k.toMap());
      }
      await toplu.commit();
    }

    // Firebase'deki değişiklikleri canlı dinle.
    // Başka bir cihazdan (ya da SMS kestirmesinden) eklenen şeyler de anında gelir.
    _dinleyiciler.add(_koleksiyon('islemler').snapshots().listen((snap) {
      islemler = snap.docs.map((d) => Islem.fromMap(d.id, d.data())).toList();
      _islemlerGeldi = true;
      yuklendi = true;
      abonelikleriIsle();
      notifyListeners();
    }));

    _dinleyiciler.add(_koleksiyon('kategoriler').snapshots().listen((snap) {
      kategoriler = snap.docs.map((d) => Kategori.fromMap(d.id, d.data())).toList();
      notifyListeners();
    }));

    _dinleyiciler.add(_koleksiyon('abonelikler').snapshots().listen((snap) {
      abonelikler = snap.docs.map((d) => Abonelik.fromMap(d.id, d.data())).toList();
      _aboneliklerGeldi = true;
      abonelikleriIsle();
      notifyListeners();
    }));

    // Kestirmenin gönderdiği SMS'ler: çözüp işleme çeviriyoruz
    _dinleyiciler.add(_koleksiyon('smsler').snapshots().listen((snap) {
      for (final belge in snap.docs) {
        _smsIsle(belge.id, belge.data());
      }
    }));
  }

  Future<void> _smsIsle(String smsId, Map<String, dynamic> veri) async {
    final metin = (veri['metin'] ?? '').toString();
    final sonuc = smsCoz(metin, DateTime.now());

    if (sonuc != null) {
      final transferMi = sonuc.kaynak == 'transfer';
      // id'yi SMS'in id'sinden yapıyoruz, aynı SMS iki kere eklenmesin
      islemEkle(Islem(
        id: 'sms_$smsId',
        tutar: sonuc.tutar,
        tip: 'gider',
        tarih: sonuc.tarih,
        not: sonuc.not,
        kaynak: sonuc.kaynak,
        durum: transferMi ? 'bekliyor' : 'eklendi',
      ));
      // işlendi, ham SMS'i sil. Tanınmayanlar incelemek için kalsın.
      await _koleksiyon('smsler').doc(smsId).delete();
    }
  }

  // çıkış yapılınca çağrılıyor
  void durdur() {
    for (final d in _dinleyiciler) {
      d.cancel();
    }
    _dinleyiciler.clear();
    _uid = null;
    islemler = [];
    kategoriler = [];
    abonelikler = [];
    yuklendi = false;
    _islemlerGeldi = false;
    _aboneliklerGeldi = false;
    notifyListeners();
  }

  // ---------- işlemler ----------

  // Ekrana ekleme işini dinleyici yapıyor, burada sadece Firebase'e yazıyoruz
  void islemEkle(Islem islem) {
    _koleksiyon('islemler').doc(islem.id).set(islem.toMap());
  }

  void islemSil(String id) {
    _koleksiyon('islemler').doc(id).delete();
  }

  // onay bekleyen gönderimi giderlere ekler
  void onayla(String id, String kategoriId) {
    _koleksiyon('islemler').doc(id).update({
      'kategoriId': kategoriId,
      'durum': 'eklendi',
    });
  }

  // kategorisi olmayan harcamaya kategori verir
  void kategoriAta(String id, String kategoriId) {
    _koleksiyon('islemler').doc(id).update({'kategoriId': kategoriId});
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
    _koleksiyon('kategoriler').doc(kategori.id).set(kategori.toMap());
  }

  // silinen kategorideki işlemler "Kategori seç" olarak kalır
  void kategoriSil(String id) {
    _koleksiyon('kategoriler').doc(id).delete();
  }

  // ---------- abonelikler ----------

  void abonelikEkle(Abonelik abonelik) {
    _koleksiyon('abonelikler').doc(abonelik.id).set(abonelik.toMap());
  }

  void abonelikSil(String id) {
    _koleksiyon('abonelikler').doc(id).delete();
  }

  // Ödeme günü gelmiş abonelikleri harcamalara ekler.
  // id'ye ay bilgisini koyduğumuz için aynı ay iki kere eklenmez.
  void abonelikleriIsle() {
    // iki liste de gelmeden bakarsak yanlış karar verebiliriz
    if (!_islemlerGeldi || !_aboneliklerGeldi || _uid == null) return;

    final bugun = DateTime.now();
    final ayinSonGunu = DateTime(bugun.year, bugun.month + 1, 0).day;
    final ay = bugun.month.toString().padLeft(2, '0');

    for (final a in abonelikler) {
      // 31'i olan abonelik Şubat'ta ayın son günü kesilsin
      final odemeGunu = a.gun > ayinSonGunu ? ayinSonGunu : a.gun;
      if (bugun.day < odemeGunu) continue;

      final id = 'abonelik_${a.id}_${bugun.year}-$ay';
      if (islemler.any((i) => i.id == id)) continue;

      islemEkle(Islem(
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
