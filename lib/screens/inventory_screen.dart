import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
import '../l10n/app_strings.dart';
import '../models/workshop_models.dart';
import '../utils/formatters.dart';

class InventoryScreen extends StatefulWidget {
  final VoidCallback onDataChanged;
  const InventoryScreen({super.key, required this.onDataChanged});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _repo = WorkshopRepository.instance;
  MachineType? _filterMachine;

  Future<void> _showAddNewMaterialDialog() async {
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);

    // No pre-filled values as requested
    final nameCtrl = TextEditingController();
    final specsCtrl = TextEditingController();
    final thicknessCtrl = TextEditingController();
    final lengthCtrl = TextEditingController();
    final widthCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final sheetsCtrl = TextEditingController();
    final minAreaCtrl = TextEditingController();
    final supplierCtrl = TextEditingController();
    MachineType selectedMachine = MachineType.co2;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final l = double.tryParse(lengthCtrl.text) ?? 0;
          final w = double.tryParse(widthCtrl.text) ?? 0;
          final count = int.tryParse(sheetsCtrl.text) ?? 0;
          final p = double.tryParse(priceCtrl.text) ?? 0;
          final sheetArea = (l * w) / 10000.0;
          final totalArea = sheetArea * count;
          final pricePerM2 = sheetArea > 0 ? p / sheetArea : 0.0;

          return AlertDialog(
            title: Text(s.addNewMaterial),
            content: SizedBox(
              width: 450,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<MachineType>(
                      initialValue: selectedMachine,
                      decoration: InputDecoration(
                        labelText: s.machineType,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: MachineType.values
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m.title(isAr)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedMachine = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: s.materialName,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: specsCtrl,
                            decoration: InputDecoration(
                              labelText: s.specs,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: thicknessCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: s.thicknessMm,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: lengthCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: InputDecoration(
                              labelText: s.sheetLengthCm,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: widthCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: InputDecoration(
                              labelText: s.sheetWidthCm,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: sheetsCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: InputDecoration(
                              labelText: s.sheetsCount,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: InputDecoration(
                              labelText: s.pricePerSheet,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: supplierCtrl,
                            decoration: InputDecoration(
                              labelText: s.supplierName,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: minAreaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: s.minAlertArea,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                              '${isAr ? 'مساحة اللوح' : 'Sheet Area'}: ${formatArea(sheetArea, isAr: isAr)}'),
                          Text(
                              '${isAr ? 'إجمالي المساحة' : 'Total Area'}: ${formatArea(totalArea, isAr: isAr)}'),
                          Text(
                            '${isAr ? 'سعر المتر المربع' : 'Price / m²'}: ${formatSar(pricePerM2, isAr: isAr)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F766E)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(isAr ? 'إلغاء' : 'Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty || l <= 0 || w <= 0 || count <= 0 || p <= 0) {
                    return;
                  }
                  await _repo.addNewMaterialFromSupplier(
                    name: name,
                    machineType: selectedMachine,
                    specs: specsCtrl.text.trim(),
                    thicknessMm: double.tryParse(thicknessCtrl.text) ?? 0,
                    sheetLengthCm: l,
                    sheetWidthCm: w,
                    pricePerSheet: p,
                    sheetsCount: count,
                    minAreaM2: double.tryParse(minAreaCtrl.text) ?? 0,
                    supplierName: supplierCtrl.text.trim().isEmpty
                        ? '-'
                        : supplierCtrl.text.trim(),
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  widget.onDataChanged();
                  setState(() {});
                },
                child: Text(s.saveToInventory),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showRestockDialog(RawMaterialItem mat) async {
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);
    final sheetsCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final supplierCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${s.restock}: ${mat.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                '${formatNum(mat.sheetLengthCm)} × ${formatNum(mat.sheetWidthCm)} cm (${formatArea(mat.sheetAreaM2, isAr: isAr)})'),
            const SizedBox(height: 12),
            TextField(
              controller: sheetsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.sheetsCount,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: s.pricePerSheet,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: supplierCtrl,
              decoration: InputDecoration(
                labelText: s.supplierName,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final count = int.tryParse(sheetsCtrl.text.trim()) ?? 0;
              final p = double.tryParse(priceCtrl.text.trim()) ?? mat.pricePerSheet;
              if (count <= 0) return;

              await _repo.restockMaterial(
                materialId: mat.id,
                sheetsCount: count,
                newPricePerSheet: p,
                supplierName: supplierCtrl.text.trim().isEmpty
                    ? mat.supplierName
                    : supplierCtrl.text.trim(),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              widget.onDataChanged();
              setState(() {});
            },
            child: Text(s.saveToInventory),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);

    final filtered = _filterMachine == null
        ? _repo.materials
        : _repo.materials
            .where((m) => m.machineType == _filterMachine)
            .toList();

    final totalValue =
        _repo.materials.fold<double>(0, (sum, m) => sum + m.totalStockValue);
    final totalArea =
        _repo.materials.fold<double>(0, (sum, m) => sum + m.totalAreaM2);
    final lowCount = _repo.lowOrOutOfStockMaterials.length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF115E59)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryCol(
                    isAr ? 'قيمة المخزون' : 'Stock Value',
                    formatSar(totalValue, isAr: isAr)),
                _summaryCol(
                    isAr ? 'المساحة الكلية' : 'Total Area',
                    formatArea(totalArea, isAr: isAr)),
                _summaryCol(
                    isAr ? 'تنبيهات' : 'Alerts', '$lowCount'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(isAr ? 'الكل' : 'All'),
                  selected: _filterMachine == null,
                  onSelected: (_) => setState(() => _filterMachine = null),
                ),
                const SizedBox(width: 8),
                ...MachineType.values.map((m) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(m.title(isAr)),
                        selected: _filterMachine == m,
                        onSelected: (_) => setState(() => _filterMachine = m),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(36),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    s.emptyInventory,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: Colors.grey.shade600, height: 1.5),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((m) {
              final statusColor = m.isOutOfStock
                  ? Colors.red.shade700
                  : m.isLowStock
                      ? Colors.orange.shade800
                      : Colors.green.shade700;
              final statusText = m.isOutOfStock
                  ? s.statusOut
                  : m.isLowStock
                      ? s.statusLow
                      : s.statusOk;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: (m.isLowStock || m.isOutOfStock)
                        ? statusColor.withValues(alpha: 0.5)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${m.name} (${formatNum(m.thicknessMm)} mm)',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${m.machineType.title(isAr)} • ${m.specs.isNotEmpty ? '${m.specs} • ' : ''}${m.supplierName}',
                      style:
                          TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatNum(m.sheetLengthCm)} × ${formatNum(m.sheetWidthCm)} cm • ${formatSar(m.pricePerSheet, isAr: isAr)} (${formatSar(m.pricePerM2, isAr: isAr)}/m²)',
                      style:
                          TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${s.available}: ${formatArea(m.totalAreaM2, isAr: isAr)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              '~ ${m.remainingSheets.toStringAsFixed(1)} ${isAr ? 'لوح' : 'sheets'}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _showRestockDialog(m),
                          icon: const Icon(Icons.local_shipping_outlined,
                              size: 16),
                          label: Text(s.restock),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddNewMaterialDialog,
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(s.addNewMaterial),
      ),
    );
  }

  Widget _summaryCol(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          val,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    );
  }
}
