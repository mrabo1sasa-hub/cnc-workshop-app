import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/workshop_models.dart';
import 'formatters.dart';

class PdfExporter {
  static Future<pw.ThemeData> _loadTheme() async {
    final regularData = await rootBundle.load('assets/fonts/DejaVuSans.ttf');
    final boldData = await rootBundle.load('assets/fonts/DejaVuSans-Bold.ttf');
    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    return pw.ThemeData.withFont(base: regular, bold: bold);
  }

  static Future<void> printOrSaveJobPdf(CuttingJob job, bool isAr) async {
    final theme = await _loadTheme();
    final pdf = pw.Document(theme: theme);
    final dir = isAr ? pw.TextDirection.rtl : pw.TextDirection.ltr;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: dir,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#0F766E'),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'MrMoustafa',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    isAr ? 'فاتورة / أمر قص' : 'Cutting Invoice',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            _pdfRow(
              isAr ? 'التاريخ:' : 'Date:',
              formatDateShort(job.createdAt),
              dir,
            ),
            _pdfRow(
              isAr ? 'الماكينة:' : 'Machine:',
              job.machineType.title(isAr),
              dir,
            ),
            _pdfRow(
              isAr ? 'الخامة:' : 'Material:',
              job.materialName,
              dir,
            ),
            _pdfRow(
              isAr ? 'اسم القطعة:' : 'Piece Name:',
              job.pieceName,
              dir,
            ),
            _pdfRow(
              isAr ? 'المقاس والكمية:' : 'Dimensions & Qty:',
              '${formatNum(job.pieceLengthCm)} x ${formatNum(job.pieceWidthCm)} cm  (x${job.quantity})',
              dir,
            ),
            _pdfRow(
              isAr ? 'الوقت المستغرق:' : 'Cutting Time:',
              '${formatNum(job.cuttingTimeMinutes)} ${isAr ? 'دقيقة' : 'min'}',
              dir,
            ),
            _pdfRow(
              isAr ? 'نسبة الهالك:' : 'Waste %:',
              '${formatNum(job.wastePercent)}%',
              dir,
            ),
            _pdfRow(
              isAr ? 'المساحة المخصومة من المخزن:' : 'Deducted Area:',
              formatArea(job.deductedAreaM2, isAr: isAr),
              dir,
            ),
            pw.Divider(height: 24),
            _pdfRow(
              isAr ? 'تكلفة الخامة:' : 'Material Cost:',
              formatSar(job.materialCost, isAr: isAr),
              dir,
            ),
            _pdfRow(
              isAr ? 'تكلفة القص:' : 'Cutting Cost:',
              formatSar(job.manualCuttingCost, isAr: isAr),
              dir,
            ),
            _pdfRow(
              isAr ? 'إجمالي تكلفة الإنتاج:' : 'Total Production Cost:',
              formatSar(job.totalProductionCost, isAr: isAr),
              dir,
            ),
            _pdfRow(
              isAr
                  ? 'الربح (${formatNum(job.profitMarginPercent)}%):'
                  : 'Profit (${formatNum(job.profitMarginPercent)}%):',
              formatSar(job.profitAmount, isAr: isAr),
              dir,
            ),
            if (job.includeVat)
              _pdfRow(
                isAr ? 'ضريبة القيمة المضافة (15%):' : 'VAT (15%):',
                formatSar(job.vatAmount, isAr: isAr),
                dir,
              ),
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#F0FDFA'),
                border: pw.Border.all(color: PdfColor.fromHex('#0F766E')),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    isAr ? 'السعر النهائي للعميل' : 'Final Customer Price',
                    style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    formatSar(job.finalPrice, isAr: isAr),
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F766E'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'MrMoustafa_${job.pieceName}.pdf',
    );
  }

  static Future<void> printFullReportPdf(
    List<CuttingJob> jobs,
    List<RawMaterialItem> materials,
    bool isAr,
  ) async {
    final theme = await _loadTheme();
    final pdf = pw.Document(theme: theme);
    final dir = isAr ? pw.TextDirection.rtl : pw.TextDirection.ltr;

    final totalSales = jobs.fold<double>(0, (s, j) => s + j.finalPrice);
    final totalProfit = jobs.fold<double>(0, (s, j) => s + j.profitAmount);
    final totalStockVal =
        materials.fold<double>(0, (s, m) => s + m.totalStockValue);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: dir,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => [
          pw.Text(
            isAr
                ? 'MrMoustafa - التقرير الشامل للورشة والمخزون'
                : 'MrMoustafa - Workshop & Inventory Report',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          _pdfRow(isAr ? 'إجمالي المبيعات:' : 'Total Sales:',
              formatSar(totalSales, isAr: isAr), dir),
          _pdfRow(isAr ? 'إجمالي الأرباح:' : 'Total Profit:',
              formatSar(totalProfit, isAr: isAr), dir),
          _pdfRow(isAr ? 'قيمة المخزون الحالي:' : 'Current Inventory Value:',
              formatSar(totalStockVal, isAr: isAr), dir),
          pw.SizedBox(height: 16),
          pw.Text(
            isAr ? 'عمليات القص (${jobs.length}):' : 'Cutting Jobs (${jobs.length}):',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          ...jobs.map((j) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${j.pieceName} (${j.machineType.title(isAr)}) - ${formatNum(j.cuttingTimeMinutes)} ${isAr ? 'د' : 'm'}',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                    ),
                    pw.Text(
                      formatSar(j.finalPrice, isAr: isAr),
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              )),
          pw.SizedBox(height: 16),
          pw.Text(
            isAr ? 'حالة المخزون (${materials.length}):' : 'Inventory Status (${materials.length}):',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          ...materials.map((m) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 4),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${m.name} (${formatNum(m.thicknessMm)} mm)',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                    ),
                    pw.Text(
                      formatArea(m.totalAreaM2, isAr: isAr),
                      style: pw.TextStyle(
                          fontSize: 11, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'MrMoustafa_Report.pdf',
    );
  }

  static pw.Widget _pdfRow(
      String label, String value, pw.TextDirection dir) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              textDirection: dir,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.Text(value,
              textDirection: dir,
              style:
                  pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
