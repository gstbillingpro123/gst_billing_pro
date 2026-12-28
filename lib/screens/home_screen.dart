import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../models/invoice_model.dart';
import '../services/auth_subscription_service.dart';
import '../utils/pdf_invoice_generator.dart';
import 'create_invoice_screen.dart';
import 'gst_report_screen.dart';
import 'manage_customers_screen.dart';
import 'manage_products_screen.dart';
import 'settings_screen.dart';
import 'subscription_plan_screen.dart';

class DashboardTab extends StatefulWidget {
  final VoidCallback onRefreshPlan;
  const DashboardTab({super.key, required this.onRefreshPlan});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  double _totalSales = 0.0;
  double _todaySales = 0.0;
  double _monthSales = 0.0;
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

    final now = DateTime.now();
    final todayStr = DateFormat('dd-MM-yyyy').format(now);
    final monthStr = DateFormat('-MM-yyyy').format(now);

    double sales = 0;
    double today = 0;
    double month = 0;
    double gst = 0;

    for (var inv in invoices) {
      sales += inv.grandTotal;
      gst += inv.totalTax;
      if (inv.date == todayStr) {
        today += inv.grandTotal;
      }
      if (inv.date.endsWith(monthStr)) {
        month += inv.grandTotal;
      }
    }

    if (!mounted) return;
    setState(() {
      _totalSales = sales;
      _todaySales = today;
      _monthSales = month;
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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          // 1. Premium Business Revenue Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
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
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(title: const Text('Business Profile')),
                                body: SettingsScreen(onPlanUpdated: widget.onRefreshPlan),
                              ),
                            ),
                          );
                          _loadDashboardData();
                        },
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                _bizName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.edit_rounded,
                                color: Colors.white70, size: 16),
                          ],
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
                            horizontal: 11, vertical: 5),
                        decoration: BoxDecoration(
                          color: _isPro ? Colors.amber : Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isPro ? Icons.verified : Icons.workspace_premium,
                              size: 14,
                              color: _isPro ? Colors.black : Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _planName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _isPro ? Colors.black : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Total Business Turnover',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '${AppConstants.currencySymbol}${_totalSales.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _heroMiniStat('Today\'s Sales', _todaySales),
                      Container(
                          width: 1, height: 28, color: Colors.white24),
                      _heroMiniStat('This Month', _monthSales),
                      Container(
                          width: 1, height: 28, color: Colors.white24),
                      _heroMiniStat('GST Collected', _totalGstCollected),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Quick Actions Bar (Vyapar / Khatabook Style)
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickActionBtn(
                icon: Icons.post_add_rounded,
                label: 'New Bill',
                color: const Color(0xFF4F46E5),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreateInvoiceScreen()),
                  );
                  _loadDashboardData();
                },
              ),
              _quickActionBtn(
                icon: Icons.inventory_2_rounded,
                label: 'Add Item',
                color: const Color(0xFF0D9488),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Products & Stock')),
                        body: const ManageProductsScreen(),
                      ),
                    ),
                  );
                  _loadDashboardData();
                },
              ),
              _quickActionBtn(
                icon: Icons.person_add_alt_1_rounded,
                label: 'Add Client',
                color: const Color(0xFFEC4899),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Customers / Parties')),
                        body: const ManageCustomersScreen(),
                      ),
                    ),
                  );
                  _loadDashboardData();
                },
              ),
              _quickActionBtn(
                icon: Icons.analytics_rounded,
                label: 'GSTR-1',
                color: const Color(0xFFF59E0B),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GstReportScreen()),
                  );
                  _loadDashboardData();
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 3. Compact Business Summary Strip
          Row(
            children: [
              Expanded(
                child: _compactStatCard(
                  title: 'Total Bills',
                  value: '$_invoiceCount',
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF4F46E5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _compactStatCard(
                  title: 'Total Clients',
                  value: '$_customerCount',
                  icon: Icons.groups_rounded,
                  color: const Color(0xFF0D9488),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _compactStatCard(
                  title: 'Plan Quota',
                  value: _isPro
                      ? 'Unlimited'
                      : '${(AppConstants.freeInvoiceLimit - _invoiceCount).clamp(0, AppConstants.freeInvoiceLimit)} Left',
                  icon: Icons.bolt_rounded,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 4. Recent Invoices Header (No overlapping button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent GST Bills',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              if (_recentInvoices.isNotEmpty)
                const Text(
                  'Tap bill for PDF',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (_recentInvoices.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_rounded,
                        size: 38, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ready to create your first GST Invoice?',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap "+ New GST Bill" below to generate a professional PDF invoice with UPI QR code.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            ..._recentInvoices.map(
              (inv) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  onTap: () async {
                    final biz =
                        await AuthSubscriptionService.getBusinessProfile();
                    final pro = await AuthSubscriptionService.isProActive();
                    await PdfInvoiceGenerator.generateAndPreview(
                      invoice: inv,
                      bizProfile: biz,
                      isProUser: pro,
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: const Icon(Icons.picture_as_pdf_rounded,
                        color: AppTheme.primaryColor, size: 20),
                  ),
                  title: Text(
                    inv.customerName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${inv.invoiceNumber} • ${inv.date}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${AppConstants.currencySymbol}${inv.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.green,
                        ),
                      ),
                      const Text(
                        'View PDF',
                        style: TextStyle(
                            fontSize: 10, color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _heroMiniStat(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 10)),
        const SizedBox(height: 2),
        Text(
          '${AppConstants.currencySymbol}${amount.toStringAsFixed(0)}',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _quickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 19),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
