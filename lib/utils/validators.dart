String? validateNameInput(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama lengkap wajib diisi';
  }
  return null;
}

String? validateEmailInput(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email wajib diisi';
  if (!email.contains('@') || !email.contains('.')) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validatePasswordInput(String? value) {
  if (value == null || value.isEmpty) {
    return 'Kata sandi wajib diisi';
  }
  if (value.length < 6) {
    return 'Kata sandi minimal 6 karakter';
  }
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) {
    return 'Konfirmasi kata sandi wajib diisi';
  }
  if (value != password) {
    return 'Konfirmasi kata sandi tidak cocok';
  }
  return null;
}
