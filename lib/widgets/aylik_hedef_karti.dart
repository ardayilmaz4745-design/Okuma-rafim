import 'package:flutter/material.dart';

class AylikHedefKarti extends StatelessWidget {
  const AylikHedefKarti({
    super.key,
    required this.okunanKitapSayisi,
    required this.hedefKitapSayisi,
    required this.hedefEtiketi,
    this.onDetayTiklandi,
  });

  final int okunanKitapSayisi;
  final int hedefKitapSayisi;
  final String hedefEtiketi;
  final VoidCallback? onDetayTiklandi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oran = hedefKitapSayisi <= 0
        ? 0.0
        : (okunanKitapSayisi / hedefKitapSayisi).clamp(0.0, 1.0);
    final yuzde = (oran * 100).round();

    return Card(
      child: InkWell(
        onTap: onDetayTiklandi,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: oran,
                      strokeWidth: 7,
                      backgroundColor: tema.colorScheme.primary.withValues(
                        alpha: 0.14,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        oran >= 1.0
                            ? tema.colorScheme.tertiary
                            : tema.colorScheme.primary,
                      ),
                    ),
                    Center(
                      child: Text(
                        '%$yuzde',
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aylık Okuma Hedefi',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$okunanKitapSayisi / $hedefKitapSayisi kitap ($hedefEtiketi)',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      oran >= 1.0
                          ? 'Harika! Bu ayki okuma hedefinizi tamamladınız.'
                          : 'Hedefinize ulaşmak için ${hedefKitapSayisi - okunanKitapSayisi} kitap kaldı.',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onDetayTiklandi != null)
                Icon(Icons.bar_chart_rounded, color: tema.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
