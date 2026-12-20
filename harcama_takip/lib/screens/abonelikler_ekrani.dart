import 'package:flutter/material.dart';

import '../models/abonelik.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/abonelik_logosu.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';

class AboneliklerEkrani extends StatelessWidget {
  const AboneliklerEkrani({super.key});

  // bir sonraki ödemeye kaç gün var
  int _kalanGun(Abonelik a) {
    final bugun = DateTime.now();
    final buAySonGun = DateTime(bugun.year, bugun.month + 1, 0).day;
    final buAyOdeme = a.gun > buAySonGun ? buAySonGun : a.gun;
    if (bugun.day <= buAyOdeme) return buAyOdeme - bugun.day;

    // bu ayki geçtiyse gelecek ay
    final gelecekAy = DateTime(bugun.year, bugun.month + 1);
    final gelecekSonGun = DateTime(gelecekAy.year, gelecekAy.month + 1, 0).day;
    final gelecekOdeme = a.gun > gelecekSonGun ? gelecekSonGun : a.gun;
    final hedef = DateTime(gelecekAy.year, gelecekAy.month, gelecekOdeme);
    return hedef
        .difference(DateTime(bugun.year, bugun.month, bugun.day))
        .inDays;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: depo,
      builder: (context, _) {
        final liste = List<Abonelik>.from(depo.abonelikler)
          ..sort((a, b) => a.gun.compareTo(b.gun));
        double toplam = 0;
        for (final a in liste) {
          toplam += a.tutar;
        }

        Abonelik? yaklasan;
        for (final a in liste) {
          if (yaklasan == null || _kalanGun(a) < _kalanGun(yaklasan))
            yaklasan = a;
        }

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
                          Text('Abonelikler', style: baslik()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('AYLIK TOPLAM', style: etiket()),
                      Text('${para(toplam)} ₺', style: rakam(boyut: 36)),
                      const SizedBox(height: 16),
                      if (yaklasan != null) _yaklasanKutusu(yaklasan),
                      const SizedBox(height: 20),
                      Text('TÜM ABONELİKLER', style: etiket()),
                      const SizedBox(height: 6),
                      if (liste.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Henüz abonelik eklenmedi',
                            style: TextStyle(color: Renkler.gri),
                          ),
                        ),
                      for (final a in liste) _satir(context, a),
                      const SizedBox(height: 12),
                      const Text(
                        'Her abonelik, ödeme gününde harcamalara otomatik eklenir. Silmek için üstüne uzun bas.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Renkler.gri,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () => _yeniAbonelik(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.murekkep,
                        backgroundColor: Renkler.kutu,
                        side: const BorderSide(color: Renkler.cizgi),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                      child: const Text(
                        '+ Abonelik ekle',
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

  Widget _yaklasanKutusu(Abonelik a) {
    final gun = _kalanGun(a);
    final ne = gun == 0 ? 'bugün' : '$gun gün sonra';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Renkler.sari, width: 1.5),
      ),
      child: Row(
        children: [
          AbonelikLogosu(ad: a.ad, boyut: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YAKLAŞAN',
                  style: etiket().copyWith(
                    color: Renkler.murekkep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text('${a.ad} · $ne', style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
          Text(para(a.tutar), style: rakam()),
        ],
      ),
    );
  }

  Widget _satir(BuildContext context, Abonelik a) {
    return InkWell(
      onLongPress: () => _silSor(context, a),
      child: Container(
        height: 64,
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Renkler.cizgi)),
        ),
        child: Row(
          children: [
            AbonelikLogosu(ad: a.ad),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.ad,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Her ayın ${a.gun}. günü',
                    style: const TextStyle(fontSize: 12, color: Renkler.gri),
                  ),
                ],
              ),
            ),
            Text(para(a.tutar), style: rakam()),
          ],
        ),
      ),
    );
  }

  Future<void> _silSor(BuildContext context, Abonelik a) async {
    final sil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('"${a.ad}" silinsin mi?'),
        content: const Text(
          'Daha önce harcamalara eklenmiş ödemeler silinmez.',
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
    if (sil == true) depo.abonelikSil(a.id);
  }

  Future<void> _yeniAbonelik(BuildContext context) async {
    final adKontrol = TextEditingController();
    final tutarKontrol = TextEditingController();
    final gunKontrol = TextEditingController();
    String? hata;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDiyalog) {
            return AlertDialog(
              title: const Text('Yeni abonelik'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: adKontrol,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Adı (örn. Netflix)',
                    ),
                  ),
                  TextField(
                    controller: tutarKontrol,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Aylık tutar (₺)',
                    ),
                  ),
                  TextField(
                    controller: gunKontrol,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Ayın kaçında ödeniyor? (1-31)',
                    ),
                  ),
                  if (hata != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        hata!,
                        style: const TextStyle(color: Renkler.uyari),
                      ),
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
                    final tutar = tutarOku(tutarKontrol.text);
                    final gun = int.tryParse(gunKontrol.text.trim());
                    if (ad.isEmpty ||
                        tutar == null ||
                        tutar <= 0 ||
                        gun == null ||
                        gun < 1 ||
                        gun > 31) {
                      setDiyalog(() => hata = 'Bütün alanları doğru doldur');
                      return;
                    }
                    depo.abonelikEkle(
                      Abonelik(
                        id: depo.yeniId(),
                        ad: ad,
                        tutar: tutar,
                        gun: gun,
                      ),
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
