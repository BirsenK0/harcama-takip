import 'package:flutter/material.dart';

import '../models/islem.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/kategori_secici.dart';
import '../yardimci.dart';

// Gider ya da gelir ekleme ekranı, kendi tuş takımıyla
class IslemEkleEkrani extends StatefulWidget {
  final String baslangicTipi; // "gider" ya da "gelir"

  const IslemEkleEkrani({super.key, this.baslangicTipi = 'gider'});

  @override
  State<IslemEkleEkrani> createState() => _IslemEkleEkraniState();
}

class _IslemEkleEkraniState extends State<IslemEkleEkrani> {
  final _notKontrol = TextEditingController();

  late String _tip;
  String _tutar = ''; // tuş takımından yazılan, örn. "85" ya da "12,5"
  String? _kategoriId;
  String _hesapId = '';
  DateTime _tarih = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tip = widget.baslangicTipi;
    // tek kart varsa direkt onu seçelim
    if (depo.hesaplar.length == 1) _hesapId = depo.hesaplar.first.id;
  }

  @override
  void dispose() {
    _notKontrol.dispose();
    super.dispose();
  }

  bool get _gelirMi => _tip == 'gelir';

  // ---------- tuş takımı ----------

  void _tusaBasildi(String tus) {
    setState(() {
      if (tus == 'sil') {
        if (_tutar.isNotEmpty) _tutar = _tutar.substring(0, _tutar.length - 1);
        return;
      }
      if (tus == ',') {
        // ikinci virgül olmasın, boşken basılırsa "0," olsun
        if (_tutar.contains(',')) return;
        _tutar = _tutar.isEmpty ? '0,' : '$_tutar,';
        return;
      }
      // virgülden sonra en fazla 2 hane
      final virgul = _tutar.indexOf(',');
      if (virgul != -1 && _tutar.length - virgul > 2) return;
      // 9 haneden uzun tutar olmasın
      if (_tutar.replaceAll(',', '').length >= 9) return;
      // baştaki sıfırı at
      if (_tutar == '0') _tutar = '';
      _tutar += tus;
    });
  }

  // ---------- seçimler ----------

  // hazır butona basınca not, kategori, kart ve tutar dolsun
  void _hazirSec(Islem eski) {
    setState(() {
      _notKontrol.text = eski.not;
      if (eski.kategoriId.isNotEmpty) _kategoriId = eski.kategoriId;
      if (eski.hesapId.isNotEmpty && depo.hesapBul(eski.hesapId) != null) {
        _hesapId = eski.hesapId;
      }
      // tutarı sadece boşsa dolduruyoruz, kullanıcı yazdıysa ellemiyoruz
      if (_tutar.isEmpty) _tutar = para(eski.tutar).replaceAll('.', '');
    });
  }

  Future<void> _kategoriSec() async {
    final secilen = await kategoriSec(context, _tip);
    if (secilen != null) setState(() => _kategoriId = secilen);
  }

  Future<void> _hesapSec() async {
    final secilen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Renkler.kagit,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _gelirMi ? 'Hangi karta geldi?' : 'Hangi karttan çıktı?',
                style: baslik(boyut: 18),
              ),
              const SizedBox(height: 8),
              for (final h in depo.hesaplar)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 10,
                    backgroundColor: Color(h.renk),
                  ),
                  title: Text(h.ad),
                  onTap: () => Navigator.pop(context, h.id),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  radius: 10,
                  backgroundColor: Renkler.cizgi,
                ),
                title: const Text('Kart yok / belirtme'),
                onTap: () => Navigator.pop(context, ''),
              ),
            ],
          ),
        ),
      ),
    );
    if (secilen != null) setState(() => _hesapId = secilen);
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _tarih,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (secilen != null) setState(() => _tarih = secilen);
  }

  void _kaydet() {
    final tutar = tutarOku(_tutar);
    if (tutar == null || tutar <= 0) {
      _uyar('Bir tutar yaz');
      return;
    }
    if (_kategoriId == null) {
      _uyar('Bir kategori seç');
      return;
    }

    depo.islemEkle(
      Islem(
        id: depo.yeniId(),
        tutar: tutar,
        tip: _tip,
        kategoriId: _kategoriId!,
        tarih: _tarih,
        not: _notKontrol.text.trim(),
        hesapId: _hesapId,
      ),
    );
    Navigator.pop(context);
  }

  void _uyar(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  String _tarihYazisi() {
    final bugun = DateTime.now();
    if (ayniGun(_tarih, bugun)) return 'Bugün';
    if (ayniGun(_tarih, bugun.subtract(const Duration(days: 1)))) return 'Dün';
    return '${_tarih.day} ${aylar[_tarih.month - 1]}';
  }

  // ---------- ekran ----------

  @override
  Widget build(BuildContext context) {
    final vurgu = _gelirMi ? Renkler.gelir : Renkler.murekkep;
    final kategori = _kategoriId == null
        ? null
        : depo.kategoriBul(_kategoriId!);
    final hesap = depo.hesapBul(_hesapId);
    final hazirlar = _gelirMi ? <Islem>[] : depo.sikKullanilanlar;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                children: [
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Renkler.gri,
                        ),
                        child: const Text(
                          'Vazgeç',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                      const Spacer(),
                      _tipButonu('Harcama', 'gider'),
                      const SizedBox(width: 6),
                      _tipButonu('Gelir', 'gelir'),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // büyük tutar
                  Center(
                    child: Text(
                      '${_tutar.isEmpty ? '0' : _tutar} ₺',
                      style: rakam(
                        boyut: 56,
                        renk: _tutar.isEmpty ? Renkler.cizgi : vurgu,
                      ).copyWith(letterSpacing: -1.5),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _tarihSec,
                      style: TextButton.styleFrom(foregroundColor: Renkler.gri),
                      child: Text(
                        '${_tarihYazisi()} · değiştir',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (hazirlar.isNotEmpty) ...[
                    const Text(
                      'Sık kullandıkların',
                      style: TextStyle(fontSize: 12, color: Renkler.gri),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final h in hazirlar)
                          _hap(
                            h.not,
                            _notKontrol.text.toLowerCase() ==
                                h.not.toLowerCase(),
                            () => _hazirSec(h),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      Expanded(
                        child: _secimKutusu(
                          _gelirMi ? 'Nereye' : 'Nereden',
                          hesap?.ad ?? 'Kart yok',
                          _hesapSec,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _secimKutusu(
                          'Kategori',
                          kategori?.ad ?? 'Seç',
                          _kategoriSec,
                          uyari: kategori == null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notKontrol,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: _gelirMi
                          ? 'Not: Babamdan'
                          : 'Not: Migros, kahve...',
                      filled: true,
                      fillColor: Renkler.kutu,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Renkler.cizgi),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Renkler.murekkep,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // tuş takımı ve kaydet butonu altta sabit
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  for (final satir in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                    [',', '0', 'sil'],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          for (final tus in satir) ...[
                            Expanded(child: _tus(tus)),
                            if (tus != satir.last) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: TextButton(
                      onPressed: _kaydet,
                      style: TextButton.styleFrom(
                        backgroundColor: vurgu,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Kaydet',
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
          ],
        ),
      ),
    );
  }

  Widget _tus(String tus) {
    return SizedBox(
      height: 52,
      child: TextButton(
        onPressed: () => _tusaBasildi(tus),
        style: TextButton.styleFrom(
          backgroundColor: tus == 'sil' ? Colors.transparent : Renkler.kutu,
          foregroundColor: Renkler.murekkep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: tus == 'sil'
            ? const Icon(
                Icons.backspace_outlined,
                size: 22,
                semanticLabel: 'Sil',
              )
            : Text(
                tus,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }

  Widget _tipButonu(String yazi, String tip) {
    final secili = _tip == tip;
    return GestureDetector(
      onTap: () => setState(() {
        _tip = tip;
        _kategoriId = null; // tip değişince kategori listesi de değişiyor
      }),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: secili
              ? (tip == 'gelir' ? Renkler.gelir : Renkler.murekkep)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: secili ? Colors.transparent : Renkler.cizgi,
          ),
        ),
        child: Text(
          yazi,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: secili ? Colors.white : Renkler.murekkep,
          ),
        ),
      ),
    );
  }

  Widget _hap(String yazi, bool secili, VoidCallback tiklaninca) {
    return GestureDetector(
      onTap: tiklaninca,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: secili ? Renkler.murekkep : Renkler.kutu,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: secili ? Renkler.murekkep : Renkler.cizgi),
        ),
        child: Text(
          yazi,
          style: TextStyle(
            fontSize: 14,
            color: secili ? Colors.white : Renkler.murekkep,
          ),
        ),
      ),
    );
  }

  Widget _secimKutusu(
    String baslik,
    String deger,
    VoidCallback tiklaninca, {
    bool uyari = false,
  }) {
    return InkWell(
      onTap: tiklaninca,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Renkler.kutu,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Renkler.cizgi),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              baslik,
              style: const TextStyle(fontSize: 11, color: Renkler.gri),
            ),
            Text(
              deger,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: uyari ? Renkler.uyari : Renkler.murekkep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
