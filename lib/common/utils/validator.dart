typedef StringValidator = String? Function(String? value);

String? requiredField(String? value, {String fieldName = 'Field'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName wajib diisi';
  }
  return null;
}

String? minLength(String? value, int min, {String fieldName = 'Field'}) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return null; // biarkan requiredField yang menangani wajib isi
  if (v.length < min) {
    return '$fieldName minimal $min karakter';
  }
  return null;
}

String? maxLength(String? value, int max, {String fieldName = 'Field'}) {
  final v = value?.trim() ?? '';
  if (v.length > max) {
    return '$fieldName maksimal $max karakter';
  }
  return null;
}

/// Komposer sederhana: kembalikan error pertama yang ditemukan.
StringValidator compose(List<StringValidator> validators) {
  return (value) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  };
}
