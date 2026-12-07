import 'package:flutter/material.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';

// Seçilen ayın gelir-gider özeti ve kategori grafiği
class OzetEkrani extends StatefulWidget {
  const OzetEkrani({super.key});

  @override
  State<OzetEkrani> createState() => _OzetEkraniState();
}

class _OzetEkraniState extends State<OzetEkrani> {
  DateTime _ay = DateTime(DateTime.now().year, DateTime.now().month);
  bool _farklariGoster = false;

  void _ayDegistir(int kac) {
    setState(() => _ay = DateTime(_ay.year, _ay.month + kac));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: depo,
      builder: (context, _) {
        final onceki = DateTime(_ay.year, _ay.month - 1);
        final gelir = depo.toplam(_ay.year, _ay.month, 'gelir');
        final gider = depo.toplam(_ay.year, _ay.month, 'gider');
        final oncekiGider = depo.toplam(onceki.year, onceki.month, 'gider');

        // her gider kategorisinin bu ayki ve önceki ayki toplamı
        final satirlar = <_KategoriSatiri>[];
        for (final k in depo.tipinKategorileri('gider')) {
          final buAy = depo.toplam(_ay.year, _ay.month, 'gider', kategoriId: k.id);
          final gecen = depo.toplam(onceki.year, onceki.month, 'gider', kategoriId: k.id);
          if (buAy == 0 && gecen == 0) continue;
          satirlar.add(_KategoriSatiri(k.ad, Color(k.renk), buAy, buAy - gecen));
        }
        // kategorisi seçilmemiş harcamalar
        final kategorisiz = depo.toplam(_ay.year, _ay.month, 'gider', kategoriId: '');
        final kategorisizGecen =
            depo.toplam(onceki.year, onceki.month, 'gider', kategoriId: '');
        if (kategorisiz > 0 || kategorisizGecen > 0) {
          satirlar.add(_KategoriSatiri('Kategorisiz', Renkler.cizgi, kategorisiz,
              kategorisiz - kategorisizGecen));
        }
        satirlar.sort((a, b) => b.tutar.compareTo(a.tutar));

        final gelirSatirlari = <_KategoriSatiri>[];
        for (final k in depo.tipinKategorileri('gelir')) {
          final tutar = depo.toplam(_ay.year, _ay.month, 'gelir', kategoriId: k.id);
          if (tutar > 0) gelirSatirlari.add(_KategoriSatiri(k.ad, Color(k.renk), tutar, 0));
        }

        return Scaffold(
          drawer: const YanMenu(),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: const Icon(Icons.menu, color: Renkler.murekkep),
                        tooltip: 'Menü',
                      ),
                    ),
                    Text('Aylık özet', style: baslik()),
                  ],
                ),
                const SizedBox(height: 16),
                _aySecici(),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _toplamKutusu('GELİR', gelir, Renkler.gelir),
                    _toplamKutusu('GİDER', gider, Renkler.murekkep),
                    _toplamKutusu('KALAN', gelir - gider, Renkler.murekkep),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Text('GİDERLER KATEGORİYE GÖRE', style: etiket())),
                    if (_farklariGoster)
                      Text('ÖNCEKİ AYA GÖRE', style: etiket()),
                  ],
                ),
                const SizedBox(height: 12),
                if (satirlar.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Bu ay gider yok', style: TextStyle(color: Renkler.gri)),
                  ),
                for (final s in satirlar) _grafikSatiri(s, gider),
                if (gelirSatirlari.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('GELİRLER', style: etiket()),
                  const SizedBox(height: 6),
                  for (final s in gelirSatirlari) _gelirSatiri(s),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _farklariGoster = !_farklariGoster),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Renkler.murekkep,
                      side: const BorderSide(color: Renkler.murekkep, width: 1.5),
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: Text(
                      _farklariGoster
                          ? 'Değişimi gizle'
                          : '${aylar[onceki.month - 1]} ayına göre değişimi gör',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (gider > 0 || oncekiGider > 0) _kiyas(gider, oncekiGider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _aySecici() {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Renkler.murekkep, width: 1.5)),
      child: Row(
        children: [
          _okButonu('‹', () => _ayDegistir(-1)),
          Expanded(
            child: Text(
              '${aylarBuyuk[_ay.month - 1]} ${_ay.year}',
              textAlign: TextAlign.center,
              style: rakam(),
            ),
          ),
          _okButonu('›', () => _ayDegistir(1)),
        ],
      ),
    );
  }

  Widget _okButonu(String yazi, VoidCallback tiklaninca) {
    return InkWell(
      onTap: tiklaninca,
      child: SizedBox(
        width: 48,
        height: 44,
        child: Center(child: Text(yazi, style: rakam(boyut: 20))),
      ),
    );
  }

  Widget _toplamKutusu(String yazi, double tutar, Color renk) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(yazi, style: etiket()),
          const SizedBox(height: 4),
          FittedBox(child: Text(para(tutar), style: rakam(boyut: 16, renk: renk))),
        ],
      ),
    );
  }

  Widget _grafikSatiri(_KategoriSatiri s, double toplamGider) {
    final oran = toplamGider == 0 ? 0.0 : s.tutar / toplamGider;
    final yuzde = (oran * 100).round();
    final artis = s.fark > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.ad, style: const TextStyle(fontSize: 14))),
              Text(para(s.tutar), style: rakam(boyut: 14)),
              const SizedBox(width: 6),
              Text('%$yuzde', style: rakam(boyut: 14, kalinlik: FontWeight.w500, renk: Renkler.gri)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              // çubuk: gri zemin, üstünde kategori rengi
              Expanded(
                child: Container(
                  height: 10,
                  color: const Color(0xFFF0F0F0),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: oran,
                    child: Container(color: s.renk),
                  ),
                ),
              ),
              if (_farklariGoster)
                SizedBox(
                  width: 92,
                  child: Text(
                    '${artis ? '+' : '−'}${para(s.fark.abs())}',
                    textAlign: TextAlign.right,
                    style: rakam(boyut: 12, renk: artis ? Renkler.uyari : Renkler.gelir),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _gelirSatiri(_KategoriSatiri s) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Renkler.cizgi)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(s.ad, style: const TextStyle(fontSize: 14))),
          Text('+${para(s.tutar)}', style: rakam(boyut: 14, renk: Renkler.gelir)),
        ],
      ),
    );
  }

  Widget _kiyas(double buAy, double onceki) {
    final fark = buAy - onceki;
    final yazi = fark >= 0 ? '${para(fark)} ₺ daha fazla' : '${para(-fark)} ₺ daha az';
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 13),
        children: [
          const TextSpan(text: 'Bir önceki aya göre '),
          TextSpan(
            text: yazi,
            style: rakam(boyut: 13).copyWith(backgroundColor: Renkler.sari),
          ),
          const TextSpan(text: ' harcadın.'),
        ],
      ),
    );
  }
}

// grafikteki bir satırın bilgileri
class _KategoriSatiri {
  final String ad;
  final Color renk;
  final double tutar;
  final double fark; // önceki aya göre

  _KategoriSatiri(this.ad, this.renk, this.tutar, this.fark);
}
