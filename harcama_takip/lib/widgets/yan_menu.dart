import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/abonelikler_ekrani.dart';
import '../screens/ayarlar_ekrani.dart';
import '../screens/ayin_fisi_ekrani.dart';
import '../screens/islem_ekle_ekrani.dart';
import '../screens/kategoriler_ekrani.dart';
import '../screens/ozet_ekrani.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';

// Soldan açılan menü
class YanMenu extends StatelessWidget {
  const YanMenu({super.key});

  // menüyü kapatıp yeni sayfayı açar
  void _git(BuildContext context, Widget sayfa) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: (_) => sayfa));
  }

  @override
  Widget build(BuildContext context) {
    final simdi = DateTime.now();
    final bekleyen = depo.bekleyenler.length;

    return Drawer(
      backgroundColor: Renkler.kagit,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Renkler.murekkep)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Harcama Takip', style: baslik(boyut: 22)),
                  Text(
                    '${aylarBuyuk[simdi.month - 1]} ${simdi.year}',
                    style: etiket(),
                  ),
                ],
              ),
            ),
            _menuSatiri('Harcamalar', () {
              // ana ekrana dön
              final nav = Navigator.of(context);
              nav.pop();
              nav.popUntil((route) => route.isFirst);
            }),
            _menuSatiri('Aylık özet', () => _git(context, const OzetEkrani())),
            _menuSatiri('Ayın fişi', () {
              // ayın ilk 5 gününde geçen ayın fişini göster
              final ay = simdi.day <= 5
                  ? DateTime(simdi.year, simdi.month - 1)
                  : simdi;
              _git(context, AyinFisiEkrani(yil: ay.year, ay: ay.month));
            }),
            _menuSatiri(
              'Gelir ekle',
              () =>
                  _git(context, const IslemEkleEkrani(baslangicTipi: 'gelir')),
            ),
            _menuSatiri(
              'Abonelikler',
              () => _git(context, const AboneliklerEkrani()),
            ),
            _menuSatiri(
              'Kategoriler',
              () => _git(context, const KategorilerEkrani()),
            ),
            _menuSatiri('Ayarlar', () => _git(context, const AyarlarEkrani())),
            const Spacer(),
            if (bekleyen > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text(
                  'Onay bekleyen $bekleyen gönderim var.',
                  style: const TextStyle(fontSize: 12, color: Renkler.gri),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        FirebaseAuth.instance.currentUser?.email ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Renkler.gri,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final nav = Navigator.of(context);
                      nav.pop();
                      nav.popUntil((route) => route.isFirst);
                      FirebaseAuth.instance.signOut();
                    },
                    style: TextButton.styleFrom(foregroundColor: Renkler.uyari),
                    child: const Text('Çıkış yap'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuSatiri(String yazi, VoidCallback tiklaninca) {
    return InkWell(
      onTap: tiklaninca,
      child: Container(
        width: double.infinity,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.centerLeft,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Renkler.cizgi)),
        ),
        child: Text(yazi, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
