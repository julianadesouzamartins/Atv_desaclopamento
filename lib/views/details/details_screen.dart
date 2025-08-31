
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/neo_viewmodel.dart';
import '../../models/neo_item.dart';

class LookupDetailsPage extends StatefulWidget {
  final String asteroidId;
  const LookupDetailsPage({super.key, required this.asteroidId});

  @override
  State<LookupDetailsPage> createState() => _LookupDetailsPageState();
}

class _LookupDetailsPageState extends State<LookupDetailsPage> {
  @override
  void initState() {
    super.initState();
    // Usando addPostFrameCallback para garantir que o context está disponível
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NeoViewModel>(context, listen: false).lookupAsteroid(widget.asteroidId);
    });
  }

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Detalhes ${widget.asteroidId}')),
      body: Consumer<NeoViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.loading) {
            return const LinearProgressIndicator();
          } else if (viewModel.error != null) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Erro: ${viewModel.error}',
                  style: const TextStyle(color: Colors.red)),
            );
          } else if (viewModel.lookupResult == null) {
            return const Center(child: Text('Sem dados.'));
          }

          final item = viewModel.lookupResult!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.name} (${item.id})', style: t.titleLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _chip('Perigoso', item.hazardous ? 'Sim' : 'Não'),
                    _chip(
                      'Aproximação',
                      item.closeApproachDate != null
                          ? _fmtDate(item.closeApproachDate!)
                          : '—',
                    ),
                    _chip(
                      'Vel. (km/s)',
                      item.velocityKmS?.toStringAsFixed(2) ?? '—',
                    ),
                    _chip(
                      'Distância (km)',
                      item.missDistanceKm?.toStringAsFixed(0) ?? '—',
                    ),
                    _chip(
                      'Mag. Abs (H)',
                      item.absMagnitudeH?.toStringAsFixed(2) ?? '—',
                    ),
                    _chip(
                      'Diâm. min (m)',
                      item.estDiameterMinM?.toStringAsFixed(1) ?? '—',
                    ),
                    _chip(
                      'Diâm. máx. (m)',
                      item.estDiameterMaxM?.toStringAsFixed(1) ?? '—',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Observação: valores aproximados; consulte a documentação da NASA para detalhes.',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Chip(
      label: Text('$label: $value'),
    );
  }
}
