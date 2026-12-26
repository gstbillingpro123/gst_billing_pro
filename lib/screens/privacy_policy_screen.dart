import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy & Terms')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Data Safety, Privacy Policy & Subscription Terms',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _policySection(
            '1. Local Data Storage & Privacy',
            'Your invoices, customer details, GSTIN numbers, and product records are stored securely on your local device using an encrypted SQLite database. We do not sell or share your business data with third parties.',
          ),
          _policySection(
            '2. Account Login Information',
            'Basic account details (Name, Email, or Mobile Number) are used solely to personalize your business profile and manage your active subscription plan.',
          ),
          _policySection(
            '3. Payments & Subscriptions (Razorpay)',
            'Pro Monthly (₹199) and Pro Yearly (₹1199) payments are processed securely through Razorpay Payment Gateway. We do not store your card, UPI, or banking credentials on our servers.',
          ),
          _policySection(
            '4. Free Plan & Watermark Policy',
            'Free plan users can create up to ${AppConstants.freeInvoiceLimit} GST invoices with a standard app watermark and banner ads. Upgrading to Pro removes all watermarks and ads immediately.',
          ),
          _policySection(
            '5. Compliance & Support',
            'This application assists businesses in generating GST-compliant tax invoices (CGST, SGST, and IGST). Users are responsible for verifying HSN codes and tax rates as per Indian GST laws.',
          ),
        ],
      ),
    );
  }

  Widget _policySection(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              content,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
