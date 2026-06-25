import 'package:cloud_firestore/cloud_firestore.dart';

class UploadRecord {
  final String id;
  final String className;
  final String type;
  final String? subject;
  final String title;
  final String description;
  final String driveLink;
  final String fileName;
  final String fileUrl;
  final String uploadedBy;
  final String uploadedByUid;
  final DateTime? createdAt;

  const UploadRecord({
    required this.id,
    required this.className,
    required this.type,
    required this.title,
    required this.description,
    this.subject,
    this.driveLink = '',
    this.fileName = '',
    this.fileUrl = '',
    this.uploadedBy = '',
    this.uploadedByUid = '',
    this.createdAt,
  });

  factory UploadRecord.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final createdAtValue = data['createdAt'];

    return UploadRecord(
      id: doc.id,
      className: (data['className'] ?? '') as String,
      type: (data['type'] ?? '') as String,
      subject: data['subject'] as String?,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      driveLink: (data['driveLink'] ?? '') as String,
      fileName: (data['fileName'] ?? '') as String,
      fileUrl: (data['fileUrl'] ?? '') as String,
      uploadedBy: (data['uploadedBy'] ?? '') as String,
      uploadedByUid: (data['uploadedByUid'] ?? '') as String,
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
    );
  }
}
