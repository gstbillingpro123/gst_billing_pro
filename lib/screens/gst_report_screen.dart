import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/invoice_model.dart';
import '../services/auth_subscription_service.dart';
import 'subscription_plan_screen.dart';

class GstReportScreen extends StatefulWidget {
  const GstReportScreen({super.key});

  @override
  State<GstReportScreen> createState() => _GstReportScreenState();
}

class _GstReportScreenState extends State<GstReportScreen> {
  List<InvoiceModel> _allInvoices = [];
  bool _isPro = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    final invoices = await DBHelper.instance.getAllInvoices();
    final pro = await AuthSubscriptionService.isProActive();
    if (!mounted) return;
    setState(() {
      _allInvoices = invoices;
      _isPro = pro;
      _isLoading = false;
    });
  }

  double get _totalTaxable =>
      _allInvoices.fold(0.0, (sum, inv) => sum + inv.subtotal);

  double get _totalIgst => _allInvoices
      .where((inv) => inv.isInterState)
      .fold(0.0, (sum, inv) => sum + inv.totalTax);

  double get _totalCgst => _allInvoices
      .where((inv) => !inv.isInterState)
      .fold(0.0, (sum, inv) => sum + (inv.totalTax / 2));

  double get _totalSgst => _totalCgst;

  double get _totalInvoiceValue =>
      _allInvoices.fold(0.0, (sum, inv) => sum + inv.grandTotal);

  Future<void> _exportGstr1Pdf() async {
    if (!_isPro) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.workspace_premium, color: Colors.amber),
              SizedBox(width: 8),
              Text('Pro Feature'),
            ],
          ),
          content: const Text(
            'Exporting GSTR-1 Tax Summary PDF for your CA is available exclusively on Pro Monthly & Yearly plans.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionPlanScreen(),
                  ),
                );
                _loadReportData();
              },
              child: const Text('Upgrade to Pro'),
            ),
          ],
        ),
      );
      return;
    }

    if (_allInvoices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No invoices available to export.')),
      );
      return;
    }

    final biz = await AuthSubscriptionService.getBusinessProfile();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(14),
                color: PdfColors.indigo900,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'GSTR-1 SALES & TAX SUMMARY',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          '${biz['bizName']} | GSTIN: ${biz['gstin']?.isNotEmpty == true ? biz['gstin'] : 'N/A'}',
                          style: const pw.TextStyle(
                              color: PdfColors.amber200, fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Text(
                      'Total Bills: ${_allInvoices.length}',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // Summary Table
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.teal800),
                headers: [
                  'Taxable Value',
                  'CGST',
                  'SGST',
                  'IGST',
                  'Total Invoice Value'
                ],
                data: [
                  [
                    'Rs. ${_totalTaxable.toStringAsFixed(2)}',
                    'Rs. ${_totalCgst.toStringAsFixed(2)}',
                    'Rs. ${_totalSgst.toStringAsFixed(2)}',
                    'Rs. ${_totalIgst.toStringAsFixed(2)}',
                    'Rs. ${_totalInvoiceValue.toStringAsFixed(2)}',
                  ]
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Invoice-wise GST Register:',
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
              ),
              pw.SizedBox(height: 8),

              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                    fontSize: 9),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.indigo800),
                cellStyle: const pw.TextStyle(fontSize: 9),
                headers: [
                  'Date',
                  'Inv No.',
                  'Customer',
                  'GSTIN',
                  'Taxable',
                  'GST',
                  'Total'
                ],
                data: _allInvoices
                    .map((inv) => [
                          inv.date,
                          inv.invoiceNumber,
                          inv.customerName,
                          inv.customerGstin?.isNotEmpty == true
                              ? inv.customerGstin!
                              : 'B2C',
                          inv.subtotal.toStringAsFixed(2),
                          inv.totalTax.toStringAsFixed(2),
                          inv.grandTotal.toStringAsFixed(2),
                        ])
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'GSTR1_Tax_Report.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GST Tax Report (GSTR-1)')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Outward Taxable Supplies',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppConstants.currencySymbol}${_totalTaxable.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _miniTaxCol('CGST', _totalCgst),
                          _miniTaxCol('SGST', _totalSgst),
                          _miniTaxCol('IGST', _totalIgst),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _rowTile('Total Invoices Generated',
                            '${_allInvoices.length}'),
                        const Divider(),
                        _rowTile('Total GST Liability',
                            '${AppConstants.currencySymbol}${(_totalCgst + _totalSgst + _totalIgst).toStringAsFixed(2)}'),
                        const Divider(),
                        _rowTile('Grand Gross Turnover',
                            '${AppConstants.currencySymbol}${_totalInvoiceValue.toStringAsFixed(2)}',
                            isBold: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isPro ? AppTheme.accentTeal : Colors.amber.shade800,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _exportGstr1Pdf,
                  icon: Icon(_isPro ? Icons.picture_as_pdf : Icons.lock_rounded),
                  label: Text(
                    _isPro
                        ? 'Download GSTR-1 CA Report (PDF)'
                        : 'Unlock GSTR-1 PDF Export (Pro)',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _miniTaxCol(String label, double val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        Text(
          '${AppConstants.currencySymbol}${val.toStringAsFixed(2)}',
          style: const TextStyle(
              color: Colors.amberAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14),
        ),
      ],
    );
  }

  Widget _rowTile(String title, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(val,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isBold ? 16 : 14,
                  color: isBold ? AppTheme.primaryColor : null)),
        ],
      ),
    );
  }
}
