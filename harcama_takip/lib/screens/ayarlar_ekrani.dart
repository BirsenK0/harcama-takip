import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';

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

  Future<void> _koduKopyala(String kod) async {
    await Clipboard.setData(ClipboardData(text: kod));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kod kopyalandı. Kestirme kurulurken yapıştır.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kullanici = FirebaseAuth.instance.currentUser;
    // kestirme SMS'leri bu koda göre doğru kişiye yazıyor
    final kod = kullanici?.uid ?? '';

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kullanıcı kodun',
                    style: TextStyle(fontSize: 12, color: Renkler.gri),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(kod, style: rakam(boyut: 13)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => _koduKopyala(kod),
                      style: TextButton.styleFrom(
                        backgroundColor: Renkler.murekkep,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Kodu kopyala',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Bu kod, bankadan gelen SMS\'lerin senin hesabına düşmesini sağlıyor. Kimseyle paylaşma.',
                style: TextStyle(fontSize: 12, height: 1.4, color: Renkler.gri),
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
