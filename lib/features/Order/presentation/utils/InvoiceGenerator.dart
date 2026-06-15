import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoiceGenerator {
  static Future<void> generateAndPrintInvoice({
    required String trackingId,
    required String orderId,
    required double totalAmount,
  }) async {
    final pdf = pw.Document();

    // Arabic font (downloaded via Google Fonts through printing package)
    final font = await PdfGoogleFonts.cairoRegular();
    final fontBold = await PdfGoogleFonts.cairoBold();

    final now = DateTime.now();
    final dateStr = '${now.year}/${now.month}/${now.day} ${now.hour}:${now.minute}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: font,
          bold: fontBold,
        ),
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('VersoMarket', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('فاتورة ضريبية', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                        pw.Text('التاريخ: $dateStr'),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 40),

                // Order Info
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('رقم الطلب:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text(orderId),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('رقم التتبع:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text(trackingId),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 40),

                // Items (Mock)
                pw.Text('تفاصيل الطلب:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                pw.TableHelper.fromTextArray(
                  context: context,
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.centerRight,
                  data: <List<String>>[
                    ['المنتج', 'الكمية', 'السعر الإجمالي'],
                    ['مشتريات متنوعة', '1', '${totalAmount.toStringAsFixed(2)} \$'],
                  ],
                ),
                pw.SizedBox(height: 20),

                // Total
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      width: 200,
                      child: pw.Column(
                        children: [
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('الإجمالي:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                              pw.Text('${totalAmount.toStringAsFixed(2)} \$', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 60),

                // Footer
                pw.Center(
                  child: pw.Text(
                    'شكراً لتسوقكم من VersoMarket',
                    style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // Print
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Invoice_$orderId',
    );
  }
}
