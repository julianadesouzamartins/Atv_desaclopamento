
import 'package:flutter/material.dart';
import 'tabs/browse_tab.dart';
import 'tabs/feed_tab.dart';
import 'tabs/lookup_tab.dart';

enum TabKind { feed, lookup, browse }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TabKind _current = TabKind.feed;

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_current) {
      case TabKind.feed:
        body = const FeedTab();
        break;
      case TabKind.lookup:
        body = const LookupTab();
        break;
      case TabKind.browse:
        body = const BrowseTab();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asteroides Próximos da Terra — NASA NeoWs'),
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: TabKind.values.indexOf(_current),
        onDestinationSelected: (i) =>
            setState(() => _current = TabKind.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Pesquisa'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Navegar'),
        ],
      ),
    );
  }
}
