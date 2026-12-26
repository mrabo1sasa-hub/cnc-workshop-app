class AppStrings {
  final bool isAr;
  const AppStrings(this.isAr);

  String tr(String ar, String en) => isAr ? ar : en;

  String get appTitle => 'MrMoustafa';

  // Navigation
  String get navMachines => tr('الماكينات والقص', 'Machines & Cut');
  String get navInventory => tr('المخزون', 'Inventory');
  String get navReports => tr('السجل والتقارير', 'History & PDF');

  // Machines
  String get machinesHeader => tr('ماكينات الورشة', 'Workshop Machines');
  String get startCutting => tr('بدء عملية قص جديدة', 'New Cutting Job');
  String get noMaterialsForMachine => tr(
      'لا توجد خامات مضافة لهذه الماكينة. أضف خامة من المخزون أولاً.',
      'No materials added for this machine yet. Add one in Inventory first.');

  // Cutting Form (no pre-filled values)
  String get selectMaterial => tr('اختر الخامة من المخزن', 'Select Material');
  String get pieceName => tr('اسم القطعة / الطلب', 'Piece / Order Name');
  String get lengthCm => tr('الطول (سم)', 'Length (cm)');
  String get widthCm => tr('العرض (سم)', 'Width (cm)');
  String get quantity => tr('الكمية', 'Quantity');
  String get cuttingTimeMin => tr('الوقت (دقيقة)', 'Time (min)');
  String get manualCuttingCost => tr('تكلفة القص (ر.س)', 'Cutting Cost (SAR)');
  String get wastePercent => tr('نسبة الهالك (%)', 'Waste (%)');
  String get profitMargin => tr('هامش الربح (%)', 'Profit Margin (%)');
  String get includeVat => tr('شامل ضريبة القيمة المضافة (15%)', 'Include 15% VAT');
  String get executeAndPrint => tr('تنفيذ وخصم من المخزون', 'Execute & Deduct Stock');
  String get available => tr('المتاح', 'Available');
  String get insufficientStock => tr('المساحة المتوفرة غير كافية!', 'Insufficient stock area!');

  // Cost Summary
  String get netArea => tr('المساحة الصافية', 'Net Area');
  String get deductedArea => tr('المساحة المخصومة (شامل الهالك)', 'Deducted Area (incl. waste)');
  String get materialCost => tr('تكلفة الخامة', 'Material Cost');
  String get cuttingCost => tr('تكلفة القص', 'Cutting Cost');
  String get totalCost => tr('إجمالي التكلفة', 'Total Cost');
  String get profit => tr('الربح', 'Profit');
  String get vat15 => tr('ضريبة 15%', 'VAT 15%');
  String get finalPrice => tr('السعر النهائي للعميل', 'Final Customer Price');

  // Inventory
  String get addNewMaterial => tr('استلام خامة من المورد', 'Receive Material');
  String get restock => tr('توريد شحنة', 'Restock');
  String get materialName => tr('اسم الخامة', 'Material Name');
  String get machineType => tr('الماكينة المخصصة', 'Target Machine');
  String get specs => tr('المواصفات / اللون', 'Specs / Color');
  String get thicknessMm => tr('السماكة (مم)', 'Thickness (mm)');
  String get sheetLengthCm => tr('طول اللوح (سم)', 'Sheet Length (cm)');
  String get sheetWidthCm => tr('عرض اللوح (سم)', 'Sheet Width (cm)');
  String get sheetsCount => tr('عدد الألواح', 'Sheets Count');
  String get pricePerSheet => tr('سعر اللوح (ر.س)', 'Price / Sheet (SAR)');
  String get supplierName => tr('اسم المورد', 'Supplier Name');
  String get minAlertArea => tr('حد التنبيه (م²)', 'Min Alert (m²)');
  String get saveToInventory => tr('حفظ في المخزن', 'Save to Inventory');
  String get emptyInventory => tr(
      'المخزن فارغ حالياً.\nاضغط على "استلام خامة من المورد" لإضافة أول خامة بمواصفاتها ومقاساتها.',
      'Inventory is empty.\nTap "Receive Material" to add your first raw material with specs & dimensions.');

  // Status
  String get statusOk => tr('متوفر', 'In Stock');
  String get statusLow => tr('منخفض', 'Low Stock');
  String get statusOut => tr('نفد', 'Out of Stock');

  // Reports & PDF
  String get cuttingHistory => tr('سجل القص', 'Cutting Log');
  String get supplierReceipts => tr('فواتير الموردين', 'Supplier Receipts');
  String get exportPdf => tr('طباعة / PDF', 'Print / PDF');
  String get exportAllPdf => tr('تقرير PDF شامل', 'Full PDF Report');
  String get noJobsYet => tr('لا توجد عمليات قص مسجلة بعد.', 'No cutting jobs recorded yet.');
  String get noReceiptsYet => tr('لا توجد فواتير استلام موردين بعد.', 'No supplier receipts yet.');
}
