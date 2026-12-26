import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
import '../l10n/app_strings.dart';
import '../models/workshop_models.dart';
import '../utils/formatters.dart';
import '../utils/pdf_exporter.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  MachineType? _filterMachine;
  final _repo = WorkshopRepository.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _repo.isArabic;
    final s = AppStrings(isAr);

    final jobs = _filterMachine == null
        ? _repo.jobs
        : _repo.jobs.where((j) => j.machineType == _filterMachine).toList();

    final totalSales =
        jobs.fold<double>(0, (sum, j) => sum + j.finalPrice);
    final totalMatCost =
        jobs.fold<double>(0, (sum, j) => sum + j.materialCost);
    final totalCutCost =
        jobs.fold<double>(0, (sum, j) => sum + j.manualCuttingCost);
    final totalProfit =
        jobs.fold<double>(0, (sum, j) => sum + j.profitAmount);

    return Column(
      children: [
        Material(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF0F766E),
            indicatorColor: const Color(0xFF0F766E),
            tabs: [
              Tab(text: s.cuttingHistory),
              Tab(text: s.supplierReceipts),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Cutting Jobs
              ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_repo.jobs.isNotEmpty || _repo.materials.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: OutlinedButton.icon(
                        onPressed: () => PdfExporter.printFullReportPdf(
                            jobs, _repo.materials, isAr),
                        icon: const Icon(Icons.picture_as_pdf),
                        label: Text(s.exportAllPdf),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      _kpiBox(
                          isAr ? 'إجمالي المبيعات' : 'Total Sales',
                          formatSar(totalSales, isAr: isAr),
                          Colors.teal.shade700),
                      _kpiBox(
                          isAr ? 'إجمالي الأرباح' : 'Total Profit',
                          formatSar(totalProfit, isAr: isAr),
                          Colors.green.shade700),
                      _kpiBox(
                          s.materialCost,
                          formatSar(totalMatCost, isAr: isAr),
                          Colors.indigo.shade700),
                      _kpiBox(
                          s.cuttingCost,
                          formatSar(totalCutCost, isAr: isAr),
                          Colors.amber.shade800),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(isAr ? 'الكل' : 'All'),
                          selected: _filterMachine == null,
                          onSelected: (_) =>
                              setState(() => _filterMachine = null),
                        ),
                        const SizedBox(width: 8),
                        ...MachineType.values.map((m) => Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(end: 8),
                              child: ChoiceChip(
                                label: Text(m.title(isAr)),
                                selected: _filterMachine == m,
                                onSelected: (_) =>
                                    setState(() => _filterMachine = m),
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (jobs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Center(
                        child: Text(
                          s.noJobsYet,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  else
                    ...jobs.map((j) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border:
                                Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${j.pieceName} (×${j.quantity})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.5),
                                    ),
                                  ),
                                  Text(
                                    formatSar(j.finalPrice, isAr: isAr),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F766E),
                                      fontSize: 15.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${j.machineType.title(isAr)} • ${j.materialName}',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.grey.shade700),
                              ),
                              Text(
                                '${formatNum(j.pieceLengthCm)}×${formatNum(j.pieceWidthCm)} cm • ${formatNum(j.cuttingTimeMinutes)} ${isAr ? 'دقيقة' : 'min'} • ${formatArea(j.deductedAreaM2, isAr: isAr)}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600),
                              ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      '${s.materialCost}: ${formatSar(j.materialCost, isAr: isAr)}',
                                      style: const TextStyle(fontSize: 12)),
                                  Text(
                                      '${s.cuttingCost}: ${formatSar(j.manualCuttingCost, isAr: isAr)}',
                                      style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    formatDateShort(j.createdAt),
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade500),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: () =>
                                        PdfExporter.printOrSaveJobPdf(j, isAr),
                                    icon: const Icon(Icons.print_outlined,
                                        size: 16),
                                    label: Text(s.exportPdf),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),

              // Tab 2: Supplier Receipts
              ListView(
                padding: const EdgeInsets.all(20),
                children: _repo.receipts.isEmpty
                    ? [
                        Container(
                          padding: const EdgeInsets.all(36),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Center(
                            child: Text(
                              s.noReceiptsYet,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ),
                        ),
                      ]
                    : _repo.receipts
                        .map((r) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFFE2E8F0)),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      Colors.blue.withValues(alpha: 0.1),
                                  child: Icon(Icons.local_shipping,
                                      color: Colors.blue.shade700),
                                ),
                                title: Text(r.materialName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  '${r.supplierName}\n${r.sheetsCount} ${isAr ? 'ألواح' : 'sheets'} (${formatArea(r.addedAreaM2, isAr: isAr)}) • ${formatDateShort(r.createdAt)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Text(
                                  formatSar(r.totalCost, isAr: isAr),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade800,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpiBox(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(
                fontSize: 14.5, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
