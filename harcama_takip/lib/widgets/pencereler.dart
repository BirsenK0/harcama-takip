import 'package:flutter/material.dart';

import '../models/hesap.dart';
import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';
import 'kategori_secici.dart';

// Ana sayfadan alttan açılan pencereler: bakiye güncelle, virman, kart seç

Future<T?> _pencere<T>(BuildContext context, Widget icerik) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true, // klavye açılınca pencere yukarı kaysın
    backgroundColor: Renkler.kagit,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(child: icerik),
    ),
  );
}

void bakiyeGuncelleAc(BuildContext context, Hesap hesap) {
  _pencere(context, _BakiyeGuncelle(hesap: hesap));
}

void virmanAc(BuildContext context) {
  _pencere(context, const _Virman());
}

// SMS'ten gelen gönderim kendi hangi kartına gitti?
// kartın id'sini döner, listede olmayan bir hesapsa '' döner, vazgeçilirse null
Future<String?> hedefKartSec(BuildContext context) {
  return _pencere<String>(context, const _KartListesi());
}

// ---------- ortak parçalar ----------

Widget _ustCubuk() {
  return Center(
    child: Container(
      width: 40,
      height: 5,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Renkler.cizgi,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

InputDecoration _kutuGorunumu(String ipucu) {
  return InputDecoration(
    hintText: ipucu,
    filled: true,
    fillColor: Renkler.kutu,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Renkler.cizgi),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Renkler.murekkep, width: 2),
    ),
  );
}

