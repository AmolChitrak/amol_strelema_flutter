import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../core/theme.dart';
import '../models/grievance.dart';

class SentimentChips extends StatelessWidget {
  const SentimentChips({super.key, required this.selected, required this.onChanged});

  final SentimentType selected;
  final ValueChanged<SentimentType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: SentimentType.values.map((s) {
        final active = s == selected;
        final (fg, bg) = switch (s) {
          SentimentType.positive => (AppTheme.positive, AppTheme.positiveBg),
          SentimentType.neutral => (AppTheme.neutral, AppTheme.neutralBg),
          SentimentType.negative => (AppTheme.negative, AppTheme.negativeBg),
        };
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: s == SentimentType.negative ? 0 : 6),
            child: ChoiceChip(
              selected: active,
              showCheckmark: false,
              selectedColor: bg,
              side: BorderSide(color: active ? fg : AppTheme.border),
              label: Center(
                child: Text(s.label, style: TextStyle(fontWeight: FontWeight.w600, color: active ? fg : AppTheme.muted)),
              ),
              onSelected: (_) => onChanged(s),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class PhotoPickerField extends StatelessWidget {
  const PhotoPickerField({super.key, required this.photoPath, required this.onChanged});

  final String? photoPath;
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context, ImageSource src) async {
    try {
      final file = await ImagePicker().pickImage(source: src, imageQuality: 75);
      if (file == null) return;
      final photosDir = Directory(
        p.join(p.dirname(await getDatabasesPath()), 'grievance_photos'),
      );
      if (!photosDir.existsSync()) {
        await photosDir.create(recursive: true);
      }
      final ext = p.extension(file.path).isEmpty ? '.jpg' : p.extension(file.path);
      final destPath = p.join(
        photosDir.path,
        'photo_${DateTime.now().microsecondsSinceEpoch}$ext',
      );
      final saved = await File(file.path).copy(destPath);
      onChanged(saved.path);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera/Gallery unavailable on this device.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (photoPath == null) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Camera'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pick(context, ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Gallery'),
            ),
          ),
        ],
      );
    }

    return Card(
      child: ListTile(
        dense: true,
        leading: Image.file(
          File(photoPath!),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
        ),
        title: const Text('Photo attached'),
        subtitle: Text(p.basename(photoPath!), overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          onPressed: () => onChanged(null),
          icon: const Icon(Icons.close, color: AppTheme.negative),
        ),
      ),
    );
  }
}