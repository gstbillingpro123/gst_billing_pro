import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/invoice_model.dart';
import '../services/auth_subscription_service.dart';
import '../utils/pdf_invoice_generator.dart';
import 'subscription_plan_screen.dart';

class InvoiceHistoryScreen extends StatefulWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  State<InvoiceHistoryScreen> createState() => _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends State<InvoiceHistoryScreen> {
  List<InvoiceModel> _invoices = [];
  List<InvoiceModel> _filtered = [];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    final list = await DBHelper.instance.getAllInvoices();
    if (!mounted) return;
    setState(() {
      _invoices = list;
      _filtered = list;
    });
  }

  void _filterSearch(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filtered = _invoices
          .where((inv) =>
              inv.customerName.toLowerCase().contains(q) ||
              inv.invoiceNumber.toLowerCase().contains(q))
          .toList();
    });
  }

  Future<void> _openPdf(InvoiceModel inv) async {
    final biz = await AuthSubscriptionService.getBusinessProfile();
    final isPro = await AuthSubscriptionService.isProActive();
    await PdfInvoiceGenerator.generateAndPreview(
      invoice: inv,
      bizProfile: biz,
      isProUser: isPro,
    );
  }

  Future<void> _shareOnWhatsApp(InvoiceModel inv) async {
    final isPro = await AuthSubscriptionService.isProActive();
    if (!isPro) {
      if (!mounted) return;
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
            'One-click WhatsApp Bill & UPI Payment Link sharing is available on Pro Monthly & Yearly plans.',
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
                      builder: (_) => const SubscriptionPlanScreen()),
                );
              },
              child: const Text('Upgrade to Pro'),
            ),
          ],
        ),
      );
      return;
    }

    final biz = await AuthSubscriptionService.getBusinessProfile();
    final bizName = biz['bizName'] ?? 'Our Store';
    final upiId = biz['upiId'] ?? '';

    final String msg = '''
*TAX INVOICE - $bizName*
--------------------------------
*Invoice No:* ${inv.invoiceNumber}
*Date:* ${inv.date}
*Customer:* ${inv.customerName}
*Taxable Value:* ₹${inv.subtotal.toStringAsFixed(2)}
*Total GST:* ₹${inv.totalTax.toStringAsFixed(2)}
*Grand Total:* *₹${inv.grandTotal.toStringAsFixed(2)}*
--------------------------------
${upiId.isNotEmpty ? 'Pay via UPI: $upiId\n' : ''}Thank you for your business!
''';

    await Share.share(msg, subject: 'GST Invoice ${inv.invoiceNumber}');
  }

  Future<void> _deleteInvoice(int id) async {
    await DBHelper.instance.deleteInvoice(id);
    _loadInvoices();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _filterSearch,
            decoration: InputDecoration(
              hintText: 'Search by customer or invoice #...',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: _filtered.isEmpty
              ? const Center(child: Text('No GST invoices found.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 80),
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final inv = _filtered[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryColor.withOpacity(0.1),
                          child: const Icon(Icons.picture_as_pdf,
                              color: AppTheme.primaryColor),
                        ),
                        title: Text(inv.customerName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${inv.invoiceNumber} • ${inv.date}\nTotal: ${AppConstants.currencySymbol}${inv.grandTotal.toStringAsFixed(2)}'),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Share Bill',
                              icon: const Icon(Icons.share_rounded,
                                  color: Colors.green),
                              onPressed: () => _shareOnWhatsApp(inv),
                            ),
                            IconButton(
                              tooltip: 'View PDF',
                              icon: const Icon(Icons.print_rounded,
                                  color: AppTheme.primaryColor),
                              onPressed: () => _openPdf(inv),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => _deleteInvoice(inv.id!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