Widget _anaButon(
  String yazi,
  VoidCallback tiklaninca, {
  Color renk = Renkler.murekkep,
}) {
  return SizedBox(
    width: double.infinity,
    height: 56,
    child: ElevatedButton(
      onPressed: tiklaninca,
      style: ElevatedButton.styleFrom(
        backgroundColor: renk,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        yazi,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

// ---------- bakiyeyi güncelle ----------

class _BakiyeGuncelle extends StatefulWidget {
  final Hesap hesap;
  const _BakiyeGuncelle({required this.hesap});

  @override
  State<_BakiyeGuncelle> createState() => _BakiyeGuncelleState();
}

class _BakiyeGuncelleState extends State<_BakiyeGuncelle> {
  final _kutu = TextEditingController();
  String _kategoriId = 'kayit_disi';

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  Future<void> _kartiSil() async {
    final sil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kart silinsin mi?'),
        content: const Text(
          'Bu karttaki işlemler silinmez, kartsız olarak kalır.',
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
    if (sil == true && mounted) {
      depo.hesapSil(widget.hesap.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hesap = widget.hesap;
    final uygulamada = depo.bakiye(hesap);
    final gercek = tutarOku(_kutu.text);
    final fark = gercek == null ? 0.0 : gercek - uygulamada;
    final kategori = depo.kategoriBul(_kategoriId);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ustCubuk(),
          Text('Bakiyeyi güncelle', style: baslik(boyut: 22)),
          const SizedBox(height: 16),

          // hangi kart, uygulamada ne kadar görünüyor
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Color(hesap.renk),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hesap.ad,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Uygulamada',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      '${para(uygulamada)} ₺',
                      style: rakam(boyut: 22, renk: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Bankadaki gerçek bakiye',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _kutu,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: rakam(boyut: 26),
            onChanged: (_) => setState(() {}),
            decoration: _kutuGorunumu(para(uygulamada)),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bankanın uygulamasına bak, oradaki bakiyeyi yaz.',
            style: TextStyle(fontSize: 12, color: Renkler.gri),
          ),

          // fark varsa nasıl kaydedileceğini sor
          if (fark.abs() >= 0.01) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Renkler.kutu,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Renkler.cizgi),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Aradaki fark')),
                      Text(
                        '${fark < 0 ? '−' : '+'}${para(fark.abs())} ₺',
                        style: rakam(
                          boyut: 22,
                          renk: fark < 0 ? Renkler.uyari : Renkler.gelir,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fark < 0
                        ? 'Bu tutar kayda geçmemiş. Mesela bir EFT ücreti ya da girmeyi unuttuğun bir harcama olabilir.'
                        : 'Bankada uygulamadakinden fazla para var. Fark gelir olarak eklenecek.',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Renkler.gri,
                    ),
                  ),
                  // sadece eksikse kategori soruyoruz
                  if (fark < 0) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _secenek(
                          'Kayıt dışı',
                          _kategoriId == 'kayit_disi',
                          () => setState(() => _kategoriId = 'kayit_disi'),
                        ),
                        _secenek(
                          'Banka ücreti',
                          _kategoriId == 'banka_ucreti',
                          () => setState(() => _kategoriId = 'banka_ucreti'),
                        ),
                        _secenek(
                          _kategoriId != 'kayit_disi' &&
                                  _kategoriId != 'banka_ucreti'
                              ? (kategori?.ad ?? 'Kategori seç')
                              : 'Kategori seç',
                          _kategoriId != 'kayit_disi' &&
                              _kategoriId != 'banka_ucreti',
                          () async {
                            final secilen = await kategoriSec(context, 'gider');
                            if (secilen != null)
                              setState(() => _kategoriId = secilen);
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          _anaButon(
            gercek == null
                ? 'Bakiye aynı, sadece tarihi güncelle'
                : 'Bakiyeyi ${para(gercek)} ₺ yap',
            () {
              depo.bakiyeGuncelle(hesap, gercek ?? uygulamada, _kategoriId);
              Navigator.pop(context);
            },
            renk: Renkler.gelir,
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: _kartiSil,
              style: TextButton.styleFrom(foregroundColor: Renkler.uyari),
              child: const Text('Bu kartı sil'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _secenek(String yazi, bool secili, VoidCallback tiklaninca) {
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
            fontSize: 13,
            fontWeight: secili ? FontWeight.w600 : FontWeight.w400,
            color: secili ? Colors.white : Renkler.murekkep,
          ),
        ),
      ),
    );
  }
}

// ---------- virman ----------

class _Virman extends StatefulWidget {
  const _Virman();

  @override
  State<_Virman> createState() => _VirmanState();
}

class _VirmanState extends State<_Virman> {
  final _kutu = TextEditingController();
  String? _nereden;
  String? _nereye;

  @override
  void dispose() {
    _kutu.dispose();
    super.dispose();
  }

  void _kaydet() {
    final tutar = tutarOku(_kutu.text);
    String? hata;
    if (_nereden == null || _nereye == null) hata = 'İki kartı da seç';
    if (_nereden != null && _nereden == _nereye)
      hata = 'Aynı karta aktarılamaz';
    if (tutar == null || tutar <= 0) hata ??= 'Geçerli bir tutar yaz';

    if (hata != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hata)));
      return;
    }
    depo.virmanEkle(_nereden!, _nereye!, tutar!);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final kartlar = depo.hesaplar;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ustCubuk(),
          Text('Virman', style: baslik(boyut: 22)),
          const SizedBox(height: 4),
          const Text(
            'Kendi kartların arasında para aktarma. Harcama sayılmaz.',
            style: TextStyle(fontSize: 13, color: Renkler.gri),
          ),
          const SizedBox(height: 18),
          if (kartlar.length < 2)
            const Padding(
              padding: EdgeInsets.only(bottom: 18),
              child: Text(
                'Virman için en az iki kart eklemen lazım.',
                style: TextStyle(color: Renkler.uyari),
              ),
            )
          else ...[
            _kartSecici(
              'Nereden',
              _nereden,
              (id) => setState(() => _nereden = id),
            ),
            const SizedBox(height: 12),
            _kartSecici(
              'Nereye',
              _nereye,
              (id) => setState(() => _nereye = id),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _kutu,
              keyboardType: TextInputType.number,
              style: rakam(boyut: 22),
              decoration: _kutuGorunumu('Tutar'),
            ),
            const SizedBox(height: 20),
            _anaButon('Aktar', _kaydet),
          ],
        ],
      ),
    );
  }

  Widget _kartSecici(
    String yazi,
    String? secili,
    ValueChanged<String?> degisince,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: secili,
      decoration: _kutuGorunumu(yazi).copyWith(labelText: yazi),
      items: [
        for (final h in depo.hesaplar)
          DropdownMenuItem(value: h.id, child: Text(h.ad)),
      ],
      onChanged: degisince,
    );
  }
}

// ---------- gönderimin hedef kartı ----------

class _KartListesi extends StatelessWidget {
  const _KartListesi();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ustCubuk(),
          Text('Hangi hesabına gönderdin?', style: baslik(boyut: 20)),
          const SizedBox(height: 14),
          for (final h in depo.hesaplar)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 10, backgroundColor: Color(h.renk)),
              title: Text(h.ad),
              onTap: () => Navigator.pop(context, h.id),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              radius: 10,
              backgroundColor: Renkler.cizgi,
            ),
            title: const Text('Burada olmayan başka bir hesabıma'),
            onTap: () => Navigator.pop(context, ''),
          ),
        ],
      ),
    );
  }
}
