import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../services/auth_subscription_service.dart';
import '../services/razorpay_service.dart';
import 'home_screen.dart';

class SubscriptionPlanScreen extends StatefulWidget {
  final bool isFromLogin;
  const SubscriptionPlanScreen({super.key, this.isFromLogin = false});

  @override
  State<SubscriptionPlanScreen> createState() => _SubscriptionPlanScreenState();
}

class _SubscriptionPlanScreenState extends State<SubscriptionPlanScreen> {
  late RazorpayService _razorpayService;
  String _userName = 'Business Owner';
  String _userContact = '';
  String _currentPlan = 'Free Plan';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _razorpayService = RazorpayService(
      onPaymentSuccessCallback: (planType) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🎉 $planType Pro Plan Activated Instantly! Watermark & Ads Removed.',
            ),
            backgroundColor: Colors.green,
          ),
        );
        _goToHome();
      },
      onPaymentErrorCallback: (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment Failed: $error'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  Future<void> _loadUserData() async {
    final info = await AuthSubscriptionService.getUserInfo();
    final plan = await AuthSubscriptionService.getActivePlanName();
    if (!mounted) return;
    setState(() {
      _userName = info['name'] ?? 'Business Owner';
      _userContact = info['contact'] ?? '';
      _currentPlan = plan;
    });
  }

  void _goToHome() {
    if (widget.isFromLogin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Plan'),
        automaticallyImplyLeading: !widget.isFromLogin,
        actions: [
          TextButton.icon(
            onPressed: _goToHome,
            icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            label: const Text(
              'Skip',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      size: 48, color: Colors.amber),
                  const SizedBox(height: 8),
                  const Text(
                    'Upgrade to GST Billing Pro',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Current Plan: $_currentPlan',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 1. FREE PLAN CARD
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'FREE PLAN',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '₹0 / Forever',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _featureRow(Icons.check_circle, 'Up to ${AppConstants.freeInvoiceLimit} GST Invoices', Colors.green),
                    _featureRow(Icons.check_circle, 'Basic CGST / SGST & IGST Calc', Colors.green),
                    _featureRow(Icons.warning_amber_rounded, 'Includes App Watermark on PDF', Colors.orange),
                    _featureRow(Icons.ad_units, 'Banner Ads Displayed', Colors.orange),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _goToHome,
                        child: const Text('Continue with Free Plan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. PRO MONTHLY PLAN CARD (₹199)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppTheme.primaryColor, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PRO MONTHLY',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '₹199 / Month',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _featureRow(Icons.check_circle, 'Unlimited GST Invoices & Customers', Colors.green),
                    _featureRow(Icons.check_circle, 'No Watermark on PDF Bills', Colors.green),
                    _featureRow(Icons.check_circle, '100% Ad-Free Experience', Colors.green),
                    _featureRow(Icons.check_circle, 'Instant Razorpay Activation', Colors.green),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _razorpayService.openCheckout(
                            planType: 'MONTHLY',
                            userName: _userName,
                            userContact: _userContact,
                          );
                        },
                        icon: const Icon(Icons.bolt_rounded),
                        label: const Text(
                          'Buy Monthly Pro - ₹199',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. PRO YEARLY PLAN CARD (₹1199)
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.proGoldGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4))
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PRO YEARLY (BEST VALUE)',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Save ₹1189 every year!',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '₹1199 / Year',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20, color: Colors.white30),
                    _featureRow(Icons.verified, 'All Pro Features for 365 Days', Colors.white),
                    _featureRow(Icons.verified, 'Zero Watermark + Zero Ads', Colors.white),
                    _featureRow(Icons.verified, 'Priority Business Reports & GST Summary', Colors.white),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.deepOrange,
                        ),
                        onPressed: () {
                          _razorpayService.openCheckout(
                            planType: 'YEARLY',
                            userName: _userName,
                            userContact: _userContact,
                          );
                        },
                        icon: const Icon(Icons.star_rounded),
                        label: const Text(
                          'Buy Yearly Pro - ₹1199',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureRow(IconData icon, String text, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: iconColor == Colors.white ? Colors.white : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
