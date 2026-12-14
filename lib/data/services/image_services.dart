import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  /// Picks an image from the gallery, saves it to the app's documents folder,
  /// and returns the new file path. Returns null if the user cancels.
  static Future<String?> pickAndSaveImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/images');

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final ext = path.extension(pickedFile.path);
    final fileName = '${const Uuid().v4()}$ext';
    final newPath = '${imagesDir.path}/$fileName';

    await File(pickedFile.path).copy(newPath);
    return newPath;
  }

  /// Deletes the image file at the given path if it exists.
  static Future<void> deleteImage(String? filePath) async {
    if (filePath == null) return;

    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
