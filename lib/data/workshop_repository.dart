import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workshop_models.dart';

class WorkshopRepository {
  static const _kMaterialsKey = 'mrmoustafa_materials_v2';
  static const _kJobsKey = 'mrmoustafa_jobs_v2';
  static const _kReceiptsKey = 'mrmoustafa_receipts_v2';
  static const _kLangKey = 'mrmoustafa_lang_ar_v2';

  static final WorkshopRepository instance = WorkshopRepository._();
  WorkshopRepository._();

  List<RawMaterialItem> materials = [];
  List<CuttingJob> jobs = [];
  List<SupplierReceipt> receipts = [];
  bool isArabic = true;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    isArabic = prefs.getBool(_kLangKey) ?? true;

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

  Future<void> toggleLanguage() async {
    isArabic = !isArabic;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLangKey, isArabic);
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kMaterialsKey, jsonEncode(materials.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _kJobsKey, jsonEncode(jobs.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _kReceiptsKey, jsonEncode(receipts.map((e) => e.toJson()).toList()));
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
        materialName: '$name (${_numStr(thicknessMm)} mm)',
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

  Future<String?> executeCuttingJob({
    required MachineType machineType,
    required String materialId,
    required String pieceName,
    required double pieceLengthCm,
    required double pieceWidthCm,
    required int quantity,
    required double cuttingTimeMinutes,
    required double wastePercent,
    required double manualCuttingCost,
    required double profitMarginPercent,
    required bool includeVat,
  }) async {
    final idx = materials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return isArabic ? 'الخامة غير موجودة في المخزون' : 'Material not found';

    final mat = materials[idx];
    final job = CuttingJob.calculate(
      id: 'job_${DateTime.now().millisecondsSinceEpoch}',
      machineType: machineType,
      material: mat,
      pieceName: pieceName,
      pieceLengthCm: pieceLengthCm,
      pieceWidthCm: pieceWidthCm,
      quantity: quantity,
      cuttingTimeMinutes: cuttingTimeMinutes,
      wastePercent: wastePercent,
      manualCuttingCost: manualCuttingCost,
      profitMarginPercent: profitMarginPercent,
      includeVat: includeVat,
      createdAt: DateTime.now().toIso8601String(),
    );

    if (mat.totalAreaM2 < job.deductedAreaM2) {
      return isArabic
          ? 'المساحة المتوفرة (${mat.totalAreaM2.toStringAsFixed(2)} م²) غير كافية! المطلوب: ${job.deductedAreaM2.toStringAsFixed(2)} م²'
          : 'Available area (${mat.totalAreaM2.toStringAsFixed(2)} m²) is insufficient! Required: ${job.deductedAreaM2.toStringAsFixed(2)} m²';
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

  String _numStr(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
