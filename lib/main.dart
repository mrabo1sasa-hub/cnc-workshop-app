import 'package:flutter/material.dart';
import 'data/workshop_repository.dart';
import 'screens/inventory_screen.dart';
import 'screens/machines_cutting_screen.dart';
import 'screens/reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WorkshopRepository.instance.init();
  runApp(const CncWorkshopApp());
}

class CncWorkshopApp extends StatelessWidget {
  const CncWorkshopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ورشة القص والليزر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const WorkshopShell(),
    );
  }
}

class WorkshopShell extends StatefulWidget {
  const WorkshopShell({super.key});

  @override
  State<WorkshopShell> createState() => _WorkshopShellState();
}

class _WorkshopShellState extends State<WorkshopShell> {
  int _index = 0;
  int _refreshToken = 0;

  void _refresh() {
    setState(() {
      _refreshToken++;
    });
  }

  static const _titles = [
    'الماكينات وحساب القص',
    'مخزون الخامات والموردين',
    'السجل والتقارير المالية',
  ];

  @override
  Widget build(BuildContext context) {
    final lowCount = WorkshopRepository.instance.lowOrOutOfStockMaterials.length;

    final pages = [
      MachinesCuttingScreen(
        key: ValueKey('machines_$_refreshToken'),
        onDataChanged: _refresh,
        onGoToInventory: () => setState(() => _index = 1),
      ),
      InventoryScreen(
        key: ValueKey('inv_$_refreshToken'),
        onDataChanged: _refresh,
      ),
      ReportsScreen(
        key: ValueKey('rep_$_refreshToken'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_index],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.precision_manufacturing_outlined),
            selectedIcon: Icon(Icons.precision_manufacturing),
            label: 'الماكينات والقص',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: lowCount > 0,
              label: Text('$lowCount'),
              child: const Icon(Icons.inventory_2_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: lowCount > 0,
              label: Text('$lowCount'),
              child: const Icon(Icons.inventory_2),
            ),
            label: 'المخزون',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'السجل والتقارير',
          ),
        ],
      ),
    );
  }
}
