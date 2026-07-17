import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../errors/exceptions.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProductImage(File imageFile, String productId) async {
    try {
      final ref = _storage.ref().child('products/$productId.jpg');
      final task = await ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await task.ref.getDownloadURL();
    } catch (e) {
      throw StorageException('Failed to upload image: $e');
    }
  }

  Future<void> deleteProductImage(String productId) async {
    try {
      await _storage.ref().child('products/$productId.jpg').delete();
    } catch (_) {
      // Silently ignore — image may not exist
    }
  }

  Future<String?> getDownloadUrl(String storagePath) async {
    try {
      return await _storage.ref().child(storagePath).getDownloadURL();
    } catch (_) {
      return null;
    }
  }
}
