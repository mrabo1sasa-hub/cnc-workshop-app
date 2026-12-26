import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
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
    final nameCtrl = TextEditingController();
    final specsCtrl = TextEditingController();
    final thicknessCtrl = TextEditingController(text: '3');
    final lengthCtrl = TextEditingController(text: '244');
    final widthCtrl = TextEditingController(text: '122');
    final priceCtrl = TextEditingController();
    final sheetsCtrl = TextEditingController(text: '5');
    final minAreaCtrl = TextEditingController(text: '4');
    final supplierCtrl = TextEditingController();
    MachineType selectedMachine = MachineType.co2;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final l = double.tryParse(lengthCtrl.text) ?? 0;
          final w = double.tryParse(widthCtrl.text) ?? 0;
          final s = int.tryParse(sheetsCtrl.text) ?? 0;
          final p = double.tryParse(priceCtrl.text) ?? 0;
          final sheetArea = (l * w) / 10000.0;
          final totalArea = sheetArea * s;
          final pricePerM2 = sheetArea > 0 ? p / sheetArea : 0.0;

          return AlertDialog(
            title: const Text('استلام خامة جديدة من المورد'),
            content: SizedBox(
              width: 450,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<MachineType>(
                      initialValue: selectedMachine,
                      decoration: const InputDecoration(
                        labelText: 'الماكينة المخصصة للخامة',
                        border: OutlineInputBorder(),
                      ),
                      items: MachineType.values
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m.titleAr),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedMachine = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم الخامة (مثال: أكريليك ذهبي مراية)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: specsCtrl,
                            decoration: const InputDecoration(
                              labelText: 'المواصفات / اللون / النوع',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: thicknessCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'السماكة (مم)',
                              border: OutlineInputBorder(),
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
                            decoration: const InputDecoration(
                              labelText: 'طول اللوح (سم)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: widthCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'عرض اللوح (سم)',
                              border: OutlineInputBorder(),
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
                            decoration: const InputDecoration(
                              labelText: 'عدد الألواح المستلمة',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'سعر اللوح (ر.س)',
                              border: OutlineInputBorder(),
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
                            decoration: const InputDecoration(
                              labelText: 'اسم المورد',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: minAreaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'حد التنبيه (م²)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('مساحة اللوح الواحد: ${formatArea(sheetArea)}'),
                          Text(
                              'إجمالي المساحة المضافة: ${formatArea(totalArea)}'),
                          Text(
                            'سعر المتر المربع: ${formatSar(pricePerM2)} / م²',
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
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty || l <= 0 || w <= 0 || s <= 0 || p <= 0) {
                    return;
                  }
                  await _repo.addNewMaterialFromSupplier(
                    name: name,
                    machineType: selectedMachine,
                    specs: specsCtrl.text.trim(),
                    thicknessMm: double.tryParse(thicknessCtrl.text) ?? 1,
                    sheetLengthCm: l,
                    sheetWidthCm: w,
                    pricePerSheet: p,
                    sheetsCount: s,
                    minAreaM2: double.tryParse(minAreaCtrl.text) ?? 3,
                    supplierName: supplierCtrl.text.trim().isEmpty
                        ? 'مورد عام'
                        : supplierCtrl.text.trim(),
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  widget.onDataChanged();
                  setState(() {});
                },
                child: const Text('إضافة للمخزن'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showRestockDialog(RawMaterialItem mat) async {
    final sheetsCtrl = TextEditingController(text: '3');
    final priceCtrl =
        TextEditingController(text: mat.pricePerSheet.toStringAsFixed(2));
    final supplierCtrl = TextEditingController(text: mat.supplierName);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('توريد من المورد: ${mat.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                'مقاس اللوح: ${formatNum(mat.sheetLengthCm)} × ${formatNum(mat.sheetWidthCm)} سم (${formatArea(mat.sheetAreaM2)})'),
            const SizedBox(height: 10),
            TextField(
              controller: sheetsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عدد الألواح المستلمة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'سعر اللوح الجديد (ر.س)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: supplierCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم المورد',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              final s = int.tryParse(sheetsCtrl.text.trim()) ?? 0;
              final p = double.tryParse(priceCtrl.text.trim()) ?? 0;
              if (s <= 0 || p <= 0) return;

              await _repo.restockMaterial(
                materialId: mat.id,
                sheetsCount: s,
                newPricePerSheet: p,
                supplierName: supplierCtrl.text.trim().isEmpty
                    ? mat.supplierName
                    : supplierCtrl.text.trim(),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              widget.onDataChanged();
              setState(() {});
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('تم استلام الشحنة وإضافتها للمخزن')),
                );
              }
            },
            child: const Text('تأكيد الاستلام'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filterMachine == null
        ? _repo.materials
        : _repo.materials
            .where((m) => m.machineType == _filterMachine)
            .toList();

    final totalValue =
        _repo.materials.fold<double>(0, (s, m) => s + m.totalStockValue);
    final totalArea =
        _repo.materials.fold<double>(0, (s, m) => s + m.totalAreaM2);
    final lowCount = _repo.lowOrOutOfStockMaterials.length;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF115E59)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryCol('قيمة المخزون', formatSar(totalValue)),
                _summaryCol('المساحة الكلية', formatArea(totalArea)),
                _summaryCol('تنبيهات النقص', '$lowCount خامة'),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: _filterMachine == null,
                  onSelected: (_) => setState(() => _filterMachine = null),
                ),
                const SizedBox(width: 6),
                ...MachineType.values.map((m) => Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(m.titleAr),
                        selected: _filterMachine == m,
                        onSelected: (_) => setState(() => _filterMachine = m),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...filtered.map((m) {
            final statusColor = m.isOutOfStock
                ? Colors.red.shade700
                : m.isLowStock
                    ? Colors.orange.shade800
                    : Colors.green.shade700;
            final statusText = m.isOutOfStock
                ? 'نفد المخزون'
                : m.isLowStock
                    ? 'مخزون منخفض'
                    : 'متوفر';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: (m.isLowStock || m.isOutOfStock)
                      ? statusColor.withValues(alpha: 0.6)
                      : Colors.grey.shade200,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${m.name} (${formatNum(m.thicknessMm)} مم)',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15.5),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${m.machineType.titleAr} • ${m.specs.isNotEmpty ? '${m.specs} • ' : ''}المورد: ${m.supplierName}',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مقاس اللوح: ${formatNum(m.sheetLengthCm)} × ${formatNum(m.sheetWidthCm)} سم | سعر اللوح: ${formatSar(m.pricePerSheet)} (${formatSar(m.pricePerM2)}/م²)',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المتبقي: ${formatArea(m.totalAreaM2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: statusColor,
                              ),
                            ),
                            Text(
                              'يعادل ~ ${m.remainingSheets.toStringAsFixed(1)} لوح',
                              style: TextStyle(
                                  fontSize: 11.5, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _showRestockDialog(m),
                          icon: const Icon(Icons.local_shipping_outlined,
                              size: 16),
                          label: const Text('استلام من المورد'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 75),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddNewMaterialDialog,
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('استلام خامة جديدة'),
      ),
    );
  }

  Widget _summaryCol(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
        const SizedBox(height: 3),
        Text(
          val,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}
