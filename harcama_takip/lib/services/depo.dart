import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/abonelik.dart';
import '../models/hesap.dart';
import '../models/islem.dart';
import '../models/kategori.dart';
import 'sms_cozucu.dart';
import 'varsayilan_kategoriler.dart';

// Uygulamanın bütün verisi burada.
// Veriler Firebase'de, her kullanıcının kendi alanında duruyor:
//   kullanicilar/{uid}/islemler
//   kullanicilar/{uid}/kategoriler
//   kullanicilar/{uid}/abonelikler
//   kullanicilar/{uid}/hesaplar
//   kullanicilar/{uid}/smsler  (Kestirme buraya ham SMS yazıyor)
class Depo extends ChangeNotifier {
  List<Islem> islemler = [];
  List<Kategori> kategoriler = [];
  List<Abonelik> abonelikler = [];
  List<Hesap> hesaplar = [];

  // Ayarlar'dan girilen aylık bütçe, 0 ise girilmemiş
  double aylikButce = 0;

  // ay sonunda yazılan "gelecek ay neyi farklı yapacağım" notları, "2026-12" gibi anahtarla
  Map<String, String> ayNotlari = {};

  // ilk veriler gelene kadar ekranda yükleniyor göstereceğiz
  bool yuklendi = false;

  final _db = FirebaseFirestore.instance;
  String? _uid;
  final List<StreamSubscription> _dinleyiciler = [];
  bool _islemlerGeldi = false;
  bool _aboneliklerGeldi = false;
  bool _smsDinleniyor = false;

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

    // sonradan eklenen kategoriler eski hesaplarda yoksa ekle
    for (final k in ekKategoriler) {
      final belge = await _koleksiyon('kategoriler').doc(k.id).get();
      if (!belge.exists) {
        await _koleksiyon('kategoriler').doc(k.id).set(k.toMap());
      }
    }

    // Firebase'deki değişiklikleri canlı dinle.
    // Başka bir cihazdan (ya da SMS kestirmesinden) eklenen şeyler de anında gelir.
    _dinleyiciler.add(
      _koleksiyon('islemler').snapshots().listen((snap) {
        islemler = snap.docs.map((d) => Islem.fromMap(d.id, d.data())).toList();
        _islemlerGeldi = true;
        yuklendi = true;
        abonelikleriIsle();
        notifyListeners();
      }),
    );

    _dinleyiciler.add(
      _koleksiyon('kategoriler').snapshots().listen((snap) {
        kategoriler = snap.docs
            .map((d) => Kategori.fromMap(d.id, d.data()))
            .toList();
        notifyListeners();
      }),
    );

    _dinleyiciler.add(
      _koleksiyon('abonelikler').snapshots().listen((snap) {
        abonelikler = snap.docs
            .map((d) => Abonelik.fromMap(d.id, d.data()))
            .toList();
        _aboneliklerGeldi = true;
        abonelikleriIsle();
        notifyListeners();
      }),
    );

    // kullanıcının kendi belgesi: aylık bütçe gibi ayarlar burada
    _dinleyiciler.add(
      _db.collection('kullanicilar').doc(uid).snapshots().listen((belge) {
        aylikButce = ((belge.data()?['aylikButce'] as num?) ?? 0).toDouble();
        final notlar = belge.data()?['ayNotlari'];
        ayNotlari = {};
        if (notlar is Map) {
          notlar.forEach(
            (anahtar, deger) =>
                ayNotlari[anahtar.toString()] = deger.toString(),
          );
        }
        notifyListeners();
      }),
    );

