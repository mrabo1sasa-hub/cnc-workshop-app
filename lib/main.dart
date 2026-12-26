import 'package:flutter/material.dart';
import 'data/workshop_repository.dart';
import 'l10n/app_strings.dart';
import 'screens/inventory_screen.dart';
import 'screens/machines_cutting_screen.dart';
import 'screens/reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WorkshopRepository.instance.init();
  runApp(const MrMoustafaApp());
}

class MrMoustafaApp extends StatefulWidget {
  const MrMoustafaApp({super.key});

  @override
  State<MrMoustafaApp> createState() => _MrMoustafaAppState();
}

class _MrMoustafaAppState extends State<MrMoustafaApp> {
  final _repo = WorkshopRepository.instance;

  Future<void> _toggleLanguage() async {
    await _repo.toggleLanguage();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _repo.isArabic;

    return MaterialApp(
      title: 'MrMoustafa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F766E),
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: WorkshopShell(onToggleLanguage: _toggleLanguage),
    );
  }
}

class WorkshopShell extends StatefulWidget {
  final VoidCallback onToggleLanguage;
  const WorkshopShell({super.key, required this.onToggleLanguage});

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

  @override
  Widget build(BuildContext context) {
    final repo = WorkshopRepository.instance;
    final isAr = repo.isArabic;
    final s = AppStrings(isAr);
    final lowCount = repo.lowOrOutOfStockMaterials.length;

    final pages = [
      MachinesCuttingScreen(
        key: ValueKey('machines_${_refreshToken}_$isAr'),
        onDataChanged: _refresh,
        onGoToInventory: () => setState(() => _index = 1),
      ),
      InventoryScreen(
        key: ValueKey('inv_${_refreshToken}_$isAr'),
        onDataChanged: _refresh,
      ),
      ReportsScreen(
        key: ValueKey('rep_${_refreshToken}_$isAr'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.precision_manufacturing_rounded,
                color: Color(0xFF0F766E),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'MrMoustafa',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: ActionChip(
              avatar: const Icon(Icons.language, size: 17),
              label: Text(
                isAr ? 'English' : 'عربي',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: widget.onToggleLanguage,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.precision_manufacturing_outlined),
            selectedIcon: const Icon(Icons.precision_manufacturing),
            label: s.navMachines,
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
            label: s.navInventory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            selectedIcon: const Icon(Icons.picture_as_pdf),
            label: s.navReports,
          ),
        ],
      ),
    );
  }
}
