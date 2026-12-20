import 'package:flutter/material.dart';

import '../models/kategori.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';

// Yeni kategori eklerken seçilebilecek renkler
const _renkSecenekleri = [
  0xFF2F6FEB,
  0xFFE8590C,
  0xFF0F9D76,
  0xFF7048E8,
  0xFFD6336C,
  0xFFF06595,
  0xFF1098AD,
  0xFF0B7A5C,
  0xFFB4410A,
  0xFF9A9A9A,
];

class KategorilerEkrani extends StatelessWidget {
  const KategorilerEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: depo,
      builder: (context, _) {
        return Scaffold(
          drawer: const YanMenu(),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    children: [
                      Row(
                        children: [
                          Builder(
                            builder: (context) => IconButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                              icon: const Icon(
                                Icons.menu,
                                color: Renkler.murekkep,
                              ),
                              tooltip: 'Menü',
                            ),
                          ),
                          Text('Kategoriler', style: baslik()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('GİDER KATEGORİLERİ', style: etiket()),
                      const SizedBox(height: 6),
                      for (final k in depo.tipinKategorileri('gider'))
                        _satir(context, k),
                      const SizedBox(height: 20),
                      Text('GELİR KATEGORİLERİ', style: etiket()),
                      const SizedBox(height: 6),
                      for (final k in depo.tipinKategorileri('gelir'))
                        _satir(context, k),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () => _yeniKategori(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.murekkep,
                        backgroundColor: Renkler.kutu,
                        side: const BorderSide(color: Renkler.cizgi),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                      child: const Text(
                        '+ Yeni kategori',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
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

  Widget _satir(BuildContext context, Kategori k) {
    return Container(
      height: 52,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Renkler.cizgi),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Color(k.renk),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(k.ad, style: const TextStyle(fontSize: 15))),
          TextButton(
            onPressed: () => _silSor(context, k),
            style: TextButton.styleFrom(foregroundColor: Renkler.uyari),
            child: const Text(
              'Sil',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _silSor(BuildContext context, Kategori k) async {
    final sil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('"${k.ad}" silinsin mi?'),
        content: const Text(
          'Bu kategorideki işlemler silinmez, "Kategori seç" olarak kalır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Vazgeç',
              style: TextStyle(color: Renkler.murekkep),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Renkler.uyari)),
          ),
        ],
      ),
    );
    if (sil == true) depo.kategoriSil(k.id);
  }

  Future<void> _yeniKategori(BuildContext context) async {
    final adKontrol = TextEditingController();
    String tip = 'gider';
    int renk = _renkSecenekleri.first;

    await showDialog(
      context: context,
      builder: (context) {
        // diyalog içinde seçim değişince yeniden çizilsin diye
        return StatefulBuilder(
          builder: (context, setDiyalog) {
            return AlertDialog(
              title: const Text('Yeni kategori'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: adKontrol,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Adı'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (final t in ['gider', 'gelir'])
                        Expanded(
                          child: InkWell(
                            onTap: () => setDiyalog(() => tip = t),
                            child: Container(
                              height: 40,
                              alignment: Alignment.center,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: tip == t
                                    ? Renkler.murekkep
                                    : Renkler.kutu,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: tip == t
                                      ? Renkler.murekkep
                                      : Renkler.cizgi,
                                ),
                              ),
                              child: Text(
                                t == 'gider' ? 'Gider' : 'Gelir',
                                style: TextStyle(
                                  color: tip == t
                                      ? Renkler.kagit
                                      : Renkler.murekkep,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in _renkSecenekleri)
                        InkWell(
                          onTap: () => setDiyalog(() => renk = r),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Color(r),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: renk == r
                                    ? Renkler.murekkep
                                    : Colors.transparent,
                                width: 3,
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Vazgeç',
                    style: TextStyle(color: Renkler.murekkep),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final ad = adKontrol.text.trim();
                    if (ad.isEmpty) return;
                    depo.kategoriEkle(
                      Kategori(id: depo.yeniId(), ad: ad, renk: renk, tip: tip),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Ekle',
                    style: TextStyle(
                      color: Renkler.murekkep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
