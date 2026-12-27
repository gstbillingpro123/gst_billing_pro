import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/invoice_model.dart';
import '../services/auth_subscription_service.dart';
import '../widgets/stat_box.dart';
import 'create_invoice_screen.dart';
import 'gst_report_screen.dart';
import 'subscription_plan_screen.dart';

class DashboardTab extends StatefulWidget {
  final VoidCallback onRefreshPlan;
  const DashboardTab({super.key, required this.onRefreshPlan});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  double _totalSales = 0.0;
  double _totalGstCollected = 0.0;
  int _invoiceCount = 0;
  int _customerCount = 0;
  String _bizName = 'My Enterprise';
  String _planName = 'Free Plan';
  bool _isPro = false;
  List<InvoiceModel> _recentInvoices = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final invoices = await DBHelper.instance.getAllInvoices();
    final customers = await DBHelper.instance.getAllCustomers();
    final biz = await AuthSubscriptionService.getBusinessProfile();
    final pro = await AuthSubscriptionService.isProActive();
    final plan = await AuthSubscriptionService.getActivePlanName();

    double sales = 0;
    double gst = 0;
    for (var inv in invoices) {
      sales += inv.grandTotal;
      gst += inv.totalTax;
    }

    if (!mounted) return;
    setState(() {
      _totalSales = sales;
      _totalGstCollected = gst;
      _invoiceCount = invoices.length;
      _customerCount = customers.length;
      _bizName = biz['bizName'] ?? 'My Enterprise';
      _isPro = pro;
      _planName = plan;
      _recentInvoices = invoices.take(5).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _bizName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SubscriptionPlanScreen(),
                          ),
                        );
                        widget.onRefreshPlan();
                        _loadDashboardData();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _isPro ? Colors.amber : Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _planName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _isPro ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Total GST Revenue',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  '${AppConstants.currencySymbol}${_totalSales.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // GSTR-1 CA Report Quick Banner
          Card(
            color: AppTheme.accentTeal.withOpacity(0.1),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: AppTheme.accentTeal.withOpacity(0.4)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.accentTeal,
                child: Icon(Icons.analytics_rounded, color: Colors.white),
              ),
              title: const Text(
                'GSTR-1 Tax Summary Report',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: const Text(
                'View CGST/SGST/IGST & Export CA PDF',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GstReportScreen()),
                );
                _loadDashboardData();
              },
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              StatBox(
                title: 'Total Invoices',
                value: '$_invoiceCount',
                icon: Icons.receipt_rounded,
                color: const Color(0xFF4F46E5),
              ),
              StatBox(
                title: 'Total GST Tax',
                value:
                    '${AppConstants.currencySymbol}${_totalGstCollected.toStringAsFixed(0)}',
                icon: Icons.account_balance_rounded,
                color: const Color(0xFF0D9488),
              ),
              StatBox(
                title: 'Total Clients',
                value: '$_customerCount',
                icon: Icons.groups_rounded,
                color: const Color(0xFFEC4899),
              ),
              StatBox(
                title: 'Free Quota Left',
                value: _isPro
                    ? 'Unlimited'
                    : '${(AppConstants.freeInvoiceLimit - _invoiceCount).clamp(0, AppConstants.freeInvoiceLimit)}',
                icon: Icons.bolt_rounded,
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Invoices',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreateInvoiceScreen()),
                  );
                  _loadDashboardData();
                },
                icon: const Icon(Icons.add),
                label: const Text('Create New'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_recentInvoices.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.description_outlined,
                        size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    const Text(
                      'No GST invoices yet. Tap "+ New GST Bill" to create your first invoice!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._recentInvoices.map(
              (inv) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: const Icon(Icons.receipt,
                        color: AppTheme.primaryColor),
                  ),
                  title: Text(
                    inv.customerName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${inv.invoiceNumber} • ${inv.date}'),
                  trailing: Text(
                    '${AppConstants.currencySymbol}${inv.grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}
