import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Thin wrapper around the platform image picker so the UI layer never
/// talks to the plugin directly. Copies the picked file into the app's
/// own documents directory so it survives OS cache clears and keeps
/// working across app restarts.
class MealImagePicker {
  const MealImagePicker();

  Future<String?> pick(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    return _persist(file);
  }

  Future<String> _persist(XFile file) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final mealPhotosDir = Directory('${docsDir.path}/meal_photos');
    if (!await mealPhotosDir.exists()) {
      await mealPhotosDir.create(recursive: true);
    }
    final extension = file.path.contains('.') ? file.path.split('.').last : 'jpg';
    final destPath =
        '${mealPhotosDir.path}/${DateTime.now().microsecondsSinceEpoch}.$extension';
    await File(file.path).copy(destPath);
    return destPath;
  }
}
