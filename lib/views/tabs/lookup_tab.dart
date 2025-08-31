
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/neo_viewmodel.dart';

class LookupTab extends StatefulWidget {
  const LookupTab({super.key});

  @override
  State<LookupTab> createState() => _LookupTabState();
}

class _LookupTabState extends State<LookupTab> {
  final idCtrl = TextEditingController(text: '3542519'); //example ID

  @override
  void dispose() {
    idCtrl.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Consumer<NeoViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: idCtrl,
                      decoration: const InputDecoration(
                        labelText: 'ID do asteroide (JPL Small-Body ID)',
                        hintText: 'ex.: 3542519',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => viewModel.lookupAsteroid(idCtrl.text.trim()),
                    icon: const Icon(Icons.search),
                    label: const Text('Consultar'),
                  ),
                ],
              ),
              if (viewModel.loading) const LinearProgressIndicator(),
              if (viewModel.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('Erro: ${viewModel.error}',
                      style: const TextStyle(color: Colors.red)),
                ),
              const SizedBox(height: 12),
              if (viewModel.lookupResult != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${viewModel.lookupResult!.name} (${viewModel.lookupResult!.id})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aproximação mais relevante: '
                          '${viewModel.lookupResult!.closeApproachDate != null ? _fmtDate(viewModel.lookupResult!.closeApproachDate!) : '—'}',
                        ),
                        Text('Perigoso? ${viewModel.lookupResult!.hazardous ? 'Sim' : 'Não'}'),
                        Text(
                            'Velocidade: ${viewModel.lookupResult!.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s'),
                        Text(
                            'Distância mínima: ${viewModel.lookupResult!.missDistanceKm?.toStringAsFixed(0) ?? '—'} km'),
                        Text(
                            'Magnitude Absoluta (H): ${viewModel.lookupResult!.absMagnitudeH?.toStringAsFixed(2) ?? '—'}'),
                        Text(
                            'Diâmetro estimado: '
                            '${viewModel.lookupResult!.estDiameterMinM?.toStringAsFixed(1) ?? '—'}m'
                            ' ~ '
                            '${viewModel.lookupResult!.estDiameterMaxM?.toStringAsFixed(1) ?? '—'}m'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
