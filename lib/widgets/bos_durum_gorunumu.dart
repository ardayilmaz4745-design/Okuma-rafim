import 'package:flutter/material.dart';

class BosDurumGorunumu extends StatelessWidget {
  const BosDurumGorunumu({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.aciklama,
    this.butonMetni,
    this.onButonTiklandi,
  });

  final IconData ikon;
  final String baslik;
  final String aciklama;
  final String? butonMetni;
  final VoidCallback? onButonTiklandi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tema.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(ikon, size: 48, color: tema.colorScheme.primary),
              ),
              const SizedBox(height: 18),
              Text(
                baslik,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                aciklama,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.textTheme.bodySmall?.color,
                  height: 1.4,
                ),
              ),
              if (butonMetni != null && onButonTiklandi != null) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onButonTiklandi,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(butonMetni!),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
