class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(r'^[0-9+]{9,15}$');
  static final RegExp _postalRegex = RegExp(r'^[0-9]{5}$');

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < minLength) {
      return 'Kata sandi minimal $minLength karakter';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi';
    }
    if (value != original) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }

  static String? phone(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Nomor telepon wajib diisi' : null;
    }
    final cleaned = trimmed.replaceAll(RegExp(r'[\s-]'), '');
    if (!_phoneRegex.hasMatch(cleaned)) {
      return 'Nomor telepon tidak valid (9-15 digit)';
    }
    return null;
  }

  static String? postalCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Kode pos wajib diisi';
    if (!_postalRegex.hasMatch(trimmed)) {
      return 'Kode pos harus 5 digit angka';
    }
    return null;
  }
}
