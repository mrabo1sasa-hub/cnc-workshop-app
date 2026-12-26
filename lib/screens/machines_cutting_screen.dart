import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
import '../models/workshop_models.dart';
import '../utils/formatters.dart';

class MachinesCuttingScreen extends StatefulWidget {
  final VoidCallback onDataChanged;
  final VoidCallback onGoToInventory;

  const MachinesCuttingScreen({
    super.key,
    required this.onDataChanged,
    required this.onGoToInventory,
  });

  @override
  State<MachinesCuttingScreen> createState() => _MachinesCuttingScreenState();
}

class _MachinesCuttingScreenState extends State<MachinesCuttingScreen> {
  final _repo = WorkshopRepository.instance;

  Future<void> _openCuttingCalculator(MachineType machine) async {
    final machineMaterials = _repo.getMaterialsByMachine(machine);
    if (machineMaterials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'لا توجد خامات مضافة لماكينة ${machine.titleAr}. أضف خامة من المخزون أولاً.'),
        ),
      );
      return;
    }

    RawMaterialItem selectedMat = machineMaterials.first;
    final pieceNameCtrl = TextEditingController();
    final lengthCtrl = TextEditingController(text: '50');
    final widthCtrl = TextEditingController(text: '40');
    final qtyCtrl = TextEditingController(text: '1');
    final wasteCtrl = TextEditingController(text: '5');
    final manualCostCtrl = TextEditingController(text: '30');
    final marginCtrl = TextEditingController(text: '35');
    bool includeVat = true;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final len = double.tryParse(lengthCtrl.text) ?? 0;
          final wid = double.tryParse(widthCtrl.text) ?? 0;
          final qty = int.tryParse(qtyCtrl.text) ?? 0;
          final waste = double.tryParse(wasteCtrl.text) ?? 0;
          final manualCost = double.tryParse(manualCostCtrl.text) ?? 0;
          final margin = double.tryParse(marginCtrl.text) ?? 0;

          final preview = CuttingJob.calculate(
            id: 'preview',
            machineType: machine,
            material: selectedMat,
            pieceName: pieceNameCtrl.text,
            pieceLengthCm: len,
            pieceWidthCm: wid,
            quantity: qty,
            wastePercent: waste,
            manualCuttingCost: manualCost,
            profitMarginPercent: margin,
            includeVat: includeVat,
            createdAt: '',
          );

          final enoughStock = selectedMat.totalAreaM2 >= preview.deductedAreaM2;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'عملية قص - ${machine.titleAr}',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<RawMaterialItem>(
                    initialValue: selectedMat,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'اختر الخامة من المخزن',
                      border: OutlineInputBorder(),
                    ),
                    items: machineMaterials.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.name} (${formatNum(m.thicknessMm)} مم) • متاح: ${formatArea(m.totalAreaM2)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedMat = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pieceNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم القطعة / وصف الطلب (مثال: لوحة اسم محل)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: lengthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'الطول (سم)',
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
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'العرض (سم)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'العدد',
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
                          controller: manualCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'تكلفة القص اليدوية (ر.س)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: wasteCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'نسبة الهالك (%)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: marginCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'هامش الربح (%)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('إضافة ضريبة القيمة المضافة (15%)'),
                    value: includeVat,
                    onChanged: (v) => setSheetState(() => includeVat = v),
                  ),

                  // Live Calculation Summary
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: enoughStock
                          ? Colors.teal.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: enoughStock
                            ? Colors.teal.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _calcRow(
                          'المساحة الصافية:',
                          formatArea(preview.netAreaM2),
                        ),
                        _calcRow(
                          'المساحة المخصومة (شامل الهالك ${formatNum(waste)}%):',
                          formatArea(preview.deductedAreaM2),
                          bold: true,
                          color: enoughStock ? null : Colors.red.shade800,
                        ),
                        _calcRow(
                          'سعر الخامة (${formatSar(selectedMat.pricePerM2)}/م²):',
                          formatSar(preview.materialCost),
                        ),
                        _calcRow(
                          'تكلفة القص اليدوية:',
                          formatSar(preview.manualCuttingCost),
                        ),
                        _calcRow(
                          'إجمالي التكلفة:',
                          formatSar(preview.totalProductionCost),
                          bold: true,
                        ),
                        _calcRow(
                          'الربح (${formatNum(margin)}%):',
                          formatSar(preview.profitAmount),
                          color: Colors.green.shade800,
                        ),
                        if (includeVat)
                          _calcRow(
                            'ضريبة القيمة المضافة (15%):',
                            formatSar(preview.vatAmount),
                          ),
                        const Divider(height: 14),
                        _calcRow(
                          'السعر النهائي للعميل:',
                          formatSar(preview.finalPrice),
                          bold: true,
                          fontSize: 16,
                          color: const Color(0xFF0F766E),
                        ),
                        if (!enoughStock) ...[
                          const SizedBox(height: 6),
                          Text(
                            'تنبيه: المساحة المتوفرة (${formatArea(selectedMat.totalAreaM2)}) لا تكفي!',
                            style: TextStyle(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: enoughStock && len > 0 && wid > 0 && qty > 0
                        ? () async {
                            final pName = pieceNameCtrl.text.trim().isEmpty
                                ? 'قطعة ${selectedMat.name}'
                                : pieceNameCtrl.text.trim();
                            final err = await _repo.executeCuttingJob(
                              machineType: machine,
                              materialId: selectedMat.id,
                              pieceName: pName,
                              pieceLengthCm: len,
                              pieceWidthCm: wid,
                              quantity: qty,
                              wastePercent: waste,
                              manualCuttingCost: manualCost,
                              profitMarginPercent: margin,
                              includeVat: includeVat,
                            );
                            if (!ctx.mounted) return;
                            if (err != null) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(err)));
                            } else {
                              Navigator.pop(ctx);
                              widget.onDataChanged();
                              setState(() {});

                              // Check updated stock status for immediate notification
                              final updatedMat = _repo.materials.firstWhere(
                                  (m) => m.id == selectedMat.id);
                              if (mounted) {
                                final stockMsg = updatedMat.isOutOfStock
                                    ? 'تحذير: نفد مخزون "${updatedMat.name}" بالكامل!'
                                    : updatedMat.isLowStock
                                        ? 'تنبيه: مخزون "${updatedMat.name}" أصبح منخفضاً (${formatArea(updatedMat.totalAreaM2)} متبقية)!'
                                        : 'تم القص والخصم بنجاح! المتبقي من "${updatedMat.name}": ${formatArea(updatedMat.totalAreaM2)}';

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(stockMsg),
                                    backgroundColor:
                                        (updatedMat.isLowStock ||
                                                updatedMat.isOutOfStock)
                                            ? Colors.orange.shade800
                                            : Colors.teal.shade700,
                                    duration: const Duration(seconds: 4),
                                  ),
                                );
                              }
                            }
                          }
                        : null,
                    icon: const Icon(Icons.content_cut),
                    label: const Text('تنفيذ القص وخصم المساحة من المخزون'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowStockItems = _repo.lowOrOutOfStockMaterials;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (lowStockItems.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.orange.shade800, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تنبيه حالة المخزون (${lowStockItems.length} خامات)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                      Text(
                        lowStockItems
                            .map((e) =>
                                '${e.name} (${formatArea(e.totalAreaM2)})')
                            .join(' • '),
                        style: TextStyle(
                            fontSize: 12, color: Colors.orange.shade900),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: widget.onGoToInventory,
                  child: const Text('المخزن'),
                ),
              ],
            ),
          ),

        const Text(
          'الماكينات الثلاث في الورشة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        _buildMachineCard(
          machine: MachineType.co2,
          icon: Icons.bolt,
          color: const Color(0xFF0284C7),
        ),
        _buildMachineCard(
          machine: MachineType.router,
          icon: Icons.carpenter,
          color: const Color(0xFFD97706),
        ),
        _buildMachineCard(
          machine: MachineType.metalLaser,
          icon: Icons.precision_manufacturing,
          color: const Color(0xFF4338CA),
        ),
      ],
    );
  }

  Widget _buildMachineCard({
    required MachineType machine,
    required IconData icon,
    required Color color,
  }) {
    final mats = _repo.getMaterialsByMachine(machine);
    final totalArea =
        mats.fold<double>(0, (sum, item) => sum + item.totalAreaM2);
    final jobsCount = _repo.jobs.where((j) => j.machineType == machine).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        machine.titleAr,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        machine.subtitleAr,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statChip('الخامات: ${mats.length} أصناف'),
                _statChip('المساحة المتاحة: ${formatArea(totalArea)}'),
                _statChip('العمليات: $jobsCount'),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openCuttingCalculator(machine),
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('حساب تكلفة القص وخصم الخامة'),
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800),
      ),
    );
  }

  Widget _calcRow(String label, String val,
      {bool bold = false, Color? color, double fontSize = 13}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(fontSize: fontSize - 0.5, color: Colors.black87)),
          Text(
            val,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
