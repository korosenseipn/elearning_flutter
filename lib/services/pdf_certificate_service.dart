import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfCertificateService {
  /// 🎓 Générer et télécharger un certificat PDF
  static Future<void> generateAndDownload({
    required BuildContext context,
    required String userEmail,
    required String courseTitle,
    required DateTime issuedAt,
  }) async {
    final pdf = pw.Document();

    // 🖼️ Charger le logo (optionnel)
    pw.ImageProvider? logo;
    try {
      final bytes = await rootBundle.load('assets/images/logo.png');
      logo = pw.MemoryImage(bytes.buffer.asUint8List());
    } catch (_) {
      logo = null;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(40),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                width: 4,
                color: PdfColor.fromHex('#1E3A8A'),
              ),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logo != null) pw.Image(logo, height: 80),
                if (logo != null) pw.SizedBox(height: 20),

                pw.Text(
                  "CERTIFICAT DE RÉUSSITE",
                  style: pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#1E3A8A'),
                  ),
                ),

                pw.SizedBox(height: 30),

                pw.Text(
                  "Ce certificat est décerné à",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.SizedBox(height: 10),

                pw.Text(
                  userEmail,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 30),

                pw.Text(
                  "Pour avoir complété avec succès le cours :",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.SizedBox(height: 12),

                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#E0E7FF'),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    courseTitle,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                pw.SizedBox(height: 40),

                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Date",
                            style: const pw.TextStyle(fontSize: 14)),
                        pw.Text(
                          "${issuedAt.day}/${issuedAt.month}/${issuedAt.year}",
                          style: const pw.TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Signature",
                            style: const pw.TextStyle(fontSize: 14)),
                        pw.SizedBox(height: 20),
                        pw.Container(
                          width: 140,
                          height: 1,
                          color: PdfColors.black,
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 30),

                pw.Text(
                  "Plateforme E-Learning",
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
    );
  }
}
