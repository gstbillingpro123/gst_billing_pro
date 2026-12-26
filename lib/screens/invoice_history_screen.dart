import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/invoice_model.dart';
import '../services/auth_subscription_service.dart';
import '../utils/pdf_invoice_generator.dart';
import '../widgets/empty_state_widget.dart';

class InvoiceHistoryScreen extends StatefulWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  State<InvoiceHistoryScreen> createState() => _InvoiceHistoryScreenState();
}

class _InvoiceHistoryScreenState extends State<InvoiceHistoryScreen> {
  List<InvoiceModel> _invoices = [];
  bool _isLoading = true;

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
      _isLoading = false;
    });
  }

  Future<void> _openPdf(InvoiceModel invoice) async {
    final isPro = await AuthSubscriptionService.isProActive();
    final bizProfile = await AuthSubscriptionService.getBusinessProfile();
    await PdfInvoiceGenerator.generateAndPreview(
      invoice: invoice,
      bizProfile: bizProfile,
      isProUser: isPro,
    );
  }

  Future<void> _deleteInvoice(int id) async {
    await DBHelper.instance.deleteInvoice(id);
    _loadInvoices();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_invoices.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.receipt_long_rounded,
        title: 'No Invoices Found',
        subtitle: 'All your generated GST invoices will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInvoices,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _invoices.length,
        itemBuilder: (context, index) {
          final inv = _invoices[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withOpacity(0.12),
                child: const Icon(Icons.picture_as_pdf,
                    color: AppTheme.primaryColor),
              ),
              title: Text(
                inv.customerName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${inv.invoiceNumber} • ${inv.date}\nGST: ${AppConstants.currencySymbol}${inv.totalTax.toStringAsFixed(2)}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${AppConstants.currencySymbol}${inv.grandTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.green,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_rounded,
                        color: AppTheme.primaryColor),
                    onPressed: () => _openPdf(inv),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteInvoice(inv.id!),
                  ),
                ],
              ),
              onTap: () => _openPdf(inv),
            ),
          );
        },
      ),
    );
  }
}
