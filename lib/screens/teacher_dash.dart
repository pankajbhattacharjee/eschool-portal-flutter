import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/upload_record.dart';
import '../services/database_service.dart';
import 'auth_navigation.dart';

const green = Color(0xFF0B7A2A);

class MockTeacherDashboard extends StatefulWidget {
  const MockTeacherDashboard({super.key});

  @override
  State<MockTeacherDashboard> createState() => _MockTeacherDashboardState();
}

class _MockTeacherDashboardState extends State<MockTeacherDashboard> {
  String selectedClass = '1';
  String selectedType = 'Homework';
  String selectedSubject = 'Bengali';
  String? fileName;
  Uint8List? selectedFileBytes;
  bool isUploading = false;
  final databaseService = DatabaseService();
  static const documentPicker =
      MethodChannel('school_portal/document_picker');

  final titleController = TextEditingController();
  final descController = TextEditingController();
  final driveLinkController = TextEditingController();

  final classes = ['PP', '1', '2', '3', '4', '5'];
  final types = ['Homework', 'Classwork', 'Routine', 'Announcement'];

  List<String> getSubjects() {
    if (selectedClass == 'PP' ||
        selectedClass == '1' ||
        selectedClass == '2') {
      return [
        'Bengali',
        'English',
        'Mathematics',
        'Art & Work Education',
        'Health and Physical Education',
      ];
    }

    return [
      'Bengali',
      'English',
      'Mathematics',
      'Our Environment (আমাদের পরিবেশ)',
      'Art & Work Education',
      'Health and Physical Education',
    ];
  }

  bool get showSubject =>
      selectedType == 'Homework' || selectedType == 'Classwork';

