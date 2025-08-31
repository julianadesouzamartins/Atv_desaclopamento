
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/neo_viewmodel.dart';
import '../../models/neo_item.dart';
import '../details/details_screen.dart';

class FeedTab extends StatelessWidget {
  const FeedTab({super.key});

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate(BuildContext context, NeoViewModel viewModel) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedFeedDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2025, 12, 31),
      helpText: 'Selecione uma data (2024 ou 2025)',
    );
    if (picked != null) {
      viewModel.setSelectedFeedDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NeoViewModel>(
      builder: (context, viewModel, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Data inicial: ${_fmtDate(viewModel.selectedFeedDate)} (busca 7 dias)',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickDate(context, viewModel),
                    icon: const Icon(Icons.date_range),
                    label: const Text('Escolher Data'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: viewModel.fetchFeed,
                    icon: const Icon(Icons.download),
                    label: const Text('Buscar'),
                  ),
                ],
              ),
            ),
            if (viewModel.loading) const LinearProgressIndicator(),
            if (viewModel.error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Erro: ${viewModel.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Expanded(
              child: viewModel.feedItems.isEmpty && !viewModel.loading && viewModel.error == null
                  ? const Center(
                      child: Text('Nenhum resultado. Escolha uma data e busque.'),
                    )
                  : ListView.separated(
                      itemCount: viewModel.feedItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final it = viewModel.feedItems[i];
                        final dateStr = it.closeApproachDate != null
                            ? _fmtDate(it.closeApproachDate!)
                            : '—';
                        return ListTile(
                          title: Text('${it.name} (${it.id})'),
                          subtitle: Text(
                            'Aproximação: $dateStr\n'
                            'Perigoso? ${it.hazardous ? 'Sim' : 'Não'} • '
                            'Vel.: ${it.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s • '
                            'Distância: ${it.missDistanceKm?.toStringAsFixed(0) ?? '—'} km',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LookupDetailsPage(asteroidId: it.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
