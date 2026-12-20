import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../tema.dart';
import '../yardimci.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _epostaKontrol = TextEditingController();
  final _sifreKontrol = TextEditingController();
  bool _bekliyor = false;
  String? _hata;

  @override
  void dispose() {
    _epostaKontrol.dispose();
    _sifreKontrol.dispose();
    super.dispose();
  }

  Future<void> _devam({required bool yeniHesap}) async {
    final eposta = _epostaKontrol.text.trim();
    final sifre = _sifreKontrol.text;
    if (eposta.isEmpty || sifre.isEmpty) {
      setState(() => _hata = 'E-posta ve şifre boş olamaz');
      return;
    }

    setState(() {
      _bekliyor = true;
      _hata = null;
    });

    try {
      if (yeniHesap) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: eposta,
          password: sifre,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: eposta,
          password: sifre,
        );
      }
      // başarılıysa main.dart ana ekrana kendisi geçiyor
    } on FirebaseAuthException catch (e) {
      setState(() => _hata = _hataMesaji(e.code));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  // Firebase'in İngilizce hata kodlarını Türkçeye çeviriyoruz
  String _hataMesaji(String kod) {
    switch (kod) {
      case 'invalid-email':
        return 'E-posta adresi geçersiz';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'E-posta ya da şifre yanlış';
      case 'email-already-in-use':
        return 'Bu e-postayla zaten bir hesap var, giriş yap';
      case 'weak-password':
        return 'Şifre en az 6 karakter olmalı';
      case 'too-many-requests':
        return 'Çok fazla deneme oldu, biraz sonra tekrar dene';
      default:
        return 'Bir şeyler ters gitti ($kod)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Harcama Takip', style: baslik(boyut: 28)),
                  const SizedBox(height: 6),
                  const Text(
                    'Harcamalarını görmek için giriş yap.',
                    style: TextStyle(color: Renkler.gri),
                  ),
                  const SizedBox(height: 32),
                  Text('E-POSTA', style: etiket()),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _epostaKontrol,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    cursorColor: Renkler.murekkep,
                    decoration: _alanStili(),
                  ),
                  const SizedBox(height: 20),
                  Text('ŞİFRE', style: etiket()),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _sifreKontrol,
                    obscureText: true,
                    cursorColor: Renkler.murekkep,
                    decoration: _alanStili(),
                    onSubmitted: (_) => _devam(yeniHesap: false),
                  ),
                  if (_hata != null) ...[
                    const SizedBox(height: 16),
                    Text(_hata!, style: const TextStyle(color: Renkler.uyari)),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 54,
                    child: TextButton(
                      onPressed: _bekliyor
                          ? null
                          : () => _devam(yeniHesap: false),
                      style: TextButton.styleFrom(
                        backgroundColor: Renkler.murekkep,
                        foregroundColor: Renkler.kagit,
                        disabledBackgroundColor: Renkler.gri,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                      child: Text(
                        _bekliyor ? 'Bekle...' : 'Giriş yap',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: _bekliyor
                          ? null
                          : () => _devam(yeniHesap: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.murekkep,
                        backgroundColor: Renkler.kutu,
                        side: const BorderSide(color: Renkler.cizgi),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                      child: const Text(
                        'Hesap oluştur',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _alanStili() {
    return const InputDecoration(
      filled: true,
      fillColor: Renkler.kutu,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Renkler.cizgi),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Renkler.murekkep, width: 2),
      ),
    );
  }
}
