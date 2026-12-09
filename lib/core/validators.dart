abstract final class Validators {
  static final _mobileRegex = RegExp(r'^[6-9]\d{9}$');
  static final _nameRegex = RegExp(r"^[a-zA-Z\s.'-]{2,80}$");

  static String? citizenName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Citizen name is required';
    if (text.length < 2) return 'Name must be at least 2 characters';
    if (!_nameRegex.hasMatch(text)) return 'Enter a valid name';
    return null;
  }

  static String? mobileNumber(String? value) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) return 'Mobile number is required';
    if (digits.length != 10 || int.tryParse(digits) == null) {
      return 'Enter a valid 10-digit mobile number';
    }
    if (!_mobileRegex.hasMatch(digits)) {
      return 'Mobile number must start with 6, 7, 8, or 9';
    }
    return null;
  }

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Please select $label';
    return null;
  }

  static String? notes(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter grievance details';
    if (text.length < 10) return 'Enter at least 10 characters';
    return null;
  }
}