    _dinleyiciler.add(
      _koleksiyon('hesaplar').snapshots().listen((snap) {
        hesaplar = snap.docs.map((d) => Hesap.fromMap(d.id, d.data())).toList();
        // id'ler zamandan üretildiği için eklenme sırasına göre dizilir
        hesaplar.sort((a, b) => a.id.compareTo(b.id));
        notifyListeners();

        // SMS'leri kartlar geldikten sonra dinlemeye başla,
        // yoksa son 4 haneyi hiçbir kartla eşleştiremeyiz
        if (!_smsDinleniyor) {
          _smsDinleniyor = true;
          _dinleyiciler.add(
            _koleksiyon('smsler').snapshots().listen((snap) {
              for (final belge in snap.docs) {
                _smsIsle(belge.id, belge.data());
              }
            }),
          );
        }
      }),
    );
  }

  Future<void> _smsIsle(String smsId, Map<String, dynamic> veri) async {
    final metin = (veri['metin'] ?? '').toString();
    final sonuc = smsCoz(metin, DateTime.now());

    if (sonuc != null) {
      // son 4 hane bir kartla eşleşiyorsa harcama o karta yazılsın
      String hesapId = '';
      for (final h in hesaplar) {
        if (h.son4.isNotEmpty && h.son4 == sonuc.son4) hesapId = h.id;
      }

      final transferMi = sonuc.kaynak == 'transfer';
      // id'yi SMS'in id'sinden yapıyoruz, aynı SMS iki kere eklenmesin
      islemEkle(
        Islem(
          id: 'sms_$smsId',
          tutar: sonuc.tutar,
          tip: 'gider',
          tarih: sonuc.tarih,
          not: sonuc.not,
          kaynak: sonuc.kaynak,
          durum: transferMi ? 'bekliyor' : 'eklendi',
          hesapId: hesapId,
        ),
      );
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
    hesaplar = [];
    aylikButce = 0;
    ayNotlari = {};
    _smsDinleniyor = false;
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
    _koleksiyon('islemler')
        .doc(id)
        .update({'kategoriId': kategoriId, 'durum': 'eklendi'});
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
        .where(
          (i) =>
              i.tarih.year == yil &&
              i.tarih.month == ay &&
              i.durum == 'eklendi',
        )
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

  // ---------- hesaplar (kartlar) ----------

  Hesap? hesapBul(String id) {
    for (final h in hesaplar) {
      if (h.id == id) return h;
    }
    return null;
  }

  void hesapEkle(Hesap hesap) {
    _koleksiyon('hesaplar').doc(hesap.id).set(hesap.toMap());
  }

  // kart silinince işlemleri silinmez, kartsız olarak kalır
  void hesapSil(String id) {
    _koleksiyon('hesaplar').doc(id).delete();
  }

  // Bakiyeyi kaydetmiyoruz, her seferinde işlemlerden hesaplıyoruz.
  // başlangıç + gelirler - giderler, virmanda çıkan eksi giren artı
  double bakiye(Hesap hesap) {
    double sonuc = hesap.baslangicBakiye;
    for (final i in islemler) {
      if (i.durum != 'eklendi') continue;

      if (i.tip == 'gelir' && i.hesapId == hesap.id) sonuc += i.tutar;
      if (i.tip == 'gider' && i.hesapId == hesap.id) sonuc -= i.tutar;
      if (i.tip == 'virman') {
        if (i.hesapId == hesap.id) sonuc -= i.tutar;
        if (i.hedefHesapId == hesap.id) sonuc += i.tutar;
      }
    }
    return sonuc;
  }

  // ana sayfadaki "Kartlarındaki toplam"
  double get toplamBakiye {
    double sonuc = 0;
    for (final h in hesaplar) {
      sonuc += bakiye(h);
    }
    return sonuc;
  }

  // Bankadaki gerçek bakiye yazılınca aradaki farkı işlem olarak ekler.
  // Eksikse gider (kayıt dışı, banka ücreti...), fazlaysa gelir olur.
  void bakiyeGuncelle(Hesap hesap, double gercekBakiye, String kategoriId) {
    final fark = gercekBakiye - bakiye(hesap);

    // 1 kuruştan küçük farkları yok say
    if (fark.abs() >= 0.01) {
      islemEkle(
        Islem(
          id: yeniId(),
          tutar: fark.abs(),
          tip: fark < 0 ? 'gider' : 'gelir',
          kategoriId: fark < 0 ? kategoriId : 'diger_gelir',
          tarih: DateTime.now(),
          not: 'Bakiye farkı',
          kaynak: 'duzeltme',
          hesapId: hesap.id,
        ),
      );
    }

    // fark olmasa da "son güncelleme" tarihi yenilensin
    _koleksiyon('hesaplar')
        .doc(hesap.id)
        .update({'sonGuncelleme': DateTime.now().toIso8601String()});
  }

  // fişteki "kayda geçmeyen" tutar
  double kayitDisiToplam(int yil, int ay) {
    double sonuc = 0;
    for (final i in ayinIslemleri(yil, ay)) {
      if (i.kaynak == 'duzeltme' && i.tip == 'gider') sonuc += i.tutar;
    }
    return sonuc;
  }

  // kendi kartların arasında para aktarma
  void virmanEkle(String kaynakId, String hedefId, double tutar) {
    islemEkle(
      Islem(
        id: yeniId(),
        tutar: tutar,
        tip: 'virman',
        tarih: DateTime.now(),
        kaynak: 'elle',
        hesapId: kaynakId,
        hedefHesapId: hedefId,
      ),
    );
  }

  // SMS'ten gelen gönderim aslında kendi hesabına gitmişse
  void virmanaCevir(String id, String hedefHesapId) {
    _koleksiyon('islemler').doc(id).update({
      'tip': 'virman',
      'hedefHesapId': hedefHesapId,
      'kategoriId': '',
      'durum': 'eklendi',
    });
  }

  // ---------- ayarlar ----------

  void butceKaydet(double tutar) {
    _db.collection('kullanicilar').doc(_uid).set(
      {'aylikButce': tutar},
      SetOptions(merge: true), // belgedeki başka alanlar silinmesin
    );
  }

  String _ayAnahtari(int yil, int ay) =>
      '$yil-${ay.toString().padLeft(2, '0')}';

  String ayNotu(int yil, int ay) => ayNotlari[_ayAnahtari(yil, ay)] ?? '';

  void ayNotuKaydet(int yil, int ay, String not) {
    _db.collection('kullanicilar').doc(_uid).set(
      {
        'ayNotlari': {_ayAnahtari(yil, ay): not},
      },
      SetOptions(merge: true), // diğer ayların notları silinmesin
    );
  }

  // Harcama ekleme ekranındaki hazır butonlar.
  // Son 60 günde notu en çok tekrar eden 4 harcamanın en yenisini döner.
  List<Islem> get sikKullanilanlar {
    final sinir = DateTime.now().subtract(const Duration(days: 60));
    final sayac = <String, int>{};
    final enYeni = <String, Islem>{};

    for (final i in islemler) {
      if (i.tip != 'gider' || i.not.isEmpty || i.tarih.isBefore(sinir))
        continue;
      if (i.kaynak == 'duzeltme') continue; // "Bakiye farkı" buton olmasın
      final anahtar = i.not.toLowerCase();
      sayac[anahtar] = (sayac[anahtar] ?? 0) + 1;
      final onceki = enYeni[anahtar];
      if (onceki == null || i.tarih.isAfter(onceki.tarih)) enYeni[anahtar] = i;
    }

    final notlar = sayac.keys.toList()
      ..sort((a, b) => sayac[b]!.compareTo(sayac[a]!));
    return [for (final n in notlar.take(4)) enYeni[n]!];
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

      islemEkle(
        Islem(
          id: id,
          tutar: a.tutar,
          tip: 'gider',
          kategoriId: 'abonelikler',
          tarih: DateTime(bugun.year, bugun.month, odemeGunu),
          not: a.ad,
          kaynak: 'abonelik',
        ),
      );
    }
  }
}

// bütün ekranlar bu tek depoyu kullanıyor
final depo = Depo();
