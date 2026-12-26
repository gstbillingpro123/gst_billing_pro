class GstValidators {
  static bool isValidGstin(String gstin) {
    if (gstin.isEmpty) return true; // Optional for unregistered buyers
    final regex = RegExp(
      r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
    );
    return regex.hasMatch(gstin.toUpperCase());
  }

  static String extractStateCode(String stateWithCode) {
    final match = RegExp(r'\((\d{2})\)').firstMatch(stateWithCode);
    return match != null ? match.group(1)! : '18';
  }
}
