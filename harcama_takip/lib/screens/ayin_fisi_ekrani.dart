import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../models/islem.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';
import 'ozet_ekrani.dart';

// Ay sonu hikâyesi: dokundukça ilerleyen 6 tam ekran kart
class AyinFisiEkrani extends StatefulWidget {
  final int yil;
  final int ay;

  const AyinFisiEkrani({super.key, required this.yil, required this.ay});

  @override
  State<AyinFisiEkrani> createState() => _AyinFisiEkraniState();
}

class _AyinFisiEkraniState extends State<AyinFisiEkrani> {
  final _sayfalar = PageController();
  int _sayfa = 0;
  late final FisVerisi _v;
  final _fisAnahtari = GlobalKey(); // paylaşırken fişin resmini almak için

  @override
  void initState() {
    super.initState();
    _v = FisVerisi.hesapla(widget.yil, widget.ay);
  }

  @override
  void dispose() {
    _sayfalar.dispose();
    super.dispose();
  }

  // ekranın sol üçte birine dokununca geri, gerisine dokununca ileri
  void _dokunuldu(TapUpDetails detay, int sayfaSayisi) {
    final genislik = MediaQuery.of(context).size.width;
    if (detay.globalPosition.dx < genislik / 3) {
      if (_sayfa > 0)
        _sayfalar.previousPage(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
    } else if (_sayfa < sayfaSayisi - 1) {
      _sayfalar.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  // fişi resim olarak paylaşır
  Future<void> _fisiPaylas() async {
    try {
      final sinir =
          _fisAnahtari.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (sinir == null) return;
      final resim = await sinir.toImage(pixelRatio: 3);
      final veri = await resim.toByteData(format: ui.ImageByteFormat.png);
      if (veri == null) return;

      final dosya = XFile.fromData(
        veri.buffer.asUint8List(),
        mimeType: 'image/png',
        name: 'ayin_fisi.png',
      );
      await SharePlus.instance.share(ShareParams(files: [dosya]));
    } catch (e) {
      // bazı tarayıcılar resim paylaşmaya izin vermiyor
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paylaşılamadı, ekran görüntüsü alabilirsin'),
        ),
      );
    }
  }

  Future<void> _notYaz() async {
    final kutu = TextEditingController(
      text: depo.ayNotu(widget.yil, widget.ay),
    );
    final kaydet = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gelecek ay neyi farklı yapmak istersin?'),
        content: TextField(
          controller: kutu,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Dışarıda yemeği haftada 2\'ye düşüreyim',
          ),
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
            child: const Text(
              'Kaydet',
              style: TextStyle(
                color: Renkler.gelir,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (kaydet == true) {
      depo.ayNotuKaydet(widget.yil, widget.ay, kutu.text.trim());
      setState(() {}); // fişin altındaki not yenilensin
    }
  }

  @override
  Widget build(BuildContext context) {
    // bu ay hiç harcama yoksa hikâye anlamsız
    if (_v.toplam == 0) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${aylar[widget.ay - 1]} ayında henüz harcama yok',
                  style: const TextStyle(color: Renkler.gri),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kapat'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final kartlar = <Widget>[
      _kapak(),
      _kategoriler(),
      if (_v.favoriYer != null) _favoriYer(),
      if (_v.kucukAmaCok != null) _kucukAmaCok(),
      _harcamasizGunler(),
      _fis(),
    ];

    return Scaffold(
      body: GestureDetector(
        onTapUp: (d) => _dokunuldu(d, kartlar.length),
        child: Stack(
          children: [
            PageView(
              controller: _sayfalar,
              onPageChanged: (i) => setState(() => _sayfa = i),
              children: kartlar,
            ),
            // üstteki ilerleme çizgileri ve kapat butonu
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 0),
                child: Row(
                  children: [
                    for (int i = 0; i < kartlar.length; i++) ...[
                      Expanded(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: _cizgiRengi(i),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: _yaziRengi()),
                      tooltip: 'Kapat',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // açık zeminli sayfalarda çizgiler koyu, koyu zeminlilerde açık
  Color _yaziRengi() {
    final acikSayfa = _sayfa == 1 || (_sayfayiBul('harcamasiz') == _sayfa);
    return acikSayfa ? Renkler.murekkep : Renkler.kagit;
  }

  Color _cizgiRengi(int i) {
    final renk = _yaziRengi();
    return i <= _sayfa ? renk : renk.withValues(alpha: 0.3);
  }

  // harcamasız günler sayfası kaçıncı sırada (bazı sayfalar çıkmayabiliyor)
  int _sayfayiBul(String ad) {
    if (ad != 'harcamasiz') return -1;
    int sira = 2;
    if (_v.favoriYer != null) sira++;
    if (_v.kucukAmaCok != null) sira++;
    return sira;
  }

  // ---------- ortak parçalar ----------

  TextStyle _mono({double boyut = 13, Color renk = Renkler.kagit}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: boyut,
      letterSpacing: 2,
      color: renk,
    );
  }

  TextStyle _dev(double boyut, Color renk) {
    return rakam(
      boyut: boyut,
      kalinlik: FontWeight.w800,
      renk: renk,
    ).copyWith(height: 0.95, letterSpacing: -boyut / 30);
  }

  Widget _sayfaKabi(Color zemin, List<Widget> icerik) {
    return Container(
      color: zemin,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 70, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: icerik,
          ),
        ),
      ),
    );
  }

  // ---------- 1. kapak ----------

  Widget _kapak() {
    return Container(
      color: Renkler.yesil,
      child: Stack(
        children: [
          // süs: hardal halka ve kiremit nokta
          Positioned(
            right: -70,
            top: 160,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Renkler.sari, width: 26),
              ),
            ),
          ),
          Positioned(
            right: 40,
            top: 255,
            child: Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Renkler.kiremit,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 70, 22, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HARCAMA TAKİP · ${aylarBuyuk[widget.ay - 1]} ${widget.yil}',
                    style: _mono(),
                  ),
                  const Spacer(),
                  Text(
                    "${aylar[widget.ay - 1]}'ın\nfişi\nkesildi.",
                    style: _dev(60, Renkler.kagit),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${_v.gunSayisi} gün, ${_v.islemSayisi} harcama. Bakalım paran nereye gitti.',
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.4,
                      color: Renkler.kagit,
                    ),
                  ),
                  if (_v.gecenAyNotu.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Geçen ay kendine şunu yazmıştın: "${_v.gecenAyNotu}"',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: Renkler.kagit,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Dokun, devam et →',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 2. kategoriler ----------

  Widget _kategoriler() {
    final k = _v.kategoriler;
    final fark = _v.toplam - _v.gecenAy;

    Widget blok(
      Dilim d,
      Color zemin,
      Color yazi,
      double yukseklik,
      double yaziBoyut,
    ) {
      return Container(
        height: yukseklik,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: zemin,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              d.ad,
              overflow: TextOverflow.ellipsis,
              style: _dev(yaziBoyut, yazi),
            ),
            const SizedBox(height: 4),
            Text(
              '%${d.yuzde} · ${para(d.tutar)} ₺',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: yazi,
              ),
            ),
          ],
        ),
      );
    }

    return _sayfaKabi(Renkler.sari, [
      Text('BU AY TOPLAM', style: _mono(renk: Renkler.murekkep)),
      const SizedBox(height: 8),
      Text('${para(_v.toplam)} ₺', style: _dev(56, Renkler.murekkep)),
      const SizedBox(height: 8),
      if (_v.gecenAy > 0)
        Text(
          'Geçen aydan ${para(fark.abs())} ₺ ${fark >= 0 ? 'fazla' : 'az'}.',
          style: const TextStyle(fontSize: 16, color: Renkler.murekkep),
        ),
      const Spacer(),
      if (k.isNotEmpty) blok(k[0], Renkler.yesil, Renkler.kagit, 190, 30),
      if (k.length > 1) ...[
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 58,
              child: blok(k[1], Renkler.kiremit, Colors.white, 140, 22),
            ),
            if (k.length > 2) ...[
              const SizedBox(width: 6),
              Expanded(
                flex: 42,
                child: blok(k[2], Renkler.murekkep, Renkler.kagit, 140, 17),
              ),
            ],
          ],
        ),
      ],
      const SizedBox(height: 14),
      Text(
        'Her 10 liranın ${(k.first.yuzde / 10).round()}\'${_ekGetir((k.first.yuzde / 10).round())} ${k.first.ad.toLowerCase()} için gitti.',
        style: const TextStyle(fontSize: 15, color: Renkler.murekkep),
      ),
    ]);
  }

  // "4'ü", "3'ü", "2'si" gibi sayı ekleri
  String _ekGetir(int sayi) {
    const ekler = {
      0: 'ı',
      1: 'i',
      2: 'si',
      3: 'ü',
      4: 'ü',
      5: 'i',
      6: 'sı',
      7: 'si',
      8: 'i',
      9: 'u',
      10: 'u',
    };
    return ekler[sayi] ?? 'i';
  }

  // ---------- 3. en çok gidilen yer ----------

  Widget _favoriYer() {
    final f = _v.favoriYer!;
    final digerleri = _v.yerler.skip(1).take(3).toList();

    return _sayfaKabi(Renkler.kiremit, [
      Text('EN ÇOK GİTTİĞİN YER', style: _mono(renk: Colors.white)),
      const SizedBox(height: 18),
      Text('${f.sayi}', style: _dev(200, Colors.white)),
      const SizedBox(height: 8),
      Text('kez ${f.ad}.', style: _dev(42, Colors.white)),
      const SizedBox(height: 20),
      Text(
        'Toplam ${para(f.tutar)} ₺ bıraktın.',
        style: const TextStyle(fontSize: 16, color: Colors.white),
      ),
      const Spacer(),
      if (digerleri.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Renkler.kagit,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SONRAKİ SIRADAKİLER',
                style: _mono(boyut: 11, renk: Renkler.gri),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < digerleri.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(
                        '${i + 2}. ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Expanded(
                        child: Text(
                          digerleri[i].ad,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text('${digerleri[i].sayi} kez'),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ]);
  }

  // ---------- 4. küçük ama çok ----------

  Widget _kucukAmaCok() {
    final k = _v.kucukAmaCok!;
    final ortalama = k.tutar / k.sayi;
    // haftada ikisinden vazgeçse ayda ne kalırdı
    final kalirdi = ortalama * 8;

    return _sayfaKabi(Renkler.murekkep, [
      Text('KÜÇÜK AMA ÇOK', style: _mono(renk: Renkler.sari)),
      const SizedBox(height: 18),
      Text(
        'Bu ay\n${k.sayi} kez\n${k.ad.toLowerCase()}.',
        style: _dev(50, Renkler.kagit),
      ),
      const SizedBox(height: 30),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (int i = 0; i < k.sayi && i < 24; i++)
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Renkler.sari,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
      const Spacer(),
      Text('${para(k.tutar)} ₺', style: _dev(40, Renkler.sari)),
      const SizedBox(height: 8),
      Text(
        'Tanesi ortalama ${para(ortalama.roundToDouble())} ₺. Haftada ikisinden vazgeçsen ayda yaklaşık ${para(kalirdi.roundToDouble())} ₺ cebinde kalırdı.',
        style: const TextStyle(
          fontSize: 16,
          height: 1.45,
          color: Renkler.kagit,
        ),
      ),
    ]);
  }

  // ---------- 5. harcamasız günler ----------

  Widget _harcamasizGunler() {
    final ilkGun = DateTime(widget.yil, widget.ay, 1);
    final bosluk = ilkGun.weekday - 1; // pazartesi 0
    const gunAdlari = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

    return _sayfaKabi(Renkler.kagit, [
      Text('CÜZDANIN DİNLENDİ', style: _mono(renk: Renkler.yesil)),
      const SizedBox(height: 18),
      Text('${_v.bosGunler.length} gün', style: _dev(50, Renkler.yesil)),
      Text('hiç para\nharcamadın.', style: _dev(50, Renkler.murekkep)),
      const SizedBox(height: 26),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final g in gunAdlari)
            Center(
              child: Text(
                g,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: Renkler.gri,
                ),
              ),
            ),
          for (int i = 0; i < bosluk; i++) const SizedBox(),
          for (int gun = 1; gun <= _v.gunSayisi; gun++) _takvimGunu(gun),
        ],
      ),
      const Spacer(),
      Row(
        children: [
          Expanded(
            child: _kucukKart(
              'En uzun seri',
              '${_v.enUzunSeri} gün',
              Renkler.yesil,
              Renkler.kagit,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _kucukKart(
              'En pahalı gün',
              _v.pahaliGun == 0
                  ? '-'
                  : '${_v.pahaliGun} ${aylar[widget.ay - 1]}',
              Renkler.kutu,
              Renkler.murekkep,
            ),
          ),
        ],
      ),
    ]);
  }

  Widget _takvimGunu(int gun) {
    Color zemin = const Color(0xFFE6E1D7);
    Color yazi = const Color(0xFF4A463F);
    if (_v.bosGunler.contains(gun)) {
      zemin = Renkler.yesil;
      yazi = Renkler.kagit;
    } else if (gun == _v.pahaliGun) {
      zemin = Renkler.kiremit;
      yazi = Colors.white;
    } else if (gun > _v.bugunGunu) {
      zemin = Colors.transparent; // henüz gelmemiş günler
    }

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: zemin,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$gun',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: yazi,
        ),
      ),
    );
  }

  Widget _kucukKart(String baslik, String deger, Color zemin, Color yazi) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: zemin,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: zemin == Renkler.kutu ? Renkler.cizgi : zemin,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: TextStyle(fontSize: 12, color: yazi.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 2),
          Text(deger, style: _dev(24, yazi)),
        ],
      ),
    );
  }

  // ---------- 6. ayın fişi ----------

  Widget _fis() {
    final m = GoogleFonts.jetBrainsMono(fontSize: 13, color: Renkler.murekkep);
    final kalin = m.copyWith(fontWeight: FontWeight.w700);
    const cizgi = '- - - - - - - - - - - - - - - - -';

    Widget satir(String sol, String sag, {TextStyle? stil}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(
                sol,
                overflow: TextOverflow.ellipsis,
                style: stil ?? m,
              ),
            ),
            Text(sag, style: stil ?? m),
          ],
        ),
      );
    }

    return Container(
      color: Renkler.yesil,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 60, 22, 24),
          child: Column(
            children: [
              // fiş hafif eğik dursun
              Transform.rotate(
                angle: -0.025,
                child: RepaintBoundary(
                  key: _fisAnahtari,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                    color: const Color(0xFFFBFAF7),
                    child: Column(
                      children: [
                        Text(
                          'AYIN FİŞİ',
                          style: kalin.copyWith(fontSize: 15, letterSpacing: 2),
                        ),
                        Text(
                          '${aylarBuyuk[widget.ay - 1]} ${widget.yil}',
                          style: m.copyWith(fontSize: 11, color: Renkler.gri),
                        ),
                        Text(cizgi, style: m.copyWith(color: Renkler.cizgi)),
                        for (final d in _v.kategoriler.take(5))
                          satir(d.ad.toUpperCase(), para(d.tutar)),
                        Text(cizgi, style: m.copyWith(color: Renkler.cizgi)),
                        satir(
                          'TOPLAM',
                          '${para(_v.toplam)} ₺',
                          stil: kalin.copyWith(fontSize: 16),
                        ),
                        if (_v.gelir > 0) ...[
                          satir('GELİR', '${para(_v.gelir)} ₺'),
                          satir(
                            'KENARA KALAN',
                            '${para(_v.gelir - _v.toplam)} ₺',
                            stil: kalin.copyWith(color: Renkler.gelir),
                          ),
                        ],
                        if (_v.kayitDisi > 0)
                          satir('KAYDA GEÇMEYEN', '${para(_v.kayitDisi)} ₺'),
                        Text(cizgi, style: m.copyWith(color: Renkler.cizgi)),
                        if (_v.favoriYer != null)
                          satir(
                            'FAVORİ YER',
                            '${_v.favoriYer!.ad.toUpperCase()} ×${_v.favoriYer!.sayi}',
                          ),
                        satir('HARCAMASIZ GÜN', '${_v.bosGunler.length}'),
                        const SizedBox(height: 6),
                        Text(
                          'GELECEK AY GÖRÜŞÜRÜZ',
                          style: m.copyWith(fontSize: 11, color: Renkler.gri),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // gelecek ay notu
              GestureDetector(
                onTap: _notYaz,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    depo.ayNotu(widget.yil, widget.ay).isEmpty
                        ? '+ Gelecek ay neyi farklı yapmak istersin? Not yaz'
                        : 'Gelecek ay için notun: "${depo.ayNotu(widget.yil, widget.ay)}"',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Renkler.kagit,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton(
                  onPressed: _fisiPaylas,
                  style: TextButton.styleFrom(
                    backgroundColor: Renkler.sari,
                    foregroundColor: Renkler.murekkep,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Fişi paylaş',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                OzetEkrani(yil: widget.yil, ay: widget.ay),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Renkler.kagit,
                          side: const BorderSide(
                            color: Colors.white54,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Detayları gör',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: Renkler.kagit,
                          foregroundColor: Renkler.murekkep,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Kapat',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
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

// ---------- hesaplamalar ----------

class Dilim {
  final String ad;
  final double tutar;
  final int yuzde;
  Dilim(this.ad, this.tutar, this.yuzde);
}

class Yer {
  final String ad;
  int sayi = 0;
  double tutar = 0;
  Yer(this.ad);
}

// Fişte gösterilecek her şeyi bir kere hesaplayıp tutuyoruz
class FisVerisi {
  double toplam = 0;
  double gecenAy = 0;
  double gelir = 0;
  double kayitDisi = 0;
  int islemSayisi = 0;
  int gunSayisi = 0;
  int bugunGunu =
      0; // içinde bulunulan aysa bugünün günü, geçmiş aysa ayın son günü
  List<Dilim> kategoriler = [];
  List<Yer> yerler = [];
  Yer? favoriYer;
  Yer? kucukAmaCok;
  Set<int> bosGunler = {};
  int enUzunSeri = 0;
  int pahaliGun = 0;
  Islem? enBuyuk; // ayın en büyük tek harcaması
  String gecenAyNotu = ''; // geçen ayın fişinde yazılan not

  FisVerisi.hesapla(int yil, int ay) {
    final onceki = DateTime(yil, ay - 1);
    toplam = depo.toplam(yil, ay, 'gider');
    gecenAy = depo.toplam(onceki.year, onceki.month, 'gider');
    gelir = depo.toplam(yil, ay, 'gelir');
    kayitDisi = depo.kayitDisiToplam(yil, ay);
    gunSayisi = DateTime(yil, ay + 1, 0).day;
    gecenAyNotu = depo.ayNotu(onceki.year, onceki.month);

    final bugun = DateTime.now();
    bugunGunu = (bugun.year == yil && bugun.month == ay)
        ? bugun.day
        : gunSayisi;

    final giderler = <Islem>[
      for (final i in depo.ayinIslemleri(yil, ay))
        if (i.tip == 'gider') i,
    ];
    islemSayisi = giderler.length;
    if (toplam == 0) return;

    for (final i in giderler) {
      if (enBuyuk == null || i.tutar > enBuyuk!.tutar) enBuyuk = i;
    }

    // kategoriler, büyükten küçüğe
    for (final k in depo.tipinKategorileri('gider')) {
      final t = depo.toplam(yil, ay, 'gider', kategoriId: k.id);
      if (t > 0) kategoriler.add(Dilim(k.ad, t, (t * 100 / toplam).round()));
    }
    final kategorisiz = depo.toplam(yil, ay, 'gider', kategoriId: '');
    if (kategorisiz > 0) {
      kategoriler.add(
        Dilim('Kategorisiz', kategorisiz, (kategorisiz * 100 / toplam).round()),
      );
    }
    kategoriler.sort((a, b) => b.tutar.compareTo(a.tutar));

    // aynı notla yapılan harcamaları yer olarak sayıyoruz (Migros, Kahve...)
    final yerHaritasi = <String, Yer>{};
    for (final i in giderler) {
      if (i.not.isEmpty || i.kaynak == 'duzeltme') continue;
      final anahtar = i.not.toLowerCase();
      final yer = yerHaritasi.putIfAbsent(anahtar, () => Yer(i.not));
      yer.sayi++;
      yer.tutar += i.tutar;
    }
    yerler = yerHaritasi.values.where((y) => y.sayi >= 2).toList()
      ..sort((a, b) => b.sayi.compareTo(a.sayi));
    if (yerler.isNotEmpty) favoriYer = yerler.first;

    // ortalaması 200 TL'den az olup en çok tekrar eden şey
    for (final y in yerler) {
      if (y != favoriYer && y.sayi >= 4 && y.tutar / y.sayi <= 200) {
        kucukAmaCok = y;
        break;
      }
    }

    // gün gün harcamalar
    final gunluk = <int, double>{};
    for (final i in giderler) {
      gunluk[i.tarih.day] = (gunluk[i.tarih.day] ?? 0) + i.tutar;
    }
    double enCok = 0;
    gunluk.forEach((gun, tutar) {
      if (tutar > enCok) {
        enCok = tutar;
        pahaliGun = gun;
      }
    });

    // harcamasız günler ve en uzun seri (sadece bugüne kadar)
    int seri = 0;
    for (int gun = 1; gun <= bugunGunu; gun++) {
      if (!gunluk.containsKey(gun)) {
        bosGunler.add(gun);
        seri++;
        if (seri > enUzunSeri) enUzunSeri = seri;
      } else {
        seri = 0;
      }
    }
  }
}
