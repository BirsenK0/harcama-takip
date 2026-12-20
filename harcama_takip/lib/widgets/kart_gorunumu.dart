import 'package:flutter/material.dart';

import '../yardimci.dart';

// Ana sayfadaki ve kart ekleme ekranındaki renkli kart
class KartGorunumu extends StatelessWidget {
  final String ad;
  final String son4;
  final double bakiye;
  final int renk;
  final String altYazi; // "3 gün önce güncellendi" gibi
  final VoidCallback? guncelle; // null ise "Güncelle" yazısı çıkmaz

  const KartGorunumu({
    super.key,
    required this.ad,
    required this.son4,
    required this.bakiye,
    required this.renk,
    this.altYazi = '',
    this.guncelle,
  });

  @override
  Widget build(BuildContext context) {
    final arkaPlan = Color(renk);
    // açık renkli kartta (hardal gibi) yazı koyu, koyu kartta açık olsun
    final acikMi = arkaPlan.computeLuminance() > 0.4;
    final yazi = acikMi ? const Color(0xFF1C1B19) : const Color(0xFFF3F1EC);

    return Container(
      width: 236,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: arkaPlan,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ad.isEmpty ? 'Kart adı' : ad,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: yazi,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (son4.isNotEmpty)
                Text(
                  '•••• $son4',
                  style: TextStyle(
                    color: yazi.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text('${para(bakiye)} ₺', style: rakam(boyut: 28, renk: yazi)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  altYazi,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: yazi.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ),
              if (guncelle != null)
                GestureDetector(
                  onTap: guncelle,
                  child: Text(
                    'Güncelle',
                    style: TextStyle(
                      color: yazi,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: yazi,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
