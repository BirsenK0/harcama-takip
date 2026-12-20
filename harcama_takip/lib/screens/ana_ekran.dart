import 'package:flutter/material.dart';

import '../models/islem.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/kart_gorunumu.dart';
import '../widgets/kategori_secici.dart';
import '../widgets/pencereler.dart';
import '../widgets/yan_menu.dart';
import '../yardimci.dart';
import 'islem_ekle_ekrani.dart';
import 'kart_ekle_ekrani.dart';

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
            body: Center(
              child: CircularProgressIndicator(color: Renkler.murekkep),
            ),
          );
        }

        final simdi = DateTime.now();
        final gider = depo.toplam(simdi.year, simdi.month, 'gider');

        final liste = depo.ayinIslemleri(simdi.year, simdi.month);
        liste.sort((a, b) => b.tarih.compareTo(a.tarih));
        final bekleyenler = depo.bekleyenler;

        return Scaffold(
          drawer: const YanMenu(),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _ustKisim(simdi, gider),
                const SizedBox(height: 20),
                _kartlar(context),
                const SizedBox(height: 20),
                _butonlar(context),
                if (bekleyenler.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _onayKutusu(context, bekleyenler.first),
                ],
                if (gider > 0) ...[
                  const SizedBox(height: 24),
                  _kategoriCubugu(simdi, gider),
                ],
                const SizedBox(height: 24),
                Text('Son işlemler', style: baslik(boyut: 17)),
                if (liste.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Bu ay henüz işlem yok',
                      style: TextStyle(color: Renkler.gri),
                    ),
                  ),
                ..._listeElemanlari(context, liste),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _ustKisim(DateTime simdi, double gider) {
    final kartVar = depo.hesaplar.isNotEmpty;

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
            Text(
              '${aylarBuyuk[simdi.month - 1]} ${simdi.year}',
              style: etiket(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // kart yoksa toplam bakiye anlamsız, direkt harcamayı gösteriyoruz
        Text(
          kartVar ? 'Kartlarındaki toplam' : 'Bu ay harcadığın',
          style: const TextStyle(fontSize: 13, color: Renkler.gri),
        ),
        Text(
          '${para(kartVar ? depo.toplamBakiye : gider)} ₺',
          style: rakam(boyut: 46).copyWith(letterSpacing: -1, height: 1.1),
        ),
        if (kartVar)
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 13, color: Renkler.gri),
              children: [
                const TextSpan(text: 'Bu ay harcadığın: '),
                TextSpan(
                  text: '${para(gider)} ₺',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Renkler.murekkep,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // yana kayan kartlar, en sonda "+ Kart ekle"
  Widget _kartlar(BuildContext context) {
    return SizedBox(
      height: 140,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          for (final h in depo.hesaplar) ...[
            KartGorunumu(
              ad: h.ad,
              son4: h.son4,
              bakiye: depo.bakiye(h),
              renk: h.renk,
              altYazi: _guncellemeYazisi(h.sonGuncelleme),
              guncelle: () => bakiyeGuncelleAc(context, h),
            ),
            const SizedBox(width: 12),
          ],
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KartEkleEkrani()),
            ),
            child: Container(
              width: depo.hesaplar.isEmpty ? 236 : 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Renkler.gri, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                depo.hesaplar.isEmpty ? '+ İlk kartını ekle' : '+ Kart ekle',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Renkler.gelir,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _guncellemeYazisi(DateTime tarih) {
    final gun = DateTime.now().difference(tarih).inDays;
    if (gun == 0) return 'Bugün güncellendi';
    if (gun == 1) return 'Dün güncellendi';
    return '$gun gün önce güncellendi';
  }

  Widget _butonlar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buton(
            '− Harcama',
            true,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const IslemEkleEkrani()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buton(
            '+ Gelir',
            false,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const IslemEkleEkrani(baslangicTipi: 'gelir'),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: _buton('⇄ Virman', false, () => virmanAc(context))),
      ],
    );
  }

  Widget _buton(String yazi, bool dolu, VoidCallback tiklaninca) {
    return SizedBox(
      height: 56,
      child: TextButton(
        onPressed: tiklaninca,
        style: TextButton.styleFrom(
          backgroundColor: dolu ? Renkler.murekkep : Renkler.kutu,
          foregroundColor: dolu ? Renkler.kagit : Renkler.murekkep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: dolu
                ? BorderSide.none
                : const BorderSide(color: Renkler.cizgi),
          ),
        ),
        child: Text(
          yazi,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // SMS'ten gelen para gönderimi: harcama mı, kendi hesabına mı?
  Widget _onayKutusu(BuildContext context, Islem islem) {
    final kime = islem.not.isEmpty ? 'Para gönderimi' : islem.not;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Renkler.sari, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Onay bekleyen', style: baslik(boyut: 17))),
              Text(
                '${depo.bekleyenler.length} tane · SMS',
                style: const TextStyle(fontSize: 12, color: Renkler.gri),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${para(islem.tutar)} ₺ · $kime',
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 2),
          const Text(
            'Bu bir harcama mı, yoksa kendi hesabına mı gönderdin?',
            style: TextStyle(fontSize: 12, color: Renkler.gri),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _kucukButon('Harcama', true, () async {
                  final kategoriId = await kategoriSec(context, 'gider');
                  if (kategoriId != null) depo.onayla(islem.id, kategoriId);
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _kucukButon('Virman', false, () async {
                  final hedef = await hedefKartSec(context);
                  if (hedef != null) depo.virmanaCevir(islem.id, hedef);
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () => depo.islemSil(islem.id),
                  style: TextButton.styleFrom(
                    foregroundColor: Renkler.gri,
                    minimumSize: const Size(0, 44),
                  ),
                  child: const Text('Yok say'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kucukButon(String yazi, bool dolu, VoidCallback tiklaninca) {
    return SizedBox(
      height: 44,
      child: TextButton(
        onPressed: tiklaninca,
        style: TextButton.styleFrom(
          backgroundColor: dolu ? Renkler.murekkep : Renkler.kutu,
          foregroundColor: dolu ? Colors.white : Renkler.murekkep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: dolu
                ? BorderSide.none
                : const BorderSide(color: Renkler.cizgi),
          ),
        ),
        child: Text(yazi, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  // bu ayın harcamaları kategorilere göre tek bir renkli çubukta
  Widget _kategoriCubugu(DateTime simdi, double gider) {
    final parcalar = <_Parca>[];
    for (final k in depo.tipinKategorileri('gider')) {
      final tutar = depo.toplam(
        simdi.year,
        simdi.month,
        'gider',
        kategoriId: k.id,
      );
      if (tutar > 0) parcalar.add(_Parca(k.ad, tutar, Color(k.renk)));
    }
    final kategorisiz = depo.toplam(
      simdi.year,
      simdi.month,
      'gider',
      kategoriId: '',
    );
    if (kategorisiz > 0)
      parcalar.add(_Parca('Kategorisiz', kategorisiz, Renkler.cizgi));
    parcalar.sort((a, b) => b.tutar.compareTo(a.tutar));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text('Bu ay nereye gitti', style: baslik(boyut: 17)),
            ),
            // Ayarlar'dan bütçe girildiyse ne kadar kaldığını göster
            if (depo.aylikButce > 0)
              Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 13, color: Renkler.gri),
                  children: [
                    TextSpan(
                      text: '${para((depo.aylikButce - gider).abs())} ₺',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: gider > depo.aylikButce
                            ? Renkler.uyari
                            : Renkler.murekkep,
                      ),
                    ),
                    TextSpan(
                      text: gider > depo.aylikButce ? ' aştın' : ' kaldı',
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                // her parçanın genişliği tutarıyla orantılı
                for (final p in parcalar)
                  Expanded(
                    flex: (p.tutar * 100 / gider).round().clamp(1, 100),
                    child: Container(color: p.renk),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            // en büyük 3 tanesini yazıyla göster
            for (final p in parcalar.take(3))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: p.renk,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${p.ad} ${para(p.tutar)} ₺',
                    style: const TextStyle(fontSize: 12, color: Renkler.gri),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _listeElemanlari(BuildContext context, List<Islem> liste) {
    final elemanlar = <Widget>[];
    String? sonBaslik;

    for (final islem in liste) {
      final gunYazisi = _gunBasligi(islem.tarih);
      // gün değiştiyse araya başlık koy
      if (gunYazisi != sonBaslik) {
        elemanlar.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text(gunYazisi, style: etiket()),
          ),
        );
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

  String _hesapAdi(String id) {
    if (id.isEmpty) return 'Başka hesap';
    return depo.hesapBul(id)?.ad ?? 'Silinmiş kart';
  }

  Widget _islemSatiri(BuildContext context, Islem islem) {
    final virmanMi = islem.tip == 'virman';
    final gelirMi = islem.tip == 'gelir';
    final kategori = depo.kategoriBul(islem.kategoriId);
    // virmanın kategorisi olmaz, "Kategori seç" çıkmasın
    final kategoriSor = kategori == null && !virmanMi;

    String satirYazisi;
    if (virmanMi) {
      satirYazisi = 'Virman';
    } else if (islem.not.isNotEmpty) {
      satirYazisi = islem.not;
    } else if (kategori != null) {
      satirYazisi = kategori.ad;
    } else {
      satirYazisi = 'Kart harcaması';
    }

    // alt satır: kategori · kart
    String altYazi;
    if (virmanMi) {
      altYazi =
          '${_hesapAdi(islem.hesapId)} → ${_hesapAdi(islem.hedefHesapId)}';
    } else {
      altYazi = kategori?.ad ?? '';
      if (islem.hesapId.isNotEmpty) altYazi += ' · ${_hesapAdi(islem.hesapId)}';
    }

    String tutarYazisi;
    Color tutarRengi = Renkler.murekkep;
    if (virmanMi) {
      tutarYazisi = para(islem.tutar);
      tutarRengi = Renkler.gri;
    } else if (gelirMi) {
      tutarYazisi = '+${para(islem.tutar)}';
      tutarRengi = Renkler.gelir;
    } else {
      tutarYazisi = '−${para(islem.tutar)}';
    }

    return InkWell(
      // kategorisi yoksa dokununca seçtir
      onTap: kategoriSor
          ? () async {
              final kategoriId = await kategoriSec(context, islem.tip);
              if (kategoriId != null) depo.kategoriAta(islem.id, kategoriId);
            }
          : null,
      // uzun basınca silme
      onLongPress: () => _silSor(context, islem),
      child: Container(
        height: 60,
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
                    satirYazisi,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  if (kategoriSor)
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
                    Text(
                      altYazi,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Renkler.gri),
                    ),
                ],
              ),
            ),
            Text('$tutarYazisi ₺', style: rakam(renk: tutarRengi)),
          ],
        ),
      ),
    );
  }

  Future<void> _silSor(BuildContext context, Islem islem) async {
    final sil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silinsin mi?'),
        content: Text('${para(islem.tutar)} ₺ tutarındaki işlem silinecek.'),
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
    if (sil == true) depo.islemSil(islem.id);
  }
}

// kategori çubuğundaki bir parça
class _Parca {
  final String ad;
  final double tutar;
  final Color renk;
  _Parca(this.ad, this.tutar, this.renk);
}
