import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../services/auth_subscription_service.dart';
import 'dashboard_tab.dart';
import 'manage_products_screen.dart';
import 'manage_customers_screen.dart';
import 'invoice_history_screen.dart';
import 'settings_screen.dart';
import 'create_invoice_screen.dart';
import 'subscription_plan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isPro = false;

  @override
  void initState() {
    super.initState();
    _checkProStatus();
  }

  Future<void> _checkProStatus() async {
    final pro = await AuthSubscriptionService.isProActive();
    if (!mounted) return;
    setState(() => _isPro = pro);
  }

  void _onTabChanged(int index) {
    setState(() => _selectedIndex = index);
    _checkProStatus();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardTab(onRefreshPlan: _checkProStatus),
      const InvoiceHistoryScreen(),
      const ManageProductsScreen(),
      const ManageCustomersScreen(),
      SettingsScreen(onPlanUpdated: _checkProStatus),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppConstants.appName),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _isPro ? Colors.amber : Colors.white24,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _isPro ? 'PRO' : 'FREE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _isPro ? Colors.black : Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (!_isPro)
            IconButton(
              tooltip: 'Upgrade to Pro',
              icon: const Icon(Icons.workspace_premium, color: Colors.amber),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionPlanScreen(),
                  ),
                );
                _checkProStatus();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: pages[_selectedIndex]),

          // Free Plan Ad Banner (Removed automatically when Pro is active)
          if (!_isPro)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              color: Colors.amber.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Ad: Remove watermark & ads with Pro Plan!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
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
                      _checkProStatus();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Go Pro',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.secondaryColor,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
          );
          setState(() {});
        },
        icon: const Icon(Icons.add_circle_outline),
        label: const Text(
          'New GST Bill',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Invoices',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Items',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clients',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
