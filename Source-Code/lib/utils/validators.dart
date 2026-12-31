abstract final class Validators {
  static String? requiredText(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 3) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? optionalPositiveInt(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return '$label must be a whole number';
    }
    return null;
  }

  static String? optionalPositiveDouble(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return '$label must be a positive number';
    }
    return null;
  }

  static String? pinCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a 4-digit PIN';
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(trimmed)) {
      return 'PIN must be exactly 4 digits';
    }
    return null;
  }

  /// Lightweight deterministic hash for local accidental-edit PIN guard only.
  /// Do not use for cryptographic account authentication.
  static String hashPin(String pin) {
    var hash = 0x811c9dc5;
    for (final unit in 'sh_pin:$pin'.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
