// lib/services/storage_service.dart
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Future<File> get _localFile async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'entries.json'));
    if (!file.existsSync()) {
      file.writeAsStringSync('[]');
    }
    return file;
  }

  Future<List<JournalEntry>> readEntries() async {
    try {
      final f = await _localFile;
      final contents = await f.readAsString();
      return contents.trim().isEmpty ? [] : JournalEntry.listFromJson(contents);
    } catch (e) {
      return [];
    }
  }

  Future<void> addEntry(JournalEntry entry) async {
    final list = await readEntries();
    list.insert(0, entry); // latest first
    final f = await _localFile;
    await f.writeAsString(JournalEntry.listToJson(list));
  }

  Future<void> deleteEntry(String id) async {
    final list = await readEntries();
    final toRemove = list.where((e) => e.id == id).toList();
    for (var e in toRemove) {
      if (e.imagePath != null) {
        try {
          final imgFile = File(e.imagePath!);
          if (imgFile.existsSync()) imgFile.deleteSync();
        } catch (_) {}
      }
    }
    final newList = list.where((e) => e.id != id).toList();
    final f = await _localFile;
    await f.writeAsString(JournalEntry.listToJson(newList));
  }
}