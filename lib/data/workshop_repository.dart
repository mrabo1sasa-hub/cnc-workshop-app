import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workshop_models.dart';

class WorkshopRepository {
  static const _kMaterialsKey = 'workshop_materials_v1';
  static const _kJobsKey = 'workshop_jobs_v1';
  static const _kReceiptsKey = 'workshop_receipts_v1';
  static const _kInitializedKey = 'workshop_initialized_v1';

  static final WorkshopRepository instance = WorkshopRepository._();
  WorkshopRepository._();

  List<RawMaterialItem> materials = [];
  List<CuttingJob> jobs = [];
  List<SupplierReceipt> receipts = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool(_kInitializedKey) ?? false;

    if (!initialized) {
      await _seedDemoData(prefs);
    } else {
      final matJson = prefs.getString(_kMaterialsKey);
      final jobJson = prefs.getString(_kJobsKey);
      final recJson = prefs.getString(_kReceiptsKey);

      materials = matJson != null
          ? (jsonDecode(matJson) as List)
              .map((e) => RawMaterialItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : [];
      jobs = jobJson != null
          ? (jsonDecode(jobJson) as List)
              .map((e) => CuttingJob.fromJson(e as Map<String, dynamic>))
              .toList()
          : [];
      receipts = recJson != null
          ? (jsonDecode(recJson) as List)
              .map((e) => SupplierReceipt.fromJson(e as Map<String, dynamic>))
              .toList()
          : [];
    }
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kMaterialsKey, jsonEncode(materials.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _kJobsKey, jsonEncode(jobs.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _kReceiptsKey, jsonEncode(receipts.map((e) => e.toJson()).toList()));
    await prefs.setBool(_kInitializedKey, true);
  }

  Future<void> _seedDemoData(SharedPreferences prefs) async {
    final now = DateTime.now().toIso8601String();

    materials = [
      RawMaterialItem(
        id: 'mat_1',
        name: 'أكريليك شفاف صب',
        machineType: MachineType.co2,
        specs: 'شفاف عالي النقاء - تايواني',
        thicknessMm: 3,
        sheetLengthCm: 244,
        sheetWidthCm: 122,
        pricePerSheet: 210,
        totalAreaM2: 14.88, // ~5 ألواح
        minAreaM2: 4.0,
        supplierName: 'مؤسسة أطياف للخامات',
        updatedAt: now,
      ),
      RawMaterialItem(
        id: 'mat_2',
        name: 'أكريليك أسود لامع',
        machineType: MachineType.co2,
        specs: 'أسود لامع وجهين',
        thicknessMm: 5,
        sheetLengthCm: 244,
        sheetWidthCm: 122,
        pricePerSheet: 320,
        totalAreaM2: 2.40, // مخزون منخفض للتنبيه
        minAreaM2: 3.0,
        supplierName: 'مؤسسة أطياف للخامات',
        updatedAt: now,
      ),
      RawMaterialItem(
        id: 'mat_3',
        name: 'خشب MDF إسباني',
        machineType: MachineType.router,
        specs: 'MDF وجهين أبيض ناعم',
        thicknessMm: 18,
        sheetLengthCm: 244,
        sheetWidthCm: 122,
        pricePerSheet: 145,
        totalAreaM2: 23.81, // 8 ألواح
        minAreaM2: 6.0,
        supplierName: 'شركة الأخشاب الحديثة',
        updatedAt: now,
      ),
      RawMaterialItem(
        id: 'mat_4',
        name: 'خشب طبيعي زان',
        machineType: MachineType.router,
        specs: 'زان مبخر درجة أولى',
        thicknessMm: 22,
        sheetLengthCm: 200,
        sheetWidthCm: 100,
        pricePerSheet: 380,
        totalAreaM2: 8.0, // 4 ألواح
        minAreaM2: 3.0,
        supplierName: 'شركة الأخشاب الحديثة',
        updatedAt: now,
      ),
      RawMaterialItem(
        id: 'mat_5',
        name: 'صاج حديد أسود',
        machineType: MachineType.metalLaser,
        specs: 'حديد سحب بارد',
        thicknessMm: 2,
        sheetLengthCm: 200,
        sheetWidthCm: 100,
        pricePerSheet: 195,
        totalAreaM2: 12.0, // 6 ألواح
        minAreaM2: 4.0,
        supplierName: 'مصنع المعادن المتحدة',
        updatedAt: now,
      ),
      RawMaterialItem(
        id: 'mat_6',
        name: 'ستانلس ستيل 304',
        machineType: MachineType.metalLaser,
        specs: 'فضي لامع مقاوم للصدأ',
        thicknessMm: 1.5,
        sheetLengthCm: 244,
        sheetWidthCm: 122,
        pricePerSheet: 540,
        totalAreaM2: 5.95, // لوحان
        minAreaM2: 3.0,
        supplierName: 'مصنع المعادن المتحدة',
        updatedAt: now,
      ),
    ];

    receipts = [
      SupplierReceipt(
        id: 'rec_1',
        materialId: 'mat_1',
        materialName: 'أكريليك شفاف صب (3 مم)',
        supplierName: 'مؤسسة أطياف للخامات',
        sheetsCount: 5,
        addedAreaM2: 14.88,
        totalCost: 1050,
        createdAt: now,
      ),
      SupplierReceipt(
        id: 'rec_2',
        materialId: 'mat_3',
        materialName: 'خشب MDF إسباني (18 مم)',
        supplierName: 'شركة الأخشاب الحديثة',
        sheetsCount: 8,
        addedAreaM2: 23.81,
        totalCost: 1160,
        createdAt: now,
      ),
    ];

    jobs = [
      CuttingJob.calculate(
        id: 'job_1',
        machineType: MachineType.co2,
        material: materials[0],
        pieceName: 'حروف بارزة لوحة محل',
        pieceLengthCm: 80,
        pieceWidthCm: 50,
        quantity: 2,
        wastePercent: 5,
        manualCuttingCost: 65,
        profitMarginPercent: 35,
        includeVat: true,
        createdAt: now,
      ),
      CuttingJob.calculate(
        id: 'job_2',
        machineType: MachineType.router,
        material: materials[2],
        pieceName: 'ديكور جداري مفرغ CNC',
        pieceLengthCm: 120,
        pieceWidthCm: 90,
        quantity: 1,
        wastePercent: 8,
        manualCuttingCost: 110,
        profitMarginPercent: 40,
        includeVat: true,
        createdAt: now,
      ),
    ];

    await _saveAll();
  }

  List<RawMaterialItem> getMaterialsByMachine(MachineType type) =>
      materials.where((m) => m.machineType == type).toList();

  List<RawMaterialItem> get lowOrOutOfStockMaterials =>
      materials.where((m) => m.isLowStock || m.isOutOfStock).toList();

  Future<void> addNewMaterialFromSupplier({
    required String name,
    required MachineType machineType,
    required String specs,
    required double thicknessMm,
    required double sheetLengthCm,
    required double sheetWidthCm,
    required double pricePerSheet,
    required int sheetsCount,
    required double minAreaM2,
    required String supplierName,
  }) async {
    final now = DateTime.now().toIso8601String();
    final sheetAreaM2 = (sheetLengthCm * sheetWidthCm) / 10000.0;
    final addedAreaM2 = sheetAreaM2 * sheetsCount;
    final id = 'mat_${DateTime.now().millisecondsSinceEpoch}';

    final item = RawMaterialItem(
      id: id,
      name: name,
      machineType: machineType,
      specs: specs,
      thicknessMm: thicknessMm,
      sheetLengthCm: sheetLengthCm,
      sheetWidthCm: sheetWidthCm,
      pricePerSheet: pricePerSheet,
      totalAreaM2: addedAreaM2,
      minAreaM2: minAreaM2,
      supplierName: supplierName,
      updatedAt: now,
    );

    materials.insert(0, item);
    receipts.insert(
      0,
      SupplierReceipt(
        id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        materialId: id,
        materialName: '$name (${formatNumSimple(thicknessMm)} مم)',
        supplierName: supplierName,
        sheetsCount: sheetsCount,
        addedAreaM2: addedAreaM2,
        totalCost: pricePerSheet * sheetsCount,
        createdAt: now,
      ),
    );
    await _saveAll();
  }

  Future<void> restockMaterial({
    required String materialId,
    required int sheetsCount,
    required double newPricePerSheet,
    required String supplierName,
  }) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;

    final current = materials[idx];
    final addedArea = current.sheetAreaM2 * sheetsCount;
    final now = DateTime.now().toIso8601String();

    materials[idx] = current.copyWith(
      totalAreaM2: current.totalAreaM2 + addedArea,
      pricePerSheet: newPricePerSheet,
      supplierName: supplierName,
      updatedAt: now,
    );

    receipts.insert(
      0,
      SupplierReceipt(
        id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        materialId: current.id,
        materialName: current.name,
        supplierName: supplierName,
        sheetsCount: sheetsCount,
        addedAreaM2: addedArea,
        totalCost: newPricePerSheet * sheetsCount,
        createdAt: now,
      ),
    );

    await _saveAll();
  }

