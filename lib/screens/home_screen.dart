// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';
import '../widgets/entry_card.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<JournalEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _loading = true);
    final list = await StorageService().readEntries();
    setState(() {
      _entries = list;
      _loading = false;
    });
  }

  Future<void> _deleteEntry(String id) async {
    await StorageService().deleteEntry(id);
    await _loadEntries();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Catatan dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('home_screen'),
      padding: EdgeInsets.all(8),
      child: _loading
          ? Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(child: Text('Belum ada catatan. Tekan tombol + untuk menambahkan.'))
              : RefreshIndicator(
                  onRefresh: _loadEntries,
                  child: ListView.builder(
                    itemCount: _entries.length,
                    itemBuilder: (ctx, i) {
                      final entry = _entries[i];
                      return Dismissible(
                        key: ValueKey(entry.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteEntry(entry.id),
                        child: EntryCard(
                          entry: entry,
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(entry.title),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(entry.content),
                                      if (entry.imagePath != null) ...[
                                        SizedBox(height: 12),
                                        Image.file(
                                          File(entry.imagePath!),
                                          height: 220,
                                          fit: BoxFit.cover,
                                        )
                                      ],
                                      SizedBox(height: 12),
                                      Text('Waktu: ${entry.dateTime}'),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Tutup')),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}