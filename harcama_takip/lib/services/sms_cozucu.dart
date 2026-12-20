// Banka SMS'lerinden tutar, tarih ve işlem türünü çıkarır.
// Yeni bir bankanın formatı eklenecekse buraya bir kalıp eklemek yeterli.

class SmsSonucu {
  final double tutar;
  final DateTime tarih;
  final String kaynak; // "kart" ya da "transfer"
  final String not;
  final String son4; // kartın son 4 hanesi, bulunamazsa boş
  SmsSonucu({
    required this.tutar,
    required this.tarih,
    required this.kaynak,
    this.not = '',
    this.son4 = '',
  });
}

// TEB kart harcaması örneği:
// "son 4 rakami 1998 olan kartinizla 07/12/2026 tarihinde 279,99 TL tutarinda islem gerceklestirildi"
final _tebKart = RegExp(
  r'son 4 rakami (\d{4}) olan kartinizla (\d{2})/(\d{2})/(\d{4}) tarihinde ([\d.]+,\d{2}) TL',
  caseSensitive: false,
);

// herhangi bir SMS'teki "1.250,50 TL" gibi tutar
final _genelTutar = RegExp(r'([\d.]+,\d{2})\s*TL', caseSensitive: false);
// hangi banka olursa olsun kartın son 4 hanesini bulmaya çalışır:
// "1234 ile biten", "****1234", "son 4 hanesi 1234", "son 4 rakami 1234"
final _genelSon4 = RegExp(
  r'(\d{4})\s*ile biten|\*{2,}\s?(\d{4})|son 4 (?:hanesi|rakami|rakamı)\s*(\d{4})',
  caseSensitive: false,
);

// eşleşen kısımdan 4 haneyi alır, bulamazsa boş döner
String _son4Bul(String metin) {
  final eslesme = _genelSon4.firstMatch(metin);
  if (eslesme == null) return '';
  // kalıbın üç parçasından hangisi tuttuysa onu al
  return eslesme.group(1) ?? eslesme.group(2) ?? eslesme.group(3) ?? '';
}

// para gönderimi olduğunu gösteren kelimeler
final _transferKelimeleri = RegExp(
  r'\b(EFT|HAVALE|FAST|GONDERILDI|GÖNDERİLDİ)\b',
  caseSensitive: false,
);

double _tutarCevir(String metin) {
  // "1.250,50" -> 1250.50
  return double.parse(metin.replaceAll('.', '').replaceAll(',', '.'));
}

// Çözemezse null döner
SmsSonucu? smsCoz(String metin, DateTime gelisZamani) {
  // önce bildiğimiz TEB kalıbı
  final teb = _tebKart.firstMatch(metin);
  if (teb != null) {
    final gun = int.parse(teb.group(2)!);
    final ay = int.parse(teb.group(3)!);
    final yil = int.parse(teb.group(4)!);
    // SMS'te saat yok, saati SMS'in geldiği andan alıyoruz
    return SmsSonucu(
      tutar: _tutarCevir(teb.group(5)!),
      tarih: DateTime(yil, ay, gun, gelisZamani.hour, gelisZamani.minute),
      kaynak: 'kart',
    );
  }

  // bilinmeyen format: en azından tutarı bulmaya çalış
  final tutar = _genelTutar.firstMatch(metin);
  if (tutar == null) return null;

  final transferMi = _transferKelimeleri.hasMatch(metin);
  return SmsSonucu(
    tutar: _tutarCevir(tutar.group(1)!),
    tarih: gelisZamani,
    kaynak: transferMi ? 'transfer' : 'kart',
    not: transferMi ? 'Para gönderimi' : '',
    son4: _son4Bul(metin),
  );
}
