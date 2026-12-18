import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../widgets/kitap_kapak.dart';

class KitapDetayEkrani extends StatefulWidget {
  const KitapDetayEkrani({
    super.key,
    required this.kitap,
    required this.baslangictaRaftaMi,
    required this.onRafDurumuDegistir,
  });

  final Kitap kitap;
  final bool baslangictaRaftaMi;
  final VoidCallback onRafDurumuDegistir;

  @override
  State<KitapDetayEkrani> createState() => _KitapDetayEkraniState();
}

class _KitapDetayEkraniState extends State<KitapDetayEkrani> {
  late bool _raftaMi;

  @override
  void initState() {
    super.initState();
    _raftaMi = widget.baslangictaRaftaMi;
  }

  void _rafDurumunuDegistir() {
    widget.onRafDurumuDegistir();
    setState(() {
      _raftaMi = !_raftaMi;
    });

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _raftaMi
              ? '"${widget.kitap.baslik}" rafınıza eklendi.'
              : '"${widget.kitap.baslik}" rafınızdan çıkarıldı.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kitap = widget.kitap;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitap Detayı'),
        leading: IconButton(
          tooltip: 'Geri dön',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: _raftaMi ? 'Rafımdan Çıkar' : 'Rafıma Ekle',
            onPressed: _rafDurumunuDegistir,
            icon: Icon(
              _raftaMi ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _raftaMi ? tema.colorScheme.primary : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: LayoutBuilder(
                        builder: (context, kisitlar) {
                          final darEkran = kisitlar.maxWidth < 360;
                          if (darEkran) {
                            return Column(
                              children: [
                                KitapKapak(
                                  baslik: kitap.baslik,
                                  kapakUrl: kitap.kapakUrl,
                                  genislik: 120,
                                  yukseklik: 176,
                                  koseYaricapi: 14,
                                ),
                                const SizedBox(height: 16),
                                _KitapUstBilgi(kitap: kitap, ortali: true),
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              KitapKapak(
                                baslik: kitap.baslik,
                                kapakUrl: kitap.kapakUrl,
                                genislik: 112,
                                yukseklik: 164,
                                koseYaricapi: 14,
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: _KitapUstBilgi(
                                  kitap: kitap,
                                  ortali: false,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kitap Hakkında',
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            kitap.aciklama,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: _rafDurumunuDegistir,
                    icon: Icon(
                      _raftaMi
                          ? Icons.bookmark_remove_rounded
                          : Icons.bookmark_add_rounded,
                    ),
                    label: Text(_raftaMi ? 'Rafımdan Çıkar' : 'Rafıma Ekle'),
                    style: _raftaMi
                        ? ElevatedButton.styleFrom(
                            backgroundColor: tema.colorScheme.tertiary,
                            foregroundColor: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KitapUstBilgi extends StatelessWidget {
  const _KitapUstBilgi({required this.kitap, required this.ortali});

  final Kitap kitap;
  final bool ortali;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hizalama = ortali
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final metinHizasi = ortali ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: hizalama,
      children: [
        Text(
          kitap.baslik,
          textAlign: metinHizasi,
          style: tema.textTheme.titleLarge?.copyWith(height: 1.25),
        ),
        const SizedBox(height: 6),
        Text(
          kitap.yazar,
          textAlign: metinHizasi,
          style: tema.textTheme.titleSmall?.copyWith(
            color: tema.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: ortali ? WrapAlignment.center : WrapAlignment.start,
          spacing: 8,
          runSpacing: 8,
          children: [
            _BilgiRozeti(ikon: Icons.category_outlined, etiket: kitap.tur),
            _BilgiRozeti(
              ikon: Icons.menu_book_outlined,
              etiket: '${kitap.sayfaSayisi} sayfa',
            ),
            if (kitap.yayinYili != null)
              _BilgiRozeti(
                ikon: Icons.calendar_today_outlined,
                etiket: '${kitap.yayinYili}',
              ),
          ],
        ),
      ],
    );
  }
}

class _BilgiRozeti extends StatelessWidget {
  const _BilgiRozeti({required this.ikon, required this.etiket});

  final IconData ikon;
  final String etiket;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tema.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 15, color: tema.colorScheme.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              etiket,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.labelMedium?.copyWith(
                color: tema.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
