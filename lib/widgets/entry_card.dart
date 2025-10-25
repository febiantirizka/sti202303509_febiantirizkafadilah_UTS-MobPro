// lib/widgets/entry_card.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';

class EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback? onTap;

  const EntryCard({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(10),
          child: Row(
            children: [
              if (entry.imagePath != null)
                Container(
                  width: 72,
                  height: 72,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                  child: Image.file(File(entry.imagePath!), fit: BoxFit.cover),
                )
              else
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.note, size: 36, color: Colors.grey[700]),
                ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text(
                      entry.content,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    SizedBox(height: 6),
                    Text(
                      '${entry.dateTime.toLocal()}'.split('.').first,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}