import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/ana_ekran.dart';
import 'screens/giris_ekrani.dart';
import 'services/depo.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // giriş yapılınca o kişinin verilerini yükle, çıkınca temizle
  FirebaseAuth.instance.authStateChanges().listen((kullanici) {
    if (kullanici != null) {
      depo.baslat(kullanici.uid);
    } else {
      depo.durdur();
    }
  });

  runApp(const HarcamaUygulamasi());
}

class HarcamaUygulamasi extends StatelessWidget {
  const HarcamaUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harcama Takip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Renkler.kagit,
        colorScheme: ColorScheme.fromSeed(seedColor: Renkler.murekkep),
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
      // giriş yapılmışsa ana ekran, yapılmamışsa giriş ekranı
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: Renkler.murekkep)),
            );
          }
          if (snapshot.data == null) return const GirisEkrani();
          return const AnaEkran();
        },
      ),
    );
  }
}
