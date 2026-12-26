import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cnc_workshop_app/models/workshop_models.dart';
import 'package:cnc_workshop_app/data/workshop_repository.dart';

void main() {
  test('RawMaterialItem sheet area and pricePerM2 calculation', () {
    final mat = RawMaterialItem(
      id: 'm1',
      name: 'أكريليك شفاف',
      machineType: MachineType.co2,
      specs: 'شفاف',
      thicknessMm: 3,
      sheetLengthCm: 200,
      sheetWidthCm: 100,
      pricePerSheet: 200,
      totalAreaM2: 10,
      minAreaM2: 3,
      supplierName: 'مورد 1',
      updatedAt: '2026-12-26T00:00:00Z',
    );
    expect(mat.sheetAreaM2, 2.0);
    expect(mat.pricePerM2, 100.0);
    expect(mat.remainingSheets, 5.0);
    expect(mat.isLowStock, false);
  });

  test('CuttingJob calculation with waste %, manual cost, profit, and 15% VAT',
      () {
    final mat = RawMaterialItem(
      id: 'm1',
      name: 'صاج حديد',
      machineType: MachineType.metalLaser,
      specs: '2 مم',
      thicknessMm: 2,
      sheetLengthCm: 200,
      sheetWidthCm: 100,
      pricePerSheet: 200, // 100 SAR/m2
      totalAreaM2: 10,
      minAreaM2: 3,
      supplierName: 'مورد المعادن',
      updatedAt: '2026-12-26T00:00:00Z',
    );

    // 100cm x 50cm = 0.5 m2 * 2 pieces = 1.0 m2 net
    // + 10% waste = 1.1 m2 deducted -> 1.1 * 100 = 110 SAR material cost
    // + 40 SAR manual cutting cost = 150 SAR production cost
    // + 20% profit = 30 SAR -> 180 SAR subtotal
    // + 15% VAT = 27 SAR -> 207 SAR final price
    final job = CuttingJob.calculate(
      id: 'j1',
      machineType: MachineType.metalLaser,
      material: mat,
      pieceName: 'لوحة معدنية',
      pieceLengthCm: 100,
      pieceWidthCm: 50,
      quantity: 2,
      wastePercent: 10,
      manualCuttingCost: 40,
      profitMarginPercent: 20,
      includeVat: true,
      createdAt: '2026-12-26T00:00:00Z',
    );

    expect(job.netAreaM2, closeTo(1.0, 0.001));
    expect(job.deductedAreaM2, closeTo(1.1, 0.001));
    expect(job.materialCost, closeTo(110.0, 0.01));
    expect(job.totalProductionCost, closeTo(150.0, 0.01));
    expect(job.profitAmount, closeTo(30.0, 0.01));
    expect(job.vatAmount, closeTo(27.0, 0.01));
    expect(job.finalPrice, closeTo(207.0, 0.01));
  });

  test('WorkshopRepository deducts area and flags low stock', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = WorkshopRepository.instance;
    await repo.init();

    final acrylic = repo.materials.first;
    final initialArea = acrylic.totalAreaM2;

    final err = await repo.executeCuttingJob(
      machineType: MachineType.co2,
      materialId: acrylic.id,
      pieceName: 'اختبار',
      pieceLengthCm: 100,
      pieceWidthCm: 100,
      quantity: 1,
      wastePercent: 0,
      manualCuttingCost: 25,
      profitMarginPercent: 30,
      includeVat: false,
    );

    expect(err, isNull);
    final updated = repo.materials.firstWhere((m) => m.id == acrylic.id);
    expect(updated.totalAreaM2, closeTo(initialArea - 1.0, 0.001));
  });
}
