import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
import '../l10n/app_strings.dart';
import '../models/workshop_models.dart';
import '../utils/formatters.dart';
import '../utils/pdf_exporter.dart';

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
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);
    final machineMaterials = _repo.getMaterialsByMachine(machine);

    if (machineMaterials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.noMaterialsForMachine),
          action: SnackBarAction(
            label: s.navInventory,
            onPressed: widget.onGoToInventory,
          ),
        ),
      );
      return;
    }

    RawMaterialItem selectedMat = machineMaterials.first;
    // No pre-filled values as requested
    final pieceNameCtrl = TextEditingController();
    final lengthCtrl = TextEditingController();
    final widthCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final manualCostCtrl = TextEditingController();
    final wasteCtrl = TextEditingController();
    final marginCtrl = TextEditingController();
    bool includeVat = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final len = double.tryParse(lengthCtrl.text) ?? 0;
          final wid = double.tryParse(widthCtrl.text) ?? 0;
          final qty = int.tryParse(qtyCtrl.text) ?? 0;
          final timeMin = double.tryParse(timeCtrl.text) ?? 0;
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
            cuttingTimeMinutes: timeMin,
            wastePercent: waste,
            manualCuttingCost: manualCost,
            profitMarginPercent: margin,
            includeVat: includeVat,
            createdAt: '',
          );

          final hasDimensions = len > 0 && wid > 0 && qty > 0;
          final enoughStock = selectedMat.totalAreaM2 >= preview.deductedAreaM2;

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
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
                        '${s.startCutting} • ${machine.title(isAr)}',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<RawMaterialItem>(
                    initialValue: selectedMat,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: s.selectMaterial,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: machineMaterials.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.name} (${formatNum(m.thicknessMm)} mm) • ${s.available}: ${formatArea(m.totalAreaM2, isAr: isAr)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedMat = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: pieceNameCtrl,
                    decoration: InputDecoration(
                      labelText: s.pieceName,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: lengthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.lengthCm,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: widthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.widthCm,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.quantity,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: timeCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.cuttingTimeMin,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: manualCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.manualCuttingCost,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: wasteCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: s.wastePercent,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: marginCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setSheetState(() {}),
                    decoration: InputDecoration(
                      labelText: s.profitMargin,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.includeVat),
                    value: includeVat,
                    onChanged: (v) => setSheetState(() => includeVat = v),
                  ),

                  // Calm Summary Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: enoughStock
                          ? const Color(0xFFF0FDFA)
                          : const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: enoughStock
                            ? const Color(0xFF99F6E4)
                            : const Color(0xFFFECACA),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _calcRow(s.netArea,
                            formatArea(preview.netAreaM2, isAr: isAr)),
                        _calcRow(
                          s.deductedArea,
                          formatArea(preview.deductedAreaM2, isAr: isAr),
                          bold: true,
                          color: enoughStock ? null : Colors.red.shade700,
                        ),
                        _calcRow(s.materialCost,
                            formatSar(preview.materialCost, isAr: isAr)),
                        _calcRow(s.cuttingCost,
                            formatSar(preview.manualCuttingCost, isAr: isAr)),
                        _calcRow(
                          s.totalCost,
                          formatSar(preview.totalProductionCost, isAr: isAr),
                          bold: true,
                        ),
                        _calcRow(
                          s.profit,
                          formatSar(preview.profitAmount, isAr: isAr),
                          color: Colors.green.shade700,
                        ),
                        if (includeVat)
                          _calcRow(s.vat15,
                              formatSar(preview.vatAmount, isAr: isAr)),
                        const Divider(height: 16),
                        _calcRow(
                          s.finalPrice,
                          formatSar(preview.finalPrice, isAr: isAr),
                          bold: true,
                          fontSize: 16,
                          color: const Color(0xFF0F766E),
                        ),
                        if (!enoughStock) ...[
                          const SizedBox(height: 6),
                          Text(
                            s.insufficientStock,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: hasDimensions && enoughStock
                        ? () async {
                            final pName = pieceNameCtrl.text.trim().isEmpty
                                ? selectedMat.name
                                : pieceNameCtrl.text.trim();
                            final err = await _repo.executeCuttingJob(
                              machineType: machine,
                              materialId: selectedMat.id,
                              pieceName: pName,
                              pieceLengthCm: len,
                              pieceWidthCm: wid,
                              quantity: qty,
                              cuttingTimeMinutes: timeMin,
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
                              final savedJob = _repo.jobs.first;
                              Navigator.pop(ctx);
                              widget.onDataChanged();
                              setState(() {});
                              if (mounted) {
                                _showJobDoneDialog(savedJob, isAr);
                              }
                            }
                          }
                        : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(s.executeAndPrint),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  Future<void> _showJobDoneDialog(CuttingJob job, bool isAr) async {
    final s = AppStrings(isAr);
    final updatedMat =
        _repo.materials.firstWhere((m) => m.id == job.materialId);
    final stockMsg = updatedMat.isOutOfStock
        ? (isAr
            ? 'تحذير: نفد مخزون "${updatedMat.name}" بالكامل!'
            : 'Warning: "${updatedMat.name}" is now out of stock!')
        : updatedMat.isLowStock
            ? (isAr
                ? 'تنبيه: مخزون "${updatedMat.name}" منخفض (${formatArea(updatedMat.totalAreaM2, isAr: isAr)})'
                : 'Alert: "${updatedMat.name}" stock is low (${formatArea(updatedMat.totalAreaM2, isAr: isAr)})')
            : (isAr
                ? 'المتبقي من "${updatedMat.name}": ${formatArea(updatedMat.totalAreaM2, isAr: isAr)}'
                : 'Remaining "${updatedMat.name}": ${formatArea(updatedMat.totalAreaM2, isAr: isAr)}');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAr ? 'تم تنفيذ عملية القص' : 'Cutting Job Completed'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.finalPrice}: ${formatSar(job.finalPrice, isAr: isAr)}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF0F766E)),
            ),
            const SizedBox(height: 8),
            Text(stockMsg),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إغلاق' : 'Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await PdfExporter.printOrSaveJobPdf(job, isAr);
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(s.exportPdf),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);
    final lowStockItems = _repo.lowOrOutOfStockMaterials;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (lowStockItems.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.orange.shade800, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isAr
                        ? 'تنبيه المخزون: ${lowStockItems.map((e) => e.name).join('، ')}'
                        : 'Low Stock: ${lowStockItems.map((e) => e.name).join(', ')}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade900),
                  ),
                ),
                TextButton(
                  onPressed: widget.onGoToInventory,
                  child: Text(s.navInventory),
                ),
              ],
            ),
          ),
        Text(
          s.machinesHeader,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        _buildMachineCard(
          machine: MachineType.co2,
          icon: Icons.bolt_rounded,
          color: const Color(0xFF0284C7),
          isAr: isAr,
          s: s,
        ),
        _buildMachineCard(
          machine: MachineType.router,
          icon: Icons.carpenter_rounded,
          color: const Color(0xFFD97706),
          isAr: isAr,
          s: s,
        ),
        _buildMachineCard(
          machine: MachineType.metalLaser,
          icon: Icons.precision_manufacturing_rounded,
          color: const Color(0xFF4F46E5),
          isAr: isAr,
          s: s,
        ),
      ],
    );
  }

  Widget _buildMachineCard({
    required MachineType machine,
    required IconData icon,
    required Color color,
    required bool isAr,
    required AppStrings s,
  }) {
    final mats = _repo.getMaterialsByMachine(machine);
    final totalArea =
        mats.fold<double>(0, (sum, item) => sum + item.totalAreaM2);
    final jobsCount = _repo.jobs.where((j) => j.machineType == machine).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      machine.title(isAr),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      machine.subtitle(isAr),
                      style: TextStyle(
                          fontSize: 13.5, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _pill('${mats.length} ${isAr ? 'خامات' : 'materials'}'),
              const SizedBox(width: 8),
              _pill(formatArea(totalArea, isAr: isAr)),
              const SizedBox(width: 8),
              _pill('$jobsCount ${isAr ? 'عمليات' : 'jobs'}'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openCuttingCalculator(machine),
              icon: const Icon(Icons.calculate_outlined),
              label: Text(s.startCutting),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800),
      ),
    );
  }

  Widget _calcRow(String label, String val,
      {bool bold = false, Color? color, double fontSize = 13.5}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
