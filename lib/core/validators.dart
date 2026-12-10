class Validators {
  static String? required(
    String? value, {
    String message = 'Обязательное поле',
  }) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? maxLength(String? value, int max, {String? message}) {
    if (value == null) return null;
    if (value.length > max) {
      return message ?? 'Не более $max символов';
    }
    return null;
  }

  static String? minLength(String? value, int min, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (value.length < min) {
      return message ?? 'Не менее $min символов';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите почту';
    }
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!re.hasMatch(value.trim())) return 'Некорректный адрес почты';
    return null;
  }

  static String? positiveInt(String? value, {String label = 'Значение'}) {
    if (value == null || value.trim().isEmpty) return 'Введите $label';
    final n = int.tryParse(value.trim());
    if (n == null) return '$label должно быть целым числом';
    if (n <= 0) return '$label должно быть больше нуля';
    return null;
  }

  static String? intInRange(
    String? value,
    int min,
    int max, {
    String label = 'Значение',
  }) {
    if (value == null || value.trim().isEmpty) return 'Введите $label';
    final n = int.tryParse(value.trim());
    if (n == null) return '$label должно быть целым числом';
    if (n < min || n > max) return '$label должно быть от $min до $max';
    return null;
  }

  static String? notFutureDate(DateTime? value, {String label = 'Дата'}) {
    if (value == null) return 'Выберите $label';
    if (value.isAfter(DateTime.now())) return '$label не может быть в будущем';
    return null;
  }

  static String? combine(List<String? Function()> checks) {
    for (final check in checks) {
      final result = check();
      if (result != null) return result;
    }
    return null;
  }
}
