import 'package:flutter/material.dart';
import '../models/islem.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';

// Gider ya da gelir ekleme ekranı
class IslemEkleEkrani extends StatefulWidget {
  final String baslangicTipi; // "gider" ya da "gelir"

  const IslemEkleEkrani({super.key, this.baslangicTipi = 'gider'});

  @override
  State<IslemEkleEkrani> createState() => _IslemEkleEkraniState();
}

class _IslemEkleEkraniState extends State<IslemEkleEkrani> {
  final _tutarKontrol = TextEditingController();
  final _notKontrol = TextEditingController();

  late String _tip;
  String? _kategoriId;
  DateTime _tarih = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tip = widget.baslangicTipi;
  }

  @override
  void dispose() {
    _tutarKontrol.dispose();
    _notKontrol.dispose();
    super.dispose();
  }

  bool get _gelirMi => _tip == 'gelir';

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
    final tutar = tutarOku(_tutarKontrol.text);
    if (tutar == null || tutar <= 0) {
      _uyar('Geçerli bir tutar yaz');
      return;
    }
    if (_kategoriId == null) {
      _uyar('Bir kategori seç');
      return;
    }

    depo.islemEkle(Islem(
      id: depo.yeniId(),
      tutar: tutar,
      tip: _tip,
      kategoriId: _kategoriId!,
      tarih: _tarih,
      not: _notKontrol.text.trim(),
    ));
    Navigator.pop(context);
  }

  void _uyar(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  String _tarihYazisi() {
    final bugun = DateTime.now();
    final metin = '${_tarih.day} ${aylar[_tarih.month - 1]}';
    return ayniGun(_tarih, bugun) ? 'Bugün, $metin' : metin;
  }

  @override
  Widget build(BuildContext context) {
    final kategoriler = depo.tipinKategorileri(_tip);
    final vurgu = _gelirMi ? Renkler.gelir : Renkler.murekkep;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // üst satır
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(foregroundColor: Renkler.murekkep),
                    child: const Text('Vazgeç',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: Text(
                      _gelirMi ? 'Yeni gelir' : 'Yeni harcama',
                      textAlign: TextAlign.center,
                      style: baslik(boyut: 17),
                    ),
                  ),
                  const SizedBox(width: 72),
                ],
              ),
              const SizedBox(height: 16),

              // gider / gelir seçimi
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Renkler.murekkep, width: 1.5),
                ),
                child: Row(
                  children: [
                    _tipButonu('Gider', 'gider'),
                    _tipButonu('Gelir', 'gelir'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // tutar
              Text('TUTAR', style: etiket()),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tutarKontrol,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: rakam(boyut: 48, renk: vurgu),
                      cursorColor: vurgu,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: rakam(boyut: 48, renk: Renkler.cizgi),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text('₺', style: rakam(boyut: 28, renk: vurgu)),
                  ),
                ],
              ),
              Container(height: 2, color: Renkler.murekkep),
              const SizedBox(height: 24),

              // kategoriler, ikişerli
              Text('KATEGORİ', style: etiket()),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 3.4,
                children: [
                  for (final k in kategoriler)
                    _kategoriButonu(k.id, k.ad, Color(k.renk)),
                ],
              ),
              const SizedBox(height: 24),

              // tarih
              Text('TARİH', style: etiket()),
              InkWell(
                onTap: _tarihSec,
                child: Container(
                  height: 48,
                  alignment: Alignment.centerLeft,
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFCFCFCF))),
                  ),
                  child: Text(_tarihYazisi(),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ),
              ),
              const SizedBox(height: 24),

              // not
              Text('NOT (İSTEĞE BAĞLI)', style: etiket()),
              TextField(
                controller: _notKontrol,
                cursorColor: Renkler.murekkep,
                decoration: InputDecoration(
                  hintText: _gelirMi ? 'Örn. Babamdan' : 'Örn. Migros',
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFCFCFCF)),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Renkler.murekkep),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 54,
                child: TextButton(
                  onPressed: _kaydet,
                  style: TextButton.styleFrom(
                    backgroundColor: vurgu,
                    foregroundColor: Renkler.kagit,
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: Text(
                    _gelirMi ? 'Geliri kaydet' : 'Kaydet',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tipButonu(String yazi, String tip) {
    final secili = _tip == tip;
    final renk = tip == 'gelir' ? Renkler.gelir : Renkler.murekkep;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _tip = tip;
          _kategoriId = null; // tip değişince kategori listesi de değişiyor
        }),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          color: secili ? renk : Colors.transparent,
          child: Text(
            yazi,
            style: TextStyle(
              fontSize: 14,
              fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
              color: secili ? Renkler.kagit : Renkler.murekkep,
            ),
          ),
        ),
      ),
    );
  }

  Widget _kategoriButonu(String id, String ad, Color renk) {
    final secili = _kategoriId == id;

    return InkWell(
      onTap: () => setState(() => _kategoriId = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: secili ? Renkler.murekkep : Renkler.kagit,
          border: Border.all(color: Renkler.murekkep, width: 1.5),
        ),
        child: Row(
          children: [
            Container(width: 8, height: 8, color: renk),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ad,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: secili ? FontWeight.w600 : FontWeight.w500,
                  color: secili ? Renkler.kagit : Renkler.murekkep,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
