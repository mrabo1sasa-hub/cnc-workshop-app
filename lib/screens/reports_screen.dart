import 'package:flutter/material.dart';
import '../data/workshop_repository.dart';
import '../models/workshop_models.dart';
import '../utils/formatters.dart';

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
            tabs: const [
              Tab(text: 'سجل عمليات القص'),
              Tab(text: 'استلامات الموردين'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Cutting Jobs
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.1,
                    children: [
                      _kpiBox('إجمالي المبيعات', formatSar(totalSales),
                          Colors.teal.shade700),
                      _kpiBox('إجمالي الأرباح', formatSar(totalProfit),
                          Colors.green.shade700),
                      _kpiBox('تكلفة الخامات', formatSar(totalMatCost),
                          Colors.indigo.shade700),
                      _kpiBox('تكاليف القص اليدوية', formatSar(totalCutCost),
                          Colors.amber.shade800),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('الكل'),
                          selected: _filterMachine == null,
                          onSelected: (_) =>
                              setState(() => _filterMachine = null),
                        ),
                        const SizedBox(width: 6),
                        ...MachineType.values.map((m) => Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: ChoiceChip(
                                label: Text(m.titleAr),
                                selected: _filterMachine == m,
                                onSelected: (_) =>
                                    setState(() => _filterMachine = m),
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (jobs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('لا توجد عمليات قص مسجلة')),
                    )
                  else
                    ...jobs.map((j) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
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
                                            fontSize: 15),
                                      ),
                                    ),
                                    Text(
                                      formatSar(j.finalPrice),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F766E),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${j.machineType.titleAr} • ${j.materialName}',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.grey.shade700),
                                ),
                                Text(
                                  'المقاس: ${formatNum(j.pieceLengthCm)}×${formatNum(j.pieceWidthCm)} سم | المخصوم (شامل هالك ${formatNum(j.wastePercent)}%): ${formatArea(j.deductedAreaM2)}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600),
                                ),
                                const Divider(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('خامة: ${formatSar(j.materialCost)}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text(
                                        'قص: ${formatSar(j.manualCuttingCost)}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text('ربح: ${formatSar(j.profitAmount)}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green.shade700,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${j.includeVat ? 'شامل ضريبة 15% (${formatSar(j.vatAmount)}) • ' : 'بدون ضريبة • '}${formatDateShort(j.createdAt)}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),

              // Tab 2: Supplier Receipts
              ListView(
                padding: const EdgeInsets.all(16),
                children: _repo.receipts.isEmpty
                    ? [
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                              child: Text('لا توجد فواتير استلام موردين')),
                        ),
                      ]
                    : _repo.receipts
                        .map((r) => Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade200),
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
                                  'المورد: ${r.supplierName}\n${r.sheetsCount} ألواح (${formatArea(r.addedAreaM2)}) • ${formatDateShort(r.createdAt)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Text(
                                  formatSar(r.totalCost),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
