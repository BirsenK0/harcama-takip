import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/hesap.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../widgets/kart_gorunumu.dart';
import '../yardimci.dart';

class KartEkleEkrani extends StatefulWidget {
  const KartEkleEkrani({super.key});

  @override
  State<KartEkleEkrani> createState() => _KartEkleEkraniState();
}

class _KartEkleEkraniState extends State<KartEkleEkrani> {
  final _adKutusu = TextEditingController();
  final _son4Kutusu = TextEditingController();
  final _bakiyeKutusu = TextEditingController();

  // seçilebilecek kart renkleri
  final List<int> _renkler = [
    0xFF1F5A4A, // yeşil
    0xFFE8B04A, // hardal
    0xFFC4532F, // kiremit
    0xFF1C1B19, // siyah
    0xFF2F4E7A, // lacivert
    0xFF6B4E71, // mor
  ];
  int _secilenRenk = 0xFF1F5A4A;

  @override
  void dispose() {
    _adKutusu.dispose();
    _son4Kutusu.dispose();
    _bakiyeKutusu.dispose();
    super.dispose();
  }

  void _kaydet() {
    final ad = _adKutusu.text.trim();
    if (ad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Karta bir ad ver, mesela "TEB kartım"')),
      );
      return;
    }

    // bakiye boş bırakılırsa 0 sayalım
    final bakiye = tutarOku(_bakiyeKutusu.text) ?? 0;

    depo.hesapEkle(
      Hesap(
        id: depo.yeniId(),
        ad: ad,
        renk: _secilenRenk,
        son4: _son4Kutusu.text.trim(),
        baslangicBakiye: bakiye,
        sonGuncelleme: DateTime.now(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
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
                      Text('Kart ekle', style: baslik(boyut: 18)),
                      const Spacer(),
                      const SizedBox(width: 64), // başlık ortada dursun diye
                    ],
                  ),
                  const SizedBox(height: 16),

                  // yazdıkça değişen önizleme
                  Center(
                    child: KartGorunumu(
                      ad: _adKutusu.text.trim(),
                      son4: _son4Kutusu.text.trim(),
                      bakiye: tutarOku(_bakiyeKutusu.text) ?? 0,
                      renk: _secilenRenk,
                      altYazi: 'Yeni kart',
                    ),
                  ),
                  const SizedBox(height: 28),

                  _etiket('Kartın adı'),
                  _kutu(_adKutusu, 'TEB kartım, Nakit...'),
                  const SizedBox(height: 18),

                  _etiket('Son 4 hanesi (isteğe bağlı)'),
                  _kutu(
                    _son4Kutusu,
                    '4417',
                    klavye: TextInputType.number,
                    sinir: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Yazarsan bankadan gelen SMS harcamaları bu karta düşer.',
                      style: TextStyle(fontSize: 12, color: Renkler.gri),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _etiket('Şu anki bakiyesi'),
                  _kutu(_bakiyeKutusu, '18.250', klavye: TextInputType.number),
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Bankanın uygulamasındaki bakiyeyi yaz. Sonra istediğin zaman güncelleyebilirsin.',
                      style: TextStyle(fontSize: 12, color: Renkler.gri),
                    ),
                  ),
                  const SizedBox(height: 18),

                  _etiket('Rengi'),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [for (final r in _renkler) _renkSecici(r)],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _kaydet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Renkler.murekkep,
                    foregroundColor: Renkler.kagit,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Kartı kaydet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _etiket(String yazi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        yazi,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _kutu(
    TextEditingController kontrol,
    String ipucu, {
    TextInputType klavye = TextInputType.text,
    List<TextInputFormatter>? sinir,
  }) {
    return TextField(
      controller: kontrol,
      keyboardType: klavye,
      inputFormatters: sinir,
      // her harfte önizleme yenilensin
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: ipucu,
        filled: true,
        fillColor: Renkler.kutu,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Renkler.cizgi),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Renkler.murekkep, width: 2),
        ),
      ),
    );
  }

  Widget _renkSecici(int renk) {
    final secili = renk == _secilenRenk;
    return GestureDetector(
      onTap: () => setState(() => _secilenRenk = renk),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Color(renk),
          shape: BoxShape.circle,
          // seçili rengin etrafında halka
          border: Border.all(
            color: secili ? Renkler.murekkep : Colors.transparent,
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
    );
  }
}
