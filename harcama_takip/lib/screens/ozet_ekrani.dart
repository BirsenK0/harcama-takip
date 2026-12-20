import 'package:flutter/material.dart';

import '../services/depo.dart';
import '../tema.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';
import 'ayin_fisi_ekrani.dart';

// Seçilen ayın detaylı özeti
class OzetEkrani extends StatefulWidget {
  // boş bırakılırsa bu ay açılır
  final int? yil;
  final int? ay;

  const OzetEkrani({super.key, this.yil, this.ay});

  @override
  State<OzetEkrani> createState() => _OzetEkraniState();
}

class _OzetEkraniState extends State<OzetEkrani> {
  late DateTime _ay;
  final _notKutusu = TextEditingController();

  @override
  void initState() {
    super.initState();
    final simdi = DateTime.now();
    _ay = DateTime(widget.yil ?? simdi.year, widget.ay ?? simdi.month);
    _notKutusu.text = depo.ayNotu(_ay.year, _ay.month);
  }

  @override
  void dispose() {
    _notKutusu.dispose();
    super.dispose();
  }

  void _ayDegistir(int kac) {
    setState(() {
      _ay = DateTime(_ay.year, _ay.month + kac);
      _notKutusu.text = depo.ayNotu(_ay.year, _ay.month);
    });
  }

