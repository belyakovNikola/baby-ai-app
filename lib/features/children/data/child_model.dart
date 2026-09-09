import '../../../core/utils/age_utils.dart';

/// Модель ребёнка (зеркалит ChildResponse бэкенда).
class ChildModel {
  const ChildModel({
    required this.id,
    required this.name,
    required this.birthDate,
    this.gender = 'other',
    this.notes,
  });

  final int id;
  final String name;
  final DateTime birthDate;
  final String gender;
  final String? notes;

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] as int,
      name: json['name'] as String,
      birthDate: DateTime.parse(json['birth_date'] as String),
      gender: json['gender'] as String? ?? 'other',
      notes: json['notes'] as String?,
    );
  }

  /// Возраст в полных месяцах.
  int get ageMonths => AgeUtils.monthsBetween(birthDate);

  /// «1 год 3 месяца».
  String get ageLabel => AgeUtils.formatAge(ageMonths);
}
