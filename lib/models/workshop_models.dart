enum MachineType {
  co2('co2', 'ليزر CO2', 'CO2 Laser', 'تقطيع الأكريليك', 'Acrylic Cutting'),
  router('router', 'راوتر CNC', 'CNC Router', 'تقطيع وتشكيل الأخشاب', 'Wood Routing'),
  metalLaser('metalLaser', 'ليزر المعادن', 'Metal Laser', 'قص وتشكيل المعادن', 'Metal Cutting');

  final String key;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  const MachineType(
      this.key, this.titleAr, this.titleEn, this.subtitleAr, this.subtitleEn);

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String subtitle(bool isAr) => isAr ? subtitleAr : subtitleEn;

  static MachineType fromKey(String key) {
    return MachineType.values.firstWhere(
      (e) => e.key == key,
      orElse: () => MachineType.co2,
    );
  }
}

class RawMaterialItem {
  final String id;
  final String name;
  final MachineType machineType;
  final String specs;
  final double thicknessMm;
  final double sheetLengthCm;
  final double sheetWidthCm;
  final double pricePerSheet;
  final double totalAreaM2;
  final double minAreaM2;
  final String supplierName;
  final String updatedAt;

  RawMaterialItem({
    required this.id,
    required this.name,
    required this.machineType,
    required this.specs,
    required this.thicknessMm,
    required this.sheetLengthCm,
    required this.sheetWidthCm,
    required this.pricePerSheet,
    required this.totalAreaM2,
    required this.minAreaM2,
    required this.supplierName,
    required this.updatedAt,
  });

  double get sheetAreaM2 => (sheetLengthCm * sheetWidthCm) / 10000.0;
  double get pricePerM2 => sheetAreaM2 > 0 ? pricePerSheet / sheetAreaM2 : 0.0;
  double get remainingSheets =>
      sheetAreaM2 > 0 ? totalAreaM2 / sheetAreaM2 : 0.0;
  double get totalStockValue => totalAreaM2 * pricePerM2;
  bool get isOutOfStock => totalAreaM2 <= 0.005;
  bool get isLowStock => !isOutOfStock && totalAreaM2 <= minAreaM2;

  RawMaterialItem copyWith({
    double? totalAreaM2,
    double? pricePerSheet,
    String? supplierName,
    String? updatedAt,
  }) {
    return RawMaterialItem(
      id: id,
      name: name,
      machineType: machineType,
      specs: specs,
      thicknessMm: thicknessMm,
      sheetLengthCm: sheetLengthCm,
      sheetWidthCm: sheetWidthCm,
      pricePerSheet: pricePerSheet ?? this.pricePerSheet,
      totalAreaM2: totalAreaM2 ?? this.totalAreaM2,
      minAreaM2: minAreaM2,
      supplierName: supplierName ?? this.supplierName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'machineType': machineType.key,
        'specs': specs,
        'thicknessMm': thicknessMm,
        'sheetLengthCm': sheetLengthCm,
        'sheetWidthCm': sheetWidthCm,
        'pricePerSheet': pricePerSheet,
        'totalAreaM2': totalAreaM2,
        'minAreaM2': minAreaM2,
        'supplierName': supplierName,
        'updatedAt': updatedAt,
      };

  factory RawMaterialItem.fromJson(Map<String, dynamic> json) =>
      RawMaterialItem(
        id: json['id'] as String,
        name: json['name'] as String,
        machineType: MachineType.fromKey(json['machineType'] as String),
        specs: (json['specs'] as String?) ?? '',
        thicknessMm: (json['thicknessMm'] as num).toDouble(),
        sheetLengthCm: (json['sheetLengthCm'] as num).toDouble(),
        sheetWidthCm: (json['sheetWidthCm'] as num).toDouble(),
        pricePerSheet: (json['pricePerSheet'] as num).toDouble(),
        totalAreaM2: (json['totalAreaM2'] as num).toDouble(),
        minAreaM2: (json['minAreaM2'] as num).toDouble(),
        supplierName: (json['supplierName'] as String?) ?? '',
        updatedAt: json['updatedAt'] as String,
      );
}

class SupplierReceipt {
  final String id;
  final String materialId;
  final String materialName;
  final String supplierName;
  final int sheetsCount;
  final double addedAreaM2;
  final double totalCost;
  final String createdAt;

  SupplierReceipt({
    required this.id,
    required this.materialId,
    required this.materialName,
    required this.supplierName,
    required this.sheetsCount,
    required this.addedAreaM2,
    required this.totalCost,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'materialId': materialId,
        'materialName': materialName,
        'supplierName': supplierName,
        'sheetsCount': sheetsCount,
        'addedAreaM2': addedAreaM2,
        'totalCost': totalCost,
        'createdAt': createdAt,
      };

  factory SupplierReceipt.fromJson(Map<String, dynamic> json) =>
      SupplierReceipt(
        id: json['id'] as String,
        materialId: json['materialId'] as String,
        materialName: json['materialName'] as String,
        supplierName: json['supplierName'] as String,
        sheetsCount: json['sheetsCount'] as int,
        addedAreaM2: (json['addedAreaM2'] as num).toDouble(),
        totalCost: (json['totalCost'] as num).toDouble(),
        createdAt: json['createdAt'] as String,
      );
}

class CuttingJob {
  final String id;
  final MachineType machineType;
  final String materialId;
  final String materialName;
  final String pieceName;
  final double pieceLengthCm;
  final double pieceWidthCm;
  final int quantity;
  final double cuttingTimeMinutes;
  final double wastePercent;
  final double netAreaM2;
  final double deductedAreaM2;
  final double materialCost;
  final double manualCuttingCost;
  final double totalProductionCost;
  final double profitMarginPercent;
  final double profitAmount;
  final bool includeVat;
  final double vatAmount;
  final double finalPrice;
  final String createdAt;

