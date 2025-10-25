// lib/screens/add_entry_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/journal_entry.dart';
import '../services/storage_service.dart';

class AddEntryScreen extends StatefulWidget {
  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DateTime _selectedDateTime = DateTime.now();
  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  Future<void> _pickDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    String? storedImagePath;
    if (_pickedImage != null) {
      // copy image to app documents directory
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'images'));
      if (!imagesDir.existsSync()) imagesDir.createSync(recursive: true);

      final newFileName = '${Uuid().v4()}${p.extension(_pickedImage!.path)}';
      final savedFile = await _pickedImage!.copy(p.join(imagesDir.path, newFileName));
      storedImagePath = savedFile.path;
    }

    final entry = JournalEntry(
      id: Uuid().v4(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      dateTime: _selectedDateTime,
      imagePath: storedImagePath,
    );

    await StorageService().addEntry(entry);

    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Catatan tersimpan')));
    // Clear form
    _titleController.clear();
    _contentController.clear();
    setState(() {
      _pickedImage = null;
      _selectedDateTime = DateTime.now();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: ValueKey('add_screen'),
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Text('Tambah Catatan', style: Theme.of(context).textTheme.headline6),
            SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Masukkan judul' : null,
            ),
            SizedBox(height: 12),
            TextFormField(
              controller: _contentController,
              decoration: InputDecoration(labelText: 'Catatan', border: OutlineInputBorder()),
              maxLines: 5,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Masukkan catatan' : null,
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text('Waktu: ${_selectedDateTime.toLocal()}'.split('.').first)),
                TextButton.icon(
                  onPressed: _pickDateTime,
                  icon: Icon(Icons.calendar_today),
                  label: Text('Ubah'),
                ),
              ],
            ),
            SizedBox(height: 12),
            _pickedImage != null
                ? Column(
                    children: [
                      Image.file(_pickedImage!, height: 200, fit: BoxFit.cover),
                      TextButton.icon(
                        onPressed: () => setState(() => _pickedImage = null),
                        icon: Icon(Icons.delete),
                        label: Text('Hapus foto'),
                      )
                    ],
                  )
                : TextButton.icon(
                    onPressed: _pickImage,
                    icon: Icon(Icons.photo_library),
                    label: Text('Pilih Foto dari Galeri'),
                  ),
            SizedBox(height: 16),
            _saving
                ? CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _saveEntry,
                    icon: Icon(Icons.save),
                    label: Text('Simpan'),
                  ),
          ],
        ),
      ),
    );
  }
}