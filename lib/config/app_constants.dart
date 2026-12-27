class AppConstants {
  static const String appName = 'GST Billing Pro';
  static const String appTagline = 'Smart GST Invoicing & Business Manager';
  static const String appVersion = '1.0.0';
  static const String currencySymbol = '₹';

  // Replace 'rzp_test_1DP5mmOlF5G5ag' with your Razorpay Live Key ID (e.g. rzp_live_xxxxxxxx)
  static const String razorpayKeyId = 'rzp_test_1DP5mmOlF5G5ag';

  // Subscription Plans
  static const int freeInvoiceLimit = 5;
  static const double monthlyPlanPrice = 199.0;
  static const double yearlyPlanPrice = 1199.0;

  static const List<double> gstRates = [0.0, 5.0, 12.0, 18.0, 28.0];

  static const List<String> units = [
    'PCS',
    'KG',
    'BOX',
    'LTR',
    'MTR',
    'SET',
    'PKT',
    'NOS'
  ];

  static const List<String> indianStates = [
    'Assam (18)',
    'Arunachal Pradesh (12)',
    'Bihar (10)',
    'Delhi (07)',
    'Gujarat (24)',
    'Karnataka (29)',
    'Kerala (32)',
    'Maharashtra (27)',
    'Manipur (14)',
    'Meghalaya (17)',
    'Mizoram (15)',
    'Nagaland (13)',
    'Odisha (21)',
    'Punjab (03)',
    'Rajasthan (08)',
    'Tamil Nadu (33)',
    'Telangana (36)',
    'Tripura (16)',
    'Uttar Pradesh (09)',
    'West Bengal (19)',
  ];
}
