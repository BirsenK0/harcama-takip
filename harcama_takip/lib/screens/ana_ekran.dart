import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/islem.dart';
import '../tema.dart';
import '../models/kategori.dart';
import '../services/varsayilan_kategoriler.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  // şimdilik boş, Firebase'e bağlayınca buradan dolacak
  List<Islem> islemler = [];

  final paraFormati = NumberFormat('#,##0.00', 'tr_TR');

  final aylar = [
    'OCAK',
    'ŞUBAT',
    'MART',
    'NİSAN',
    'MAYIS',
    'HAZİRAN',
    'TEMMUZ',
    'AĞUSTOS',
    'EYLÜL',
    'EKİM',
    'KASIM',
    'ARALIK',
  ];

  // bu aya ait, onaylanmış işlemler
  List<Islem> get buAyinIslemleri {
    final simdi = DateTime.now();
    return islemler
        .where(
          (i) =>
              i.tarih.year == simdi.year &&
              i.tarih.month == simdi.month &&
              i.durum == 'eklendi',
        )
        .toList();
  }

  // tip "gider" ya da "gelir" olabilir
  double toplam(String tip) {
    double sonuc = 0;
    for (final islem in buAyinIslemleri) {
      if (islem.tip == tip) sonuc += islem.tutar;
    }
    return sonuc;
  }

  // şimdilik varsayılanlar, Firebase'e bağlayınca veritabanından gelecek
  List<Kategori> kategoriler = List.of(varsayilanKategoriler);

  // listede gösterilecekler: yeniden eskiye sıralı
  List<Islem> get siraliIslemler {
    final liste = List<Islem>.from(buAyinIslemleri);
    liste.sort((a, b) => b.tarih.compareTo(a.tarih));
    return liste;
  }

  // id'si verilen kategoriyi bulur, yoksa null döner
  Kategori? kategoriBul(String id) {
    for (final k in kategoriler) {
      if (k.id == id) return k;
    }
    return null;
  }

  bool ayniGun(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // listede gün başlığı: BUGÜN, DÜN ya da 5 ARALIK
  String gunBasligi(DateTime tarih) {
    final bugun = DateTime.now();
    final dun = bugun.subtract(const Duration(days: 1));
    if (ayniGun(tarih, bugun)) return 'BUGÜN';
    if (ayniGun(tarih, dun)) return 'DÜN';
    return '${tarih.day} ${aylar[tarih.month - 1]}';
  }

  Widget islemSatiri(Islem islem) {
    final kategori = kategoriBul(islem.kategoriId);
    final gelirMi = islem.tip == 'gelir';

    // satır başlığı: not varsa not, yoksa kategori adı
    String baslik;
    if (islem.not.isNotEmpty) {
      baslik = islem.not;
    } else if (kategori != null) {
      baslik = kategori.ad;
    } else {
      baslik = 'Kart harcaması';
    }

    return Container(
      height: 56,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Renkler.cizgi)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                if (kategori == null)
                  const Text(
                    'Kategori seç',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Renkler.uyari,
                      decoration: TextDecoration.underline,
                    ),
                  )
                else
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        color: Color(kategori.renk),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        kategori.ad,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Renkler.gri,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Text(
            '${gelirMi ? '+' : '−'}${paraFormati.format(islem.tutar)}',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: gelirMi ? Renkler.gelir : Renkler.murekkep,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> listeElemanlari() {
    final elemanlar = <Widget>[];
    String? sonBaslik;

    for (final islem in siraliIslemler) {
      final baslik = gunBasligi(islem.tarih);
      // gün değiştiyse yeni başlık ekle
      if (baslik != sonBaslik) {
        elemanlar.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text(
              baslik,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                letterSpacing: 1,
                color: Renkler.gri,
              ),
            ),
          ),
        );
        sonBaslik = baslik;
      }
      elemanlar.add(islemSatiri(islem));
    }
    return elemanlar;
  }

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    final gider = toplam('gider');
    final gelir = toplam('gelir');
    final kalan = gelir - gider;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // menü butonu ve ay
              Row(
                children: [
                  IconButton(
                    onPressed: () {}, // menüyü yazınca burayı dolduracağız
                    icon: const Icon(Icons.menu, color: Renkler.murekkep),
                  ),
                  const Spacer(),
                  Text(
                    '${aylar[simdi.month - 1]} ${simdi.year}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      letterSpacing: 1,
                      color: Renkler.gri,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // işlem listesi
              Expanded(
                child: siraliIslemler.isEmpty
                    ? const Center(
                        child: Text(
                          'Bu ay henüz işlem yok',
                          style: TextStyle(color: Renkler.gri),
                        ),
                      )
                    : ListView(children: listeElemanlari()),
              ),
              const SizedBox(height: 12),

              // ekle butonu
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {}, // ekleme ekranını yazınca dolduracağız
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Renkler.murekkep,
                    foregroundColor: Renkler.kagit,
                    shape: const RoundedRectangleBorder(), // köşeler keskin
                    elevation: 0,
                  ),
                  child: const Text(
                    '+ Harcama ekle',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // bu ayın toplam gideri
              Text(
                'Bu ay harcadığın',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 15,
                  color: Renkler.gri,
                ),
              ),
              Text(
                '${paraFormati.format(gider)} ₺',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  color: Renkler.murekkep,
                ),
              ),
              const SizedBox(height: 4),

              // gelir ve kalan
              Row(
                children: [
                  const Text('Gelir '),
                  Text(
                    '+${paraFormati.format(gelir)}',
                    style: GoogleFonts.jetBrainsMono(
                      fontWeight: FontWeight.w700,
                      color: Renkler.gelir,
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Text('Kalan '),
                  Text(
                    paraFormati.format(kalan),
                    style: GoogleFonts.jetBrainsMono(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
