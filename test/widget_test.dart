import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cnc_workshop_app/models/workshop_models.dart';
import 'package:cnc_workshop_app/data/workshop_repository.dart';

void main() {
  test('Repository starts completely empty with no pre-seeded data', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = WorkshopRepository.instance;
    await repo.init();

    expect(repo.materials, isEmpty);
    expect(repo.jobs, isEmpty);
    expect(repo.receipts, isEmpty);
  });

  test('CuttingJob calculates area, waste, time, manual cost, profit, and VAT',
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
      supplierName: 'مورد',
      updatedAt: '2026-12-26T00:00:00Z',
    );

    final job = CuttingJob.calculate(
      id: 'j1',
      machineType: MachineType.metalLaser,
      material: mat,
      pieceName: 'لوحة',
      pieceLengthCm: 100,
      pieceWidthCm: 50,
      quantity: 2,
      cuttingTimeMinutes: 15,
      wastePercent: 10,
      manualCuttingCost: 40,
      profitMarginPercent: 20,
      includeVat: true,
      createdAt: '2026-12-26T00:00:00Z',
    );

    expect(job.cuttingTimeMinutes, 15);
    expect(job.deductedAreaM2, closeTo(1.1, 0.001));
    expect(job.finalPrice, closeTo(207.0, 0.01));
  });

  test('Add material from supplier, cut piece, and toggle language', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = WorkshopRepository.instance;
    await repo.init();

    await repo.addNewMaterialFromSupplier(
      name: 'أكريليك',
      machineType: MachineType.co2,
      specs: 'شفاف',
      thicknessMm: 3,
      sheetLengthCm: 200,
      sheetWidthCm: 100,
      pricePerSheet: 200,
      sheetsCount: 3,
      minAreaM2: 2,
      supplierName: 'مورد',
    );

    expect(repo.materials.length, 1);
    expect(repo.materials.first.totalAreaM2, closeTo(6.0, 0.001));

    final err = await repo.executeCuttingJob(
      machineType: MachineType.co2,
      materialId: repo.materials.first.id,
      pieceName: 'قطعة',
      pieceLengthCm: 100,
      pieceWidthCm: 100,
      quantity: 1,
      cuttingTimeMinutes: 10,
      wastePercent: 0,
      manualCuttingCost: 25,
      profitMarginPercent: 30,
      includeVat: false,
    );

    expect(err, isNull);
    expect(repo.materials.first.totalAreaM2, closeTo(5.0, 0.001));

    expect(repo.isArabic, true);
    await repo.toggleLanguage();
    expect(repo.isArabic, false);
  });
}