  void _notuKaydet() {
    depo.ayNotuKaydet(_ay.year, _ay.month, _notKutusu.text.trim());
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Not kaydedildi')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: depo,
      builder: (context, _) {
        final v = FisVerisi.hesapla(_ay.year, _ay.month);
        final onceki = DateTime(_ay.year, _ay.month - 1);
        final fark = v.toplam - v.gecenAy;

        // gelir kategorileri
        final gelirler = <Dilim>[];
        for (final k in depo.tipinKategorileri('gelir')) {
          final t = depo.toplam(_ay.year, _ay.month, 'gelir', kategoriId: k.id);
          if (t > 0) gelirler.add(Dilim(k.ad, t, 0));
        }

        return Scaffold(
          drawer: const YanMenu(),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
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
                const SizedBox(height: 12),
                _aySecici(),
                const SizedBox(height: 16),

                // yeşil üst kart
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                  decoration: BoxDecoration(
                    color: Renkler.yesil,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${aylar[_ay.month - 1]} özetin',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${para(v.toplam)} ₺',
                        style: rakam(
                          boyut: 42,
                          renk: Renkler.kagit,
                        ).copyWith(letterSpacing: -1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        v.gecenAy > 0
                            ? 'harcadın. ${aylar[onceki.month - 1]}\'dan ${para(fark.abs())} ₺ ${fark >= 0 ? 'fazla' : 'az'}.'
                            : 'harcadın.',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Renkler.kagit,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1, color: Colors.white24),
                      ),
                      Row(
                        children: [
                          _ustRakam('Gelir', v.gelir, Renkler.kagit),
                          _ustRakam('Gider', v.toplam, Renkler.kagit),
                          _ustRakam('Kalan', v.gelir - v.toplam, Renkler.sari),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // kategoriler
                _kart(
                  baslikYazisi: 'Paran nereye gitti',
                  icerik: v.kategoriler.isEmpty
                      ? const Text(
                          'Bu ay gider yok',
                          style: TextStyle(color: Renkler.gri),
                        )
                      : Column(
                          children: [
                            for (final d in v.kategoriler)
                              _kategoriSatiri(d, onceki),
                          ],
                        ),
                ),
                const SizedBox(height: 14),

                // küçük kartlar
                if (v.toplam > 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _kucukKart(
                          'En büyük harcaman',
                          '${para(v.enBuyuk!.tutar)} ₺',
                          '${v.enBuyuk!.not.isEmpty ? 'Not yok' : v.enBuyuk!.not} · ${v.enBuyuk!.tarih.day} ${aylar[_ay.month - 1]}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _kucukKart(
                          'En çok gittiğin yer',
                          v.favoriYer?.ad ?? '-',
                          v.favoriYer == null
                              ? 'Notlu harcama az'
                              : '${v.favoriYer!.sayi} kez · ${para(v.favoriYer!.tutar)} ₺',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _kucukKart(
                          'Hiç harcamadığın gün',
                          '${v.bosGunler.length} gün',
                          'En uzun seri: ${v.enUzunSeri} gün',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _kucukKart(
                          'Kayda geçmeyen',
                          '${para(v.kayitDisi)} ₺',
                          'Bakiye güncellerken çıkan farklar',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],

                if (gelirler.isNotEmpty) ...[
                  _kart(
                    baslikYazisi: 'Gelirler',
                    icerik: Column(
                      children: [
                        for (final g in gelirler)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    g.ad,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                                Text(
                                  '+${para(g.tutar)} ₺',
                                  style: rakam(boyut: 14, renk: Renkler.gelir),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // gelecek ay notu
                _kart(
                  baslikYazisi: '${aylar[_ay.month % 12]} için not',
                  icerik: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _notKutusu,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Gelecek ay neyi farklı yapmak istersin?',
                          filled: true,
                          fillColor: Renkler.kagit,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Renkler.cizgi),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Renkler.cizgi),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Gelecek ayın fişinde sana hatırlatılır.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Renkler.gri,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _notuKaydet,
                            style: TextButton.styleFrom(
                              foregroundColor: Renkler.gelir,
                            ),
                            child: const Text(
                              'Kaydet',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  height: 56,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AyinFisiEkrani(yil: _ay.year, ay: _ay.month),
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Renkler.murekkep,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Ayın fişini aç',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _aySecici() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Renkler.cizgi),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _ayDegistir(-1),
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Önceki ay',
          ),
          Expanded(
            child: Text(
              '${aylar[_ay.month - 1]} ${_ay.year}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            onPressed: () => _ayDegistir(1),
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Sonraki ay',
          ),
        ],
      ),
    );
  }

  Widget _ustRakam(String yazi, double tutar, Color renk) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            yazi,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          FittedBox(
            child: Text(
              '${para(tutar)} ₺',
              style: rakam(boyut: 16, renk: renk),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kart({required String baslikYazisi, required Widget icerik}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Renkler.cizgi),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslikYazisi, style: baslik(boyut: 17)),
          const SizedBox(height: 12),
          icerik,
        ],
      ),
    );
  }

  Widget _kategoriSatiri(Dilim d, DateTime onceki) {
    // aynı kategorinin geçen ayki tutarı
    double gecen = 0;
    for (final k in depo.tipinKategorileri('gider')) {
      if (k.ad == d.ad)
        gecen = depo.toplam(
          onceki.year,
          onceki.month,
          'gider',
          kategoriId: k.id,
        );
    }
    final fark = d.tutar - gecen;
    Color renk = Renkler.gri;
    for (final k in depo.tipinKategorileri('gider')) {
      if (k.ad == d.ad) renk = Color(k.renk);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.ad,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${para(d.tutar)} ₺ · %${d.yuzde}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: d.yuzde / 100,
              minHeight: 8,
              backgroundColor: const Color(0xFFEEE9DF),
              color: renk,
            ),
          ),
          if (gecen > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${aylar[onceki.month - 1]}\'a göre ${fark >= 0 ? '+' : '−'}${para(fark.abs())} ₺',
              style: TextStyle(
                fontSize: 11,
                color: fark > 0 ? Renkler.uyari : Renkler.gelir,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kucukKart(String baslikYazisi, String deger, String alt) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Renkler.cizgi),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslikYazisi,
            style: const TextStyle(fontSize: 12, color: Renkler.gri),
          ),
          const SizedBox(height: 6),
          FittedBox(child: Text(deger, style: rakam(boyut: 22))),
          const Spacer(),
          Text(
            alt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, height: 1.3),
          ),
        ],
      ),
    );
  }
}
