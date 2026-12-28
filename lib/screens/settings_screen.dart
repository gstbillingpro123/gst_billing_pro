import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../database/db_helper.dart';
import '../main.dart';
import '../services/auth_subscription_service.dart';
import 'login_screen.dart';
import 'privacy_policy_screen.dart';
import 'subscription_plan_screen.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onPlanUpdated;
  const SettingsScreen({super.key, required this.onPlanUpdated});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _bizNameCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  String _selectedState = 'Assam (18)';
  String _currentPlan = 'Free Plan';
  bool _isPro = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await AuthSubscriptionService.getBusinessProfile();
    final plan = await AuthSubscriptionService.getActivePlanName();
    final pro = await AuthSubscriptionService.isProActive();
    if (!mounted) return;
    setState(() {
      _bizNameCtrl.text = profile['bizName'] ?? '';
      _gstinCtrl.text = profile['gstin'] ?? '';
      _addressCtrl.text = profile['address'] ?? '';
      _phoneCtrl.text = profile['phone'] ?? '';
      _upiCtrl.text = profile['upiId'] ?? '';
      _selectedState = profile['state'] ?? 'Assam (18)';
      _currentPlan = plan;
      _isPro = pro;
    });
  }

  Future<void> _saveProfile() async {
    await AuthSubscriptionService.saveBusinessProfile(
      bizName: _bizNameCtrl.text.trim().isEmpty
          ? 'My Enterprise'
          : _bizNameCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim(),
      state: _selectedState,
      address: _addressCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      upiId: _upiCtrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Business profile & UPI QR settings saved!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _exportBusinessBackup() async {
    if (!_isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionPlanScreen()),
      );
      widget.onPlanUpdated();
      _loadProfile();
      return;
    }

    final invoices = await DBHelper.instance.getAllInvoices();
    final products = await DBHelper.instance.getAllProducts();
    final customers = await DBHelper.instance.getAllCustomers();
    final biz = await AuthSubscriptionService.getBusinessProfile();

    final backupMap = {
      'app': AppConstants.appName,
      'exportedAt': DateTime.now().toIso8601String(),
      'business': biz,
      'totalInvoices': invoices.length,
      'totalProducts': products.length,
      'totalCustomers': customers.length,
      'invoices': invoices
          .map((e) => {
                'number': e.invoiceNumber,
                'date': e.date,
                'customer': e.customerName,
                'subtotal': e.subtotal,
                'tax': e.totalTax,
                'grandTotal': e.grandTotal,
              })
          .toList(),
    };

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/GST_Billing_Pro_Backup.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(backupMap));

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'GST Billing Pro Full Business Backup File',
    );
  }

  @override
  void dispose() {
    _bizNameCtrl.dispose();
    _gstinCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppTheme.primaryColor,
          child: ListTile(
            leading: const Icon(Icons.workspace_premium,
                color: Colors.amber, size: 36),
            title: Text(
              _currentPlan,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Tap to manage or upgrade your plan',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: Colors.white, size: 16),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SubscriptionPlanScreen()),
              );
              widget.onPlanUpdated();
              _loadProfile();
            },
          ),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Business Details (Shown on Bill)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bizNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Company / Shop Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _gstinCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Your GSTIN Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _upiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'UPI ID for Bill QR Code (Pro Feature)',
                    hintText: 'e.g. yourshop@okaxis',
                    prefixIcon: Icon(Icons.qr_code_2),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: AppConstants.indianStates.contains(_selectedState)
                      ? _selectedState
                      : AppConstants.indianStates.first,
                  decoration: const InputDecoration(
                    labelText: 'Home State',
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.indianStates
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedState = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Business Phone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Business Address',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    child: const Text('Save Business Profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Pro Data Backup Card
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cloud_upload_outlined,
                    color: AppTheme.accentTeal),
                title: const Text('Backup Business Data (Drive / Share)'),
                subtitle: Text(_isPro
                    ? 'Export all bills & tax records safely'
                    : 'Pro Feature • Tap to unlock backup'),
                trailing: Icon(_isPro ? Icons.share : Icons.lock, size: 18),
                onTap: _exportBusinessBackup,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                value: isDark,
                onChanged: (val) {
                  GstBillingApp.of(context)?.toggleTheme(val);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy & Terms'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen()),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  await AuthSubscriptionService.logout();
                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}
