import 'package:flutter/material.dart';
import '../models/islem.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/kategori_secici.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';
import 'islem_ekle_ekrani.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key});

  @override
  Widget build(BuildContext context) {
    // depo değişince (işlem eklenince, silinince) ekran yeniden çizilir
    return ListenableBuilder(
      listenable: depo,
      builder: (context, _) {
        // Firebase'den ilk veriler gelene kadar
        if (!depo.yuklendi) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Renkler.murekkep)),
          );
        }

        final simdi = DateTime.now();
        final gider = depo.toplam(simdi.year, simdi.month, 'gider');
        final gelir = depo.toplam(simdi.year, simdi.month, 'gelir');
        final gecenAy = DateTime(simdi.year, simdi.month - 1);
        final gecenAyGider = depo.toplam(gecenAy.year, gecenAy.month, 'gider');

        final liste = depo.ayinIslemleri(simdi.year, simdi.month);
        liste.sort((a, b) => b.tarih.compareTo(a.tarih));
        final bekleyenler = depo.bekleyenler;

        return Scaffold(
          drawer: const YanMenu(),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ustKisim(simdi, gider, gelir),
                  if (bekleyenler.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _onayKutusu(context, bekleyenler.first),
                  ],
                  const SizedBox(height: 12),
                  Expanded(
                    child: liste.isEmpty
                        ? const Center(
                            child: Text('Bu ay henüz işlem yok',
                                style: TextStyle(color: Renkler.gri)),
                          )
                        : ListView(children: _listeElemanlari(context, liste)),
                  ),
                  if (gider > 0 || gecenAyGider > 0) _kiyasNotu(gider, gecenAyGider),
                  const SizedBox(height: 12),
                  _ekleButonu(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ustKisim(DateTime simdi, double gider, double gelir) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Scaffold'a ulaşmak için Builder lazım
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu, color: Renkler.murekkep),
                tooltip: 'Menü',
              ),
            ),
            const Spacer(),
            Text('${aylarBuyuk[simdi.month - 1]} ${simdi.year}', style: etiket()),
          ],
        ),
        const SizedBox(height: 4),
        Text('Bu ay harcadığın', style: baslik(boyut: 15).copyWith(
          fontWeight: FontWeight.w500,
          color: Renkler.gri,
        )),
        Text('${para(gider)} ₺', style: rakam(boyut: 40)),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text('Gelir '),
            Text('+${para(gelir)}', style: rakam(boyut: 14, renk: Renkler.gelir)),
            const SizedBox(width: 18),
            const Text('Kalan '),
            Text(para(gelir - gider), style: rakam(boyut: 14)),
          ],
        ),
      ],
    );
  }

  // SMS'ten gelen para gönderimi için "gider mi?" kutusu
  Widget _onayKutusu(BuildContext context, Islem islem) {
    final kime = islem.not.isEmpty ? 'Para gönderimi' : 'Gönderim (${islem.not})';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8DB),
        border: Border.all(color: Renkler.murekkep, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ONAY BEKLİYOR · ${depo.bekleyenler.length}',
              style: etiket().copyWith(
                color: Renkler.murekkep,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 8),
          Text('$kime: ${para(islem.tutar)} ₺. Giderlere ekleyelim mi?',
              style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _duzButon(
                  yazi: 'Ekle',
                  dolu: true,
                  tiklaninca: () async {
                    final kategoriId = await kategoriSec(context, 'gider');
                    if (kategoriId != null) depo.onayla(islem.id, kategoriId);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _duzButon(
                  yazi: 'Gider değil',
                  dolu: false,
                  tiklaninca: () => depo.islemSil(islem.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _listeElemanlari(BuildContext context, List<Islem> liste) {
    final elemanlar = <Widget>[];
    String? sonBaslik;

    for (final islem in liste) {
      final gunYazisi = _gunBasligi(islem.tarih);
      // gün değiştiyse araya başlık koy
      if (gunYazisi != sonBaslik) {
        elemanlar.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(gunYazisi, style: etiket()),
        ));
        sonBaslik = gunYazisi;
      }
      elemanlar.add(_islemSatiri(context, islem));
    }
    return elemanlar;
  }

  String _gunBasligi(DateTime tarih) {
    final bugun = DateTime.now();
    if (ayniGun(tarih, bugun)) return 'BUGÜN';
    if (ayniGun(tarih, bugun.subtract(const Duration(days: 1)))) return 'DÜN';
    return '${tarih.day} ${aylarBuyuk[tarih.month - 1]}';
  }

  Widget _islemSatiri(BuildContext context, Islem islem) {
    final kategori = depo.kategoriBul(islem.kategoriId);
    final gelirMi = islem.tip == 'gelir';

    String satirYazisi;
    if (islem.not.isNotEmpty) {
      satirYazisi = islem.not;
    } else if (kategori != null) {
      satirYazisi = kategori.ad;
    } else {
      satirYazisi = 'Kart harcaması';
    }

    return InkWell(
      // kategorisi yoksa dokununca seçtir
      onTap: kategori == null
          ? () async {
              final kategoriId = await kategoriSec(context, islem.tip);
              if (kategoriId != null) depo.kategoriAta(islem.id, kategoriId);
            }
          : null,
      // uzun basınca silme
      onLongPress: () => _silSor(context, islem),
      child: Container(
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
                  Text(satirYazisi,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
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
                        Container(width: 7, height: 7, color: Color(kategori.renk)),
                        const SizedBox(width: 5),
                        Text(kategori.ad,
                            style: const TextStyle(fontSize: 12, color: Renkler.gri)),
                      ],
                    ),
                ],
              ),
            ),
            Text(
              '${gelirMi ? '+' : '−'}${para(islem.tutar)}',
              style: rakam(renk: gelirMi ? Renkler.gelir : Renkler.murekkep),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _silSor(BuildContext context, Islem islem) async {
    final sil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        title: const Text('Silinsin mi?'),
        content: Text('${para(islem.tutar)} ₺ tutarındaki işlem silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç', style: TextStyle(color: Renkler.murekkep)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Renkler.uyari)),
          ),
        ],
      ),
    );
    if (sil == true) depo.islemSil(islem.id);
  }

  Widget _kiyasNotu(double buAy, double gecenAy) {
    final fark = buAy - gecenAy;
    final yazi = fark >= 0 ? '${para(fark)} ₺ daha fazla' : '${para(-fark)} ₺ daha az';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Renkler.murekkep)),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 13),
          children: [
            const TextSpan(text: 'Geçen aya göre '),
            TextSpan(
              text: yazi,
              style: rakam(boyut: 13).copyWith(backgroundColor: Renkler.sari),
            ),
            const TextSpan(text: ' harcadın.'),
          ],
        ),
      ),
    );
  }

  Widget _ekleButonu(BuildContext context) {
    return _duzButon(
      yazi: '+ Harcama ekle',
      dolu: true,
      yukseklik: 54,
      tiklaninca: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const IslemEkleEkrani()),
      ),
    );
  }

  // köşeleri keskin, düz buton
  Widget _duzButon({
    required String yazi,
    required bool dolu,
    required VoidCallback tiklaninca,
    double yukseklik = 44,
  }) {
    return SizedBox(
      width: double.infinity,
      height: yukseklik,
      child: TextButton(
        onPressed: tiklaninca,
        style: TextButton.styleFrom(
          backgroundColor: dolu ? Renkler.murekkep : Colors.transparent,
          foregroundColor: dolu ? Renkler.kagit : Renkler.murekkep,
          shape: RoundedRectangleBorder(
            side: dolu
                ? BorderSide.none
                : const BorderSide(color: Renkler.murekkep, width: 1.5),
          ),
        ),
        child: Text(yazi, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
