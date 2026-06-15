import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Uploads a profile image to Firebase Storage and updates the user's profile
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      // Create a unique path for the user's profile image
      final String path = 'users/${user.uid}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage.ref().child(path);

      // Upload the file
      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;

      // Get the download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      // Update FirebaseAuth user profile
      await user.updatePhotoURL(downloadUrl);

      // Try to update the user document in Firestore if it exists
      try {
        final userDocRef = _firestore.collection('Users').doc(user.uid);
        final userDoc = await userDocRef.get();
        if (userDoc.exists) {
          await userDocRef.update({'image': downloadUrl});
        }
      } catch (e) {
        // Ignore firestore errors if the user document is not set up perfectly yet
        print('Error updating Firestore user doc: $e');
      }

      return downloadUrl;
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }
}
