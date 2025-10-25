// lib/screens/gallery_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';

class GalleryScreen extends StatefulWidget {
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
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
      _entries = list.where((e) => e.imagePath != null).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('gallery_screen'),
      padding: EdgeInsets.all(8),
      child: _loading
          ? Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(child: Text('Belum ada foto yang disimpan.'))
              : GridView.builder(
                  itemCount: _entries.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 4, crossAxisSpacing: 4),
                  itemBuilder: (ctx, idx) {
                    final e = _entries[idx];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) {
                          return Scaffold(
                            appBar: AppBar(title: Text(e.title)),
                            body: Center(child: Image.file(File(e.imagePath!))),
                          );
                        }));
                      },
                      child: Image.file(File(e.imagePath!), fit: BoxFit.cover),
                    );
                  },
                ),
    );
  }
}