import 'package:flutter/material.dart';

import '../services/depo.dart';
import '../tema.dart';
import '../yardimci.dart';

// Alttan açılan panelden kategori seçtirir, seçilen kategorinin id'sini döner.
// Vazgeçilirse null döner.
Future<String?> kategoriSec(BuildContext context, String tip, {String? soru}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Renkler.kagit,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) {
      final liste = depo.tipinKategorileri(tip);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(soru ?? 'Hangi kategori?', style: baslik(boyut: 18)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in liste)
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context, k.id),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Renkler.murekkep,
                        backgroundColor: Renkler.kutu,
                        side: const BorderSide(color: Renkler.cizgi),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        minimumSize: const Size(0, 44),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(k.renk),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(k.ad),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
