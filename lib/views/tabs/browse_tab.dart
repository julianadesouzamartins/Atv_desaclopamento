
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/neo_viewmodel.dart';
import '../../models/neo_item.dart';
import '../details/details_screen.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({super.key});

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NeoViewModel>(context, listen: false).browseAsteroids(goTo: 0);
    });
  }

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Consumer<NeoViewModel>(
      builder: (context, viewModel, child) {
        return Column(
          children: [
            if (viewModel.loading) const LinearProgressIndicator(),
            if (viewModel.error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Erro: ${viewModel.error}',
                    style: const TextStyle(color: Colors.red)),
              ),
            Expanded(
              child: ListView.separated(
                itemCount: viewModel.browseItems.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final it = viewModel.browseItems[i];
                  final dateStr = it.closeApproachDate != null
                      ? _fmtDate(it.closeApproachDate!)
                      : '—';
                  return ListTile(
                    title: Text('${it.name} (${it.id})'),
                    subtitle: Text(
                      'Aprox.: $dateStr • Perigoso? ${it.hazardous ? 'Sim' : 'Não'}',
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
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: viewModel.browsePage > 0 && !viewModel.loading
                        ? () => viewModel.browseAsteroids(goTo: viewModel.browsePage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Anterior'),
                  ),
                  Text(
                      'Página ${viewModel.browsePage + 1}${viewModel.browseTotalPages != null ? ' / ${viewModel.browseTotalPages}' : ''}'),
                  OutlinedButton.icon(
                    onPressed: (viewModel.browseTotalPages == null ||
                                viewModel.browsePage + 1 < viewModel.browseTotalPages!) &&
                            !viewModel.loading
                        ? () => viewModel.browseAsteroids(goTo: viewModel.browsePage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Próxima'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
