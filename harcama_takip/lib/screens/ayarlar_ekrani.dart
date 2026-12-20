import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';

// paylaşılan kestirmenin linki
const _kestirmeLinki =
    'https://www.icloud.com/shortcuts/f6d7d869c322455e92c6a2a9a8e2259f';

class AyarlarEkrani extends StatefulWidget {
  const AyarlarEkrani({super.key});

  @override
  State<AyarlarEkrani> createState() => _AyarlarEkraniState();
}

class _AyarlarEkraniState extends State<AyarlarEkrani> {
  late final TextEditingController _butceKutusu;

  @override
  void initState() {
    super.initState();
    // kayıtlı bütçe varsa kutuda görünsün
    _butceKutusu = TextEditingController(
      text: depo.aylikButce > 0 ? para(depo.aylikButce) : '',
    );
  }

  @override
  void dispose() {
    _butceKutusu.dispose();
    super.dispose();
  }

  void _butceyiKaydet() {
    final tutar = tutarOku(_butceKutusu.text) ?? 0;
    depo.butceKaydet(tutar);
    FocusScope.of(context).unfocus(); // klavye kapansın
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tutar > 0 ? 'Aylık bütçe kaydedildi' : 'Bütçe kaldırıldı',
        ),
      ),
    );
  }

  Future<void> _ac(Uri adres) async {
    final acildi = await launchUrl(adres, mode: LaunchMode.externalApplication);
    if (!acildi && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Açılamadı')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final kullanici = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Renkler.murekkep),
                  tooltip: 'Geri',
                ),
                Text('Ayarlar', style: baslik()),
              ],
            ),
            const SizedBox(height: 16),

            _bolumBasligi('Hesabım'),
            _kutu(
              child: Row(
                children: [
                  const Text('E-posta'),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      kullanici?.email ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Renkler.gri),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _bolumBasligi('Aylık bütçe'),
            _kutu(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _butceKutusu,
                      keyboardType: TextInputType.number,
                      style: rakam(boyut: 20),
                      decoration: const InputDecoration(
                        hintText: 'Örn. 20.000',
                        border: InputBorder.none,
                        suffixText: '₺',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _butceyiKaydet,
                    style: TextButton.styleFrom(foregroundColor: Renkler.gelir),
                    child: const Text(
                      'Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Ana sayfada bu aydan ne kadar kaldığını gösterir. Boş bırakırsan gösterilmez.',
                style: TextStyle(fontSize: 12, color: Renkler.gri),
              ),
            ),
            const SizedBox(height: 24),

            _bolumBasligi('SMS ile otomatik ekleme'),
            _kutu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Bankadan gelen harcama SMS\'lerinin kendiliğinden eklenmesi için önce rehberi aç, '
                    'sonra kestirmeyi ekle. Kestirmeye bu uygulamadaki e-posta ve şifreni yazman gerekecek.',
                    style: TextStyle(fontSize: 13, height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      // rehber.pdf, web klasöründe duruyor; uygulamanın adresine göre açılıyor
                      onPressed: () => _ac(Uri.base.resolve('rehber.pdf')),
                      style: TextButton.styleFrom(
                        backgroundColor: Renkler.murekkep,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Kurulum rehberini aç',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => _ac(Uri.parse(_kestirmeLinki)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.murekkep,
                        side: const BorderSide(color: Renkler.cizgi),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Kestirmeyi ekle',
                        style: TextStyle(fontWeight: FontWeight.w600),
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

  Widget _bolumBasligi(String yazi) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(yazi.toUpperCase(), style: etiket()),
    );
  }

  Widget _kutu({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Renkler.kutu,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Renkler.cizgi),
      ),
      child: child,
    );
  }
}
