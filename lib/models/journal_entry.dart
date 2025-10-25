// lib/models/journal_entry.dart
import 'dart:convert';

class JournalEntry {
  String id;
  String title;
  String content;
  DateTime dateTime;
  String? imagePath; // local path to saved image (optional)

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.dateTime,
    this.imagePath,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      imagePath: json['imagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'dateTime': dateTime.toIso8601String(),
        'imagePath': imagePath,
      };

  static List<JournalEntry> listFromJson(String jsonString) {
    final Iterable list = json.decode(jsonString);
    return list.map((e) => JournalEntry.fromJson(e)).toList();
  }

  static String listToJson(List<JournalEntry> entries) {
    final list = entries.map((e) => e.toJson()).toList();
    return json.encode(list);
  }
}
