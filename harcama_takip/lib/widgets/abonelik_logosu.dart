import 'package:flutter/material.dart';

import '../tema.dart';

// Abonelik adından sitenin adresini tahmin edip sitenin kendi ikonunu gösterir.
// Logo dosyası projede tutulmuyor, uygulama açıkken internetten geliyor.
// Bulunamazsa ya da internet yoksa adın baş harfi çıkar.

// ad içinde geçen kelime -> sitenin adresi
const _siteler = {
  'netflix': 'netflix.com',
  'spotify': 'spotify.com',
  'youtube': 'youtube.com',
  'disney': 'disneyplus.com',
  'prime': 'primevideo.com',
  'amazon': 'amazon.com.tr',
  'exxen': 'exxen.com',
  'blutv': 'blutv.com',
  'gain': 'gain.tv',
  'tod': 'tod.tv',
  'mubi': 'mubi.com',
  'max': 'max.com',
  'twitch': 'twitch.tv',
  'icloud': 'icloud.com',
  'apple': 'apple.com',
  'google': 'one.google.com',
  'chatgpt': 'openai.com',
  'claude': 'claude.ai',
  'duolingo': 'duolingo.com',
  'canva': 'canva.com',
  'adobe': 'adobe.com',
  'xbox': 'xbox.com',
  'playstation': 'playstation.com',
  'linkedin': 'linkedin.com',
  'turkcell': 'turkcell.com.tr',
  'vodafone': 'vodafone.com.tr',
  'türk telekom': 'turktelekom.com.tr',
};

String? _siteBul(String ad) {
  final kucuk = ad.toLowerCase();
  for (final anahtar in _siteler.keys) {
    if (kucuk.contains(anahtar)) return _siteler[anahtar];
  }
  return null;
}

class AbonelikLogosu extends StatelessWidget {
  final String ad;
  final double boyut;

  const AbonelikLogosu({super.key, required this.ad, this.boyut = 40});

  @override
  Widget build(BuildContext context) {
    final site = _siteBul(ad);
    final yedek = _basHarf();
    if (site == null) return yedek;

    return ClipRRect(
      borderRadius: BorderRadius.circular(boyut / 4),
      child: Container(
        width: boyut,
        height: boyut,
        color: Renkler.kutu,
        child: Image.network(
          'https://www.google.com/s2/favicons?domain=$site&sz=128',
          width: boyut,
          height: boyut,
          fit: BoxFit.cover,
          // web'de resmi <img> olarak göstersin, yoksa tarayıcı izin vermeyebiliyor
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (context, hata, iz) => yedek,
        ),
      ),
    );
  }

  // logo yoksa koyu kutuda adın ilk harfi
  Widget _basHarf() {
    final harf = ad.isEmpty ? '?' : ad.characters.first.toUpperCase();
    return Container(
      width: boyut,
      height: boyut,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Renkler.murekkep,
        borderRadius: BorderRadius.circular(boyut / 4),
      ),
      child: Text(
        harf,
        style: TextStyle(
          color: Renkler.kagit,
          fontSize: boyut * 0.45,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
