import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  Future<String> uploadProfileImage({
    required String uid,
    required String filePath,
  }) async {
    final ref = _storage.ref().child('profile_images/$uid');
    await ref.putFile(
      Uri.file(filePath) as dynamic,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await ref.getDownloadURL();
  }

  Future<void> deleteProfileImage(String uid) async {
    try {
      await _storage.ref().child('profile_images/$uid').delete();
    } catch (_) {}
  }
}