  Future<void> pickFile() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document upload works in the Android APK. In Chrome, use Google Drive link.'),
        ),
      );
      return;
    }

    try {
      final result = await documentPicker.invokeMapMethod<String, dynamic>(
        'pickDocument',
      );

      if (result == null) return;

      final bytes = result['bytes'];
      final name = result['name'];

      if (bytes is Uint8List && bytes.isNotEmpty && name is String) {
        setState(() {
          selectedFileBytes = bytes;
          fileName = name;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to read selected document')),
        );
      }
    } on PlatformException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Unable to choose document')),
      );
    } on MissingPluginException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document upload is available in the Android APK only.'),
        ),
      );
    }
  }

  Future<void> uploadWork() async {
    if (titleController.text.trim().isEmpty ||
        descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter title and description')),
      );
      return;
    }

    setState(() => isUploading = true);

    try {
      await databaseService.createUpload(
        className: selectedClass,
        type: selectedType,
        subject: showSubject ? selectedSubject : null,
        title: titleController.text,
        description: descController.text,
        driveLink: driveLinkController.text,
        fileName: fileName,
        fileBytes: selectedFileBytes,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            showSubject
                ? '$selectedType uploaded for Class $selectedClass - $selectedSubject'
                : '$selectedType uploaded for Class $selectedClass',
          ),
        ),
      );

      titleController.clear();
      descController.clear();
      driveLinkController.clear();

      setState(() {
        fileName = null;
        selectedFileBytes = null;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => isUploading = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    driveLinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = getSubjects();

    if (!subjects.contains(selectedSubject)) {
      selectedSubject = subjects.first;
    }

    return Scaffold(
      backgroundColor: green,
      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: green),
              child: Center(
                child: Text(
                  'Teacher Panel\nWB School',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: green),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () => signOutToLogin(context),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder: (context) => ListTile(
                leading: IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
                title: const Text(
                  'Teacher Dashboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Upload class-wise and subject-wise work',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
                trailing: const Icon(Icons.notifications, color: Colors.white),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Color(0xFFF7FFF9),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: ListView(
                  children: [
                    const Text(
                      'Upload Work',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 18),

                    DropdownButtonFormField<String>(
                      initialValue: selectedClass,
                      decoration: inputDecoration('Select Class'),
                      items: classes.map((cls) {
                        return DropdownMenuItem(
                          value: cls,
                          child: Text(cls == 'PP' ? 'Class PP' : 'Class $cls'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedClass = value!;
                          selectedSubject = getSubjects().first;
                        });
                      },
                    ),

                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: inputDecoration('Select Upload Type'),
                      items: types.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                      },
                    ),

                    if (showSubject) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: selectedSubject,
                        decoration: inputDecoration('Select Subject'),
                        items: subjects.map((subject) {
                          return DropdownMenuItem(
                            value: subject,
                            child: Text(subject),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSubject = value!;
                          });
                        },
                      ),
                    ],

                    const SizedBox(height: 14),

                    TextField(
                      controller: titleController,
                      decoration: inputDecoration('Title'),
                      onChanged: (_) => setState(() {}),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: descController,
                      maxLines: 4,
                      decoration: inputDecoration('Description'),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: driveLinkController,
                      decoration: inputDecoration(
                        'Google Drive Link (Optional)',
                      ).copyWith(
                        prefixIcon: const Icon(Icons.link, color: green),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),

                    const SizedBox(height: 14),

                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.attach_file, color: green),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fileName ?? 'No document selected',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'PDF / Image / Document',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 38,
                              child: ElevatedButton(
                                onPressed: isUploading ? null : pickFile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  minimumSize: const Size(0, 38),
                                ),
                                child: const Text('Choose'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: isUploading ? null : uploadWork,
                        icon: const Icon(Icons.cloud_upload),
                        label: Text(
                          isUploading ? 'Uploading...' : 'Upload',
                          style: const TextStyle(fontSize: 18),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Recent Upload Preview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _previewCard(
                      selectedClass == 'PP'
                          ? 'Class PP'
                          : 'Class $selectedClass',
                      selectedType,
                      showSubject ? selectedSubject : 'No subject needed',
                      titleController.text.isEmpty
                          ? 'Title will show here'
                          : titleController.text,
                      fileName ?? 'No file',
                      driveLinkController.text,
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Manage Uploaded Work',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _UploadedWorkManager(
                      databaseService: databaseService,
                      className: selectedClass,
                      type: selectedType,
                      subject: showSubject ? selectedSubject : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: green, width: 2),
      ),
    );
  }

  Widget _previewCard(
    String cls,
    String type,
    String subject,
    String title,
    String file,
    String driveLink,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: green.withValues(alpha: .12),
          child: const Icon(Icons.article_outlined, color: green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$cls • $type • $subject\n'
          'File: $file\n'
          'Drive: ${driveLink.isEmpty ? "No Drive Link" : driveLink}',
        ),
      ),
    );
  }
}

class _UploadedWorkManager extends StatelessWidget {
  const _UploadedWorkManager({
    required this.databaseService,
    required this.className,
    required this.type,
    required this.subject,
  });

  final DatabaseService databaseService;
  final String className;
  final String type;
  final String? subject;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UploadRecord>>(
      stream: databaseService.streamUploads(
        className: className,
        type: type,
        subject: subject,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(18),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Unable to load uploaded work'),
            ),
          );
        }

        final records = snapshot.data ?? [];

        if (records.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No $type uploaded for this selection'),
            ),
          );
        }

        return Column(
          children: records.map((record) {
            final date = record.createdAt == null
                ? 'New'
                : '${record.createdAt!.day}/${record.createdAt!.month}/${record.createdAt!.year}';

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: green.withValues(alpha: .12),
                  child: const Icon(Icons.article_outlined, color: green),
                ),
                title: Text(
                  record.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '$date\n${record.description}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDelete(context, record),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    UploadRecord record,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete uploaded work?'),
        content: Text(
          'This will remove "${record.title}" from student screens.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;

    try {
      await databaseService.deleteUpload(record.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploaded work deleted')),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    }
  }
}
