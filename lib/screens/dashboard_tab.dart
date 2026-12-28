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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 95),
        children: [
          // 1. Vibrant Business Turnover Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF4F46E5),
                  Color(0xFF7C3AED),
                  Color(0xFFEC4899),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withOpacity(0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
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
                                appBar: AppBar(
                                    title: const Text('Business Profile')),
                                body: SettingsScreen(
                                    onPlanUpdated: widget.onRefreshPlan),
                              ),
                            ),
                          );
                          _loadDashboardData();
                        },
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.storefront_rounded,
                                  color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _bizName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.edit_rounded,
                                color: Colors.white70, size: 15),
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
                          color: _isPro ? Colors.amber : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isPro ? Icons.verified : Icons.workspace_premium,
                              size: 14,
                              color:
                                  _isPro ? Colors.black : Colors.deepPurple,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _planName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color:
                                    _isPro ? Colors.black : Colors.deepPurple,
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
                  'Total Business Revenue',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '${AppConstants.currencySymbol}${_totalSales.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 33,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _heroMiniStat("Today's Sale", _todaySales),
                      Container(width: 1, height: 28, color: Colors.white24),
                      _heroMiniStat('This Month', _monthSales),
                      Container(width: 1, height: 28, color: Colors.white24),
                      _heroMiniStat('GST Tax', _totalGstCollected),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Colorful Quick Actions Grid
          const Row(
            children: [
              Icon(Icons.flash_on_rounded, color: Colors.amber, size: 20),
              SizedBox(width: 4),
              Text(
                'Quick Actions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickActionCard(
                icon: Icons.post_add_rounded,
                label: 'New Bill',
                colors: const [Color(0xFF4F46E5), Color(0xFF6366F1)],
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreateInvoiceScreen()),
                  );
                  _loadDashboardData();
                },
              ),
              _quickActionCard(
                icon: Icons.inventory_2_rounded,
                label: 'Add Item',
                colors: const [Color(0xFF0D9488), Color(0xFF14B8A6)],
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
              _quickActionCard(
                icon: Icons.person_add_alt_1_rounded,
                label: 'Add Client',
                colors: const [Color(0xFFDB2777), Color(0xFFF43F5E)],
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar:
                            AppBar(title: const Text('Customers / Parties')),
                        body: const ManageCustomersScreen(),
                      ),
                    ),
                  );
                  _loadDashboardData();
                },
              ),
              _quickActionCard(
                icon: Icons.analytics_rounded,
                label: 'GSTR-1',
                colors: const [Color(0xFFD97706), Color(0xFFF59E0B)],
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

          // 3. Colorful Summary Strip
          Row(
            children: [
              Expanded(
                child: _colorfulStatBox(
                  title: 'Total Bills',
                  value: '$_invoiceCount',
                  icon: Icons.receipt_long_rounded,
                  accentColor: const Color(0xFF4F46E5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _colorfulStatBox(
                  title: 'Clients',
                  value: '$_customerCount',
                  icon: Icons.groups_rounded,
                  accentColor: const Color(0xFF0D9488),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _colorfulStatBox(
                  title: 'Quota Left',
                  value: _isPro
                      ? 'Unlimited'
                      : '${(AppConstants.freeInvoiceLimit - _invoiceCount).clamp(0, AppConstants.freeInvoiceLimit)} Bills',
                  icon: Icons.bolt_rounded,
                  accentColor: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 4. Pro Upgrade Promo Banner (For Free Users)
          if (!_isPro)
            InkWell(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SubscriptionPlanScreen()),
                );
                widget.onRefreshPlan();
                _loadDashboardData();
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppTheme.proGoldGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.workspace_premium,
                          color: Colors.deepOrange),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upgrade to GST Pro @ ₹199',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Unlimited Bills • UPI QR • WhatsApp Share • Backup',
                            style:
                                TextStyle(fontSize: 11, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),

          // 5. Recent GST Bills Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent GST Bills',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              if (_recentInvoices.isNotEmpty)
                const Text(
                  'Tap for PDF',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 10),

          if (_recentInvoices.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppTheme.primaryColor.withOpacity(0.2), width: 1.5),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_rounded,
                        size: 34, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Create Your First GST Invoice',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap "+ New GST Bill" below to generate a sleek PDF bill with automatic CGST/SGST & UPI QR.',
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
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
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
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded,
                        color: AppTheme.primaryColor, size: 22),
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
                        'View PDF →',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor),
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

  Widget _quickActionCard({
    required IconData icon,
    required String label,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorfulStatBox({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: accentColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: accentColor),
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