  /// Executes a cutting job:
  /// Validates stock area, deducts (piece area + waste %) from inventory, and records job.
  /// Returns an error message if stock is insufficient, or null on success.
  Future<String?> executeCuttingJob({
    required MachineType machineType,
    required String materialId,
    required String pieceName,
    required double pieceLengthCm,
    required double pieceWidthCm,
    required int quantity,
    required double wastePercent,
    required double manualCuttingCost,
    required double profitMarginPercent,
    required bool includeVat,
  }) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return 'الخامة غير موجودة في المخزون';

    final mat = materials[idx];
    final job = CuttingJob.calculate(
      id: 'job_${DateTime.now().millisecondsSinceEpoch}',
      machineType: machineType,
      material: mat,
      pieceName: pieceName,
      pieceLengthCm: pieceLengthCm,
      pieceWidthCm: pieceWidthCm,
      quantity: quantity,
      wastePercent: wastePercent,
      manualCuttingCost: manualCuttingCost,
      profitMarginPercent: profitMarginPercent,
      includeVat: includeVat,
      createdAt: DateTime.now().toIso8601String(),
    );

    if (mat.totalAreaM2 < job.deductedAreaM2) {
      return 'المساحة المتوفرة من "${mat.name}" (${mat.totalAreaM2.toStringAsFixed(2)} م²) غير كافية! المطلوب شامل الهالك: ${job.deductedAreaM2.toStringAsFixed(2)} م²';
    }

    final remaining =
        (mat.totalAreaM2 - job.deductedAreaM2).clamp(0.0, double.infinity);
    materials[idx] = mat.copyWith(
      totalAreaM2: double.parse(remaining.toStringAsFixed(4)),
      updatedAt: DateTime.now().toIso8601String(),
    );

    jobs.insert(0, job);
    await _saveAll();
    return null;
  }

  Future<void> deleteMaterial(String id) async {
    materials.removeWhere((m) => m.id == id);
    await _saveAll();
  }

  String formatNumSimple(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
