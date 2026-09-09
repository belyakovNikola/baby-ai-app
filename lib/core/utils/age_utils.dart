/// Утилиты возраста и русской плюрализации.
class AgeUtils {
  AgeUtils._();

  /// Полных месяцев между датой рождения и сейчас.
  static int monthsBetween(DateTime birthDate, [DateTime? now]) {
    final current = now ?? DateTime.now();
    var months = (current.year - birthDate.year) * 12 +
        (current.month - birthDate.month);
    if (current.day < birthDate.day) months -= 1;
    return months < 0 ? 0 : months;
  }

  /// Человекочитаемый возраст: «1 год 3 месяца».
  static String formatAge(int totalMonths) {
    if (totalMonths < 1) return 'меньше месяца';
    final years = totalMonths ~/ 12;
    final months = totalMonths % 12;
    final parts = <String>[];
    if (years > 0) {
      parts.add('$years ${pluralize(years, ['год', 'года', 'лет'])}');
    }
    if (months > 0) {
      parts.add('$months ${pluralize(months, ['месяц', 'месяца', 'месяцев'])}');
    }
    return parts.join(' ');
  }

  /// Русская плюрализация: forms = [одна, две, пять].
  static String pluralize(int n, List<String> forms) {
    final abs = n.abs() % 100;
    final d = abs % 10;
    if (abs > 10 && abs < 20) return forms[2];
    if (d == 1) return forms[0];
    if (d >= 2 && d <= 4) return forms[1];
    return forms[2];
  }
}
