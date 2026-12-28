import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../config/app_constants.dart';
import 'auth_subscription_service.dart';

class RazorpayService {
  late Razorpay _razorpay;
  final Function(String planType) onPaymentSuccessCallback;
  final Function(String errorMessage) onPaymentErrorCallback;

  String _selectedPlan = 'MONTHLY';

  RazorpayService({
    required this.onPaymentSuccessCallback,
    required this.onPaymentErrorCallback,
  }) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> openCheckout({
    required String planType,
    required String userName,
    required String userContact,
  }) async {
    _selectedPlan = planType;
    final double amount = planType == 'YEARLY'
        ? AppConstants.yearlyPlanPrice
        : AppConstants.monthlyPlanPrice;

    final activeKey = await AuthSubscriptionService.getActiveRazorpayKey();

    var options = {
      'key': activeKey,
      'amount': (amount * 100).toInt(),
      'name': AppConstants.appName,
      'description': planType == 'YEARLY'
          ? 'Pro Yearly Subscription (₹1199)'
          : 'Pro Monthly Subscription (₹199)',
      'prefill': {
        'contact': userContact.contains('@') ? '9999999999' : userContact,
        'email':
            userContact.contains('@') ? userContact : 'customer@gstbilling.in',
      },
      'method': {
        'upi': true,
        'card': true,
        'netbanking': true,
        'wallet': true,
      },
      'theme': {
        'color': '#4F46E5',
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
      onPaymentErrorCallback('Unable to launch payment gateway.');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    await AuthSubscriptionService.activateProPlan(_selectedPlan);
    onPaymentSuccessCallback(_selectedPlan);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    onPaymentErrorCallback(response.message ?? 'Payment cancelled or failed.');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
