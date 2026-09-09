/// Запись дневника (зеркалит DiaryEntryResponse бэкенда).
class DiaryEntryModel {
  const DiaryEntryModel({
    required this.id,
    required this.childId,
    required this.category,
    required this.title,
    this.content,
    required this.createdAt,
  });

  final int id;
  final int childId;
  final String category;
  final String title;
  final String? content;
  final DateTime createdAt;

  factory DiaryEntryModel.fromJson(Map<String, dynamic> json) {
    return DiaryEntryModel(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      category: json['category'] as String,
      title: json['title'] as String,
      content: json['content'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
