import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_constants.dart';
import '../database/db_helper.dart';

class AuthSubscriptionService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserName = 'user_name';
  static const String _keyUserContact = 'user_contact';
  static const String _keyLoginMethod = 'login_method';

  static const String _keyPlanType = 'plan_type';
  static const String _keyPlanExpiry = 'plan_expiry_ms';

  static const String _keyBizName = 'biz_name';
  static const String _keyBizGstin = 'biz_gstin';
  static const String _keyBizState = 'biz_state';
  static const String _keyBizAddress = 'biz_address';
  static const String _keyBizPhone = 'biz_phone';
  static const String _keyBizUpi = 'biz_upi';

  // Secret Admin Keys
  static const String _keyAdminPin = 'admin_secret_pin';
  static const String _keyLiveRazorpay = 'live_razorpay_key';

  // Admin Methods
  static Future<String> getAdminPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAdminPin) ?? '998877'; // Default Admin PIN
  }

  static Future<void> updateAdminSettings({
    required String newPin,
    required String razorpayKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (newPin.trim().isNotEmpty) {
      await prefs.setString(_keyAdminPin, newPin.trim());
    }
    await prefs.setString(_keyLiveRazorpay, razorpayKey.trim());
  }

  static Future<String> getActiveRazorpayKey() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_keyLiveRazorpay) ?? '';
    return savedKey.isNotEmpty ? savedKey : AppConstants.razorpayKeyId;
  }

  // User Login Methods
  static Future<void> loginUser({
    required String name,
    required String contact,
    required String method,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserContact, contact);
    await prefs.setString(_keyLoginMethod, method);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  static Future<Map<String, String>> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyUserName) ?? 'Business Owner',
      'contact': prefs.getString(_keyUserContact) ?? '',
      'method': prefs.getString(_keyLoginMethod) ?? 'Email/Phone',
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  // Subscription Methods
  static Future<void> activateProPlan(String planType) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final expiry = planType == 'YEARLY'
        ? now.add(const Duration(days: 365))
        : now.add(const Duration(days: 30));

    await prefs.setString(_keyPlanType, planType);
    await prefs.setInt(_keyPlanExpiry, expiry.millisecondsSinceEpoch);
  }

  static Future<bool> isProActive() async {
    final prefs = await SharedPreferences.getInstance();
    final plan = prefs.getString(_keyPlanType) ?? 'FREE';
    if (plan == 'FREE') return false;

    final expiryMs = prefs.getInt(_keyPlanExpiry) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch > expiryMs) {
      await prefs.setString(_keyPlanType, 'FREE');
      return false;
    }
    return true;
  }

  static Future<String> getActivePlanName() async {
    final isPro = await isProActive();
    if (!isPro) return 'Free Plan';
    final prefs = await SharedPreferences.getInstance();
    final plan = prefs.getString(_keyPlanType) ?? 'FREE';
    return plan == 'YEARLY' ? 'Pro Yearly (₹1199)' : 'Pro Monthly (₹199)';
  }

  static Future<bool> canCreateInvoice() async {
    final isPro = await isProActive();
    if (isPro) return true;
    final count = await DBHelper.instance.getInvoiceCount();
    return count < AppConstants.freeInvoiceLimit;
  }

  // Business Details Methods
  static Future<void> saveBusinessProfile({
    required String bizName,
    required String gstin,
    required String state,
    required String address,
    required String phone,
    String upiId = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBizName, bizName);
    await prefs.setString(_keyBizGstin, gstin);
    await prefs.setString(_keyBizState, state);
    await prefs.setString(_keyBizAddress, address);
    await prefs.setString(_keyBizPhone, phone);
    await prefs.setString(_keyBizUpi, upiId);
  }

  static Future<Map<String, String>> getBusinessProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'bizName': prefs.getString(_keyBizName) ?? 'My Enterprise',
      'gstin': prefs.getString(_keyBizGstin) ?? '',
      'state': prefs.getString(_keyBizState) ?? 'Assam (18)',
      'address': prefs.getString(_keyBizAddress) ?? 'Guwahati, Assam',
      'phone': prefs.getString(_keyBizPhone) ?? '',
      'upiId': prefs.getString(_keyBizUpi) ?? '',
    };
  }
}
