import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/upload_record.dart';
import 'cloudinary_service.dart';

class DatabaseService {
  DatabaseService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<UploadRecord>> streamUploads({
    required String className,
    required String type,
    String? subject,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection('uploads')
        .where('className', isEqualTo: className)
        .where('type', isEqualTo: type)
        .where('isActive', isEqualTo: true);

    if (subject != null && subject.isNotEmpty) {
      query = query.where('subject', isEqualTo: subject);
    }

    return query.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => UploadRecord.fromSnapshot(doc))
              .toList(),
        );
  }

  Future<void> createUpload({
    required String className,
    required String type,
    required String title,
    required String description,
    String? subject,
    String driveLink = '',
    String? fileName,
    Uint8List? fileBytes,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'not-signed-in',
        message: 'Please sign in before uploading work.',
      );
    }

    String fileUrl = '';

    if (fileBytes != null && fileName != null && fileName.isNotEmpty) {
      fileUrl = await CloudinaryService.uploadBytes(
            fileBytes: fileBytes,
            fileName: fileName,
          ) ??
          '';
    }

    await _firestore.collection('uploads').add({
      'className': className,
      'type': type,
      'subject': subject ?? '',
      'title': title.trim(),
      'description': description.trim(),
      'driveLink': driveLink.trim(),
      'fileName': fileName ?? '',
      'fileUrl': fileUrl,
      'uploadedBy': user.email ?? user.uid,
      'uploadedByUid': user.uid,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteUpload(String uploadId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'not-signed-in',
        message: 'Please sign in before deleting work.',
      );
    }

    await _firestore.collection('uploads').doc(uploadId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
      'deletedByUid': user.uid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