  CuttingJob({
    required this.id,
    required this.machineType,
    required this.materialId,
    required this.materialName,
    required this.pieceName,
    required this.pieceLengthCm,
    required this.pieceWidthCm,
    required this.quantity,
    required this.cuttingTimeMinutes,
    required this.wastePercent,
    required this.netAreaM2,
    required this.deductedAreaM2,
    required this.materialCost,
    required this.manualCuttingCost,
    required this.totalProductionCost,
    required this.profitMarginPercent,
    required this.profitAmount,
    required this.includeVat,
    required this.vatAmount,
    required this.finalPrice,
    required this.createdAt,
  });

  static CuttingJob calculate({
    required String id,
    required MachineType machineType,
    required RawMaterialItem material,
    required String pieceName,
    required double pieceLengthCm,
    required double pieceWidthCm,
    required int quantity,
    required double cuttingTimeMinutes,
    required double wastePercent,
    required double manualCuttingCost,
    required double profitMarginPercent,
    required bool includeVat,
    required String createdAt,
  }) {
    final singleAreaM2 = (pieceLengthCm * pieceWidthCm) / 10000.0;
    final netAreaM2 = singleAreaM2 * quantity;
    final deductedAreaM2 = netAreaM2 * (1.0 + wastePercent / 100.0);
    final materialCost = deductedAreaM2 * material.pricePerM2;
    final totalProductionCost = materialCost + manualCuttingCost;
    final profitAmount = totalProductionCost * (profitMarginPercent / 100.0);
    final subtotal = totalProductionCost + profitAmount;
    final vatAmount = includeVat ? subtotal * 0.15 : 0.0;
    final finalPrice = subtotal + vatAmount;

    return CuttingJob(
      id: id,
      machineType: machineType,
      materialId: material.id,
      materialName: material.name,
      pieceName: pieceName,
      pieceLengthCm: pieceLengthCm,
      pieceWidthCm: pieceWidthCm,
      quantity: quantity,
      cuttingTimeMinutes: cuttingTimeMinutes,
      wastePercent: wastePercent,
      netAreaM2: netAreaM2,
      deductedAreaM2: deductedAreaM2,
      materialCost: materialCost,
      manualCuttingCost: manualCuttingCost,
      totalProductionCost: totalProductionCost,
      profitMarginPercent: profitMarginPercent,
      profitAmount: profitAmount,
      includeVat: includeVat,
      vatAmount: vatAmount,
      finalPrice: finalPrice,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'machineType': machineType.key,
        'materialId': materialId,
        'materialName': materialName,
        'pieceName': pieceName,
        'pieceLengthCm': pieceLengthCm,
        'pieceWidthCm': pieceWidthCm,
        'quantity': quantity,
        'cuttingTimeMinutes': cuttingTimeMinutes,
        'wastePercent': wastePercent,
        'netAreaM2': netAreaM2,
        'deductedAreaM2': deductedAreaM2,
        'materialCost': materialCost,
        'manualCuttingCost': manualCuttingCost,
        'totalProductionCost': totalProductionCost,
        'profitMarginPercent': profitMarginPercent,
        'profitAmount': profitAmount,
        'includeVat': includeVat,
        'vatAmount': vatAmount,
        'finalPrice': finalPrice,
        'createdAt': createdAt,
      };

  factory CuttingJob.fromJson(Map<String, dynamic> json) => CuttingJob(
        id: json['id'] as String,
        machineType: MachineType.fromKey(json['machineType'] as String),
        materialId: json['materialId'] as String,
        materialName: json['materialName'] as String,
        pieceName: json['pieceName'] as String,
        pieceLengthCm: (json['pieceLengthCm'] as num).toDouble(),
        pieceWidthCm: (json['pieceWidthCm'] as num).toDouble(),
        quantity: json['quantity'] as int,
        cuttingTimeMinutes:
            ((json['cuttingTimeMinutes'] as num?) ?? 0).toDouble(),
        wastePercent: (json['wastePercent'] as num).toDouble(),
        netAreaM2: (json['netAreaM2'] as num).toDouble(),
        deductedAreaM2: (json['deductedAreaM2'] as num).toDouble(),
        materialCost: (json['materialCost'] as num).toDouble(),
        manualCuttingCost: (json['manualCuttingCost'] as num).toDouble(),
        totalProductionCost: (json['totalProductionCost'] as num).toDouble(),
        profitMarginPercent: (json['profitMarginPercent'] as num).toDouble(),
        profitAmount: (json['profitAmount'] as num).toDouble(),
        includeVat: json['includeVat'] as bool,
        vatAmount: (json['vatAmount'] as num).toDouble(),
        finalPrice: (json['finalPrice'] as num).toDouble(),
        createdAt: json['createdAt'] as String,
      );
}
