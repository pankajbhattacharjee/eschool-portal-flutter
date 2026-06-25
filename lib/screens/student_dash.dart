import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

import '../models/upload_record.dart';
import '../services/database_service.dart';
import 'auth_navigation.dart';

const green = Color(0xFF0B7A2A);

class MockStudentDashboard extends StatelessWidget {
  const MockStudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final classes = ['PP', '1', '2', '3', '4', '5'];

    return Scaffold(
      backgroundColor: green,
      drawer: _appDrawer(context),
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
                  'WB School',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'আমার স্কুল',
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
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: GridView.builder(
                  itemCount: classes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemBuilder: (context, index) {
                    final className = classes[index];

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ClassDashboardScreen(className: className),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: [
                                green,
                                Colors.orange,
                                Colors.blue,
                                Colors.amber,
                                Colors.purple,
                                Colors.teal,
                              ][index],
                              child: Text(
                                className,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              className == 'PP'
                                  ? 'Class PP'
                                  : 'Class $className',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClassDashboardScreen extends StatelessWidget {
  final String className;

  const ClassDashboardScreen({
    super.key,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      MenuItem(
        Icons.assignment_outlined,
        'Homework',
        'Choose subject and view homework',
        SubjectChooseScreen(className: className, type: 'Homework'),
      ),
      MenuItem(
        Icons.edit_note_outlined,
        'Classwork',
        'Choose subject and view classwork',
        SubjectChooseScreen(className: className, type: 'Classwork'),
      ),
      MenuItem(
        Icons.calendar_month_outlined,
        'Routine',
        'Class routine and timetable',
        RoutineScreen(className: className),
      ),
      MenuItem(
        Icons.campaign_outlined,
        'Announcement',
        'School announcements',
        AnnouncementScreen(className: className),
      ),
    ];

    return Scaffold(
      backgroundColor: green,
      drawer: _appDrawer(context),
      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder: (context) => ListTile(
                leading: IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
                title: Text(
                  className == 'PP' ? 'Class PP' : 'Class $className',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Student Dashboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Color(0xFFF7FFF9),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: ListView(
                  children: items.map((e) {
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: green.withValues(alpha: .12),
                          child: Icon(e.icon, color: green, size: 30),
                        ),
                        title: Text(
                          e.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(e.subtitle),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => e.screen),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubjectChooseScreen extends StatelessWidget {
  final String className;
  final String type;

  const SubjectChooseScreen({
    super.key,
    required this.className,
    required this.type,
  });

  List<String> getSubjects() {
    if (className == 'PP' || className == '1' || className == '2') {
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

  String getImage(String subject) {
    if (subject.contains('Bengali')) {
      return 'lib/assets/subjects/bengali.png';
    }

    if (subject.contains('English')) {
      return 'lib/assets/subjects/english.png';
    }

    if (subject.contains('Mathematics')) {
      return 'lib/assets/subjects/math.png';
    }

    if (subject.contains('Art')) {
      return 'lib/assets/subjects/art.png';
    }

    if (subject.contains('Health')) {
      return 'lib/assets/subjects/health.png';
    }

    return 'lib/assets/subjects/environment.png';
  }

  String getDescription(String subject) {
    if (subject.contains('Bengali')) {
      return 'Learn Bengali language';
    }

    if (subject.contains('English')) {
      return 'Learn English language';
    }

    if (subject.contains('Mathematics')) {
      return 'Learn numbers and calculations';
    }

    if (subject.contains('Art')) {
      return 'Creative art and craft';
    }

    if (subject.contains('Health')) {
      return 'Health and fitness';
    }

    return 'Learn our environment';
  }

  @override
  Widget build(BuildContext context) {
    final subjects = getSubjects();

    return Scaffold(
      backgroundColor: green,
      drawer: _appDrawer(context, goBackHome: true),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: Text(
          className == 'PP'
              ? 'Class PP $type'
              : 'Class $className $type',
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(
          color: Color(0xFFF7FFF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: GridView.builder(
          itemCount: subjects.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            final subject = subjects[index];

            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubjectWorkListScreen(
                      className: className,
                      type: type,
                      subject: subject,
                    ),
                  ),
                );
              },
              child: Card(
                elevation: 3,
                color: const Color(0xFFF3F8EF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            getImage(subject),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.menu_book_outlined,
                                color: green,
                                size: 38,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Flexible(
                        child: Text(
                          subject,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        getDescription(subject),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.15,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class SubjectWorkListScreen extends StatelessWidget {
  final String className;
  final String type;
  final String subject;

  const SubjectWorkListScreen({
    super.key,
    required this.className,
    required this.type,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    return UploadListPage(
      title: '$subject $type',
      className: className,
      type: type,
      subject: subject,
    );
  }
}

List<UploadItem> getDummyItems(String type, String subject) {
  if (type == 'Homework') {
    return [
      UploadItem(
        '$subject Homework',
        'Complete today\'s assigned work for $subject.',
        'Uploaded by $subject Teacher',
        'Due: Tomorrow',
      ),
      UploadItem(
        '$subject Practice',
        'Practice important questions from class copy.',
        'Uploaded by $subject Teacher',
        'Due: Friday',
      ),
    ];
  }

  return [
    UploadItem(
      '$subject Classwork',
      'Today\'s class activity and written work.',
      'Uploaded by $subject Teacher',
      'Today',
    ),
    UploadItem(
      '$subject Copy Work',
      'Complete copy work given in class.',
      'Uploaded by $subject Teacher',
      'Today',
    ),
  ];
}

class RoutineScreen extends StatelessWidget {
  final String className;

  const RoutineScreen({
    super.key,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return UploadListPage(
      title: className == 'PP'
          ? 'Class PP Routine'
          : 'Class $className Routine',
      className: className,
      type: 'Routine',
    );
  }
}

class AnnouncementScreen extends StatelessWidget {
  final String className;

  const AnnouncementScreen({
    super.key,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return UploadListPage(
      title: className == 'PP'
          ? 'Class PP Announcement'
          : 'Class $className Announcement',
      className: className,
      type: 'Announcement',
    );
  }
}

class MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget screen;

  MenuItem(this.icon, this.title, this.subtitle, this.screen);
}

class UploadItem {
  final String title;
  final String description;
  final String uploadedBy;
  final String status;

  final String fileUrl;
  final String driveLink;

  const UploadItem(
    this.title,
    this.description,
    this.uploadedBy,
    this.status, {
    this.fileUrl = '',
    this.driveLink = '',
  });
}

class UploadListPage extends StatelessWidget {
  final String title;
  final List<UploadItem> items;
  final String? className;
  final String? type;
  final String? subject;

  UploadListPage({
    super.key,
    required this.title,
    this.items = const [],
    this.className,
    this.type,
    this.subject,
  });

  final DatabaseService databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: green,
      drawer: _appDrawer(context, goBackHome: true),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xFFF7FFF9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: className == null || type == null
            ? _UploadItemsList(items: items)
            : StreamBuilder<List<UploadRecord>>(
                stream: databaseService.streamUploads(
                  className: className!,
                  type: type!,
                  subject: subject,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Unable to load $title',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }

                  final records = snapshot.data ?? [];

                  if (records.isEmpty) {
                    return Center(
                      child: Text(
                        'No $title uploaded yet',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }

                  return _UploadItemsList(
                    items: records.map(_itemFromRecord).toList(),
                  );
                },
              ),
      ),
    );
  }

  UploadItem _itemFromRecord(UploadRecord record) {
    final status = record.createdAt == null
        ? 'New'
        : '${record.createdAt!.day}/${record.createdAt!.month}/${record.createdAt!.year}';
    final linkText = record.fileUrl.isNotEmpty
        ? '\nFile: ${record.fileName}'
        : record.driveLink.isNotEmpty
            ? '\nDrive: ${record.driveLink}'
            : '';

    return UploadItem(
  record.title,
  '${record.description}$linkText',
  record.uploadedBy.isEmpty
      ? 'Uploaded by Teacher'
      : record.uploadedBy,
  status,
  fileUrl: record.fileUrl,
  driveLink: record.driveLink,
);
  }
}

class _UploadItemsList extends StatelessWidget {
  final List<UploadItem> items;

  const _UploadItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return InkWell(
          onTap: () async {
            final link =
                item.fileUrl.isNotEmpty ? item.fileUrl : item.driveLink;

            if (link.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No file link found')),
              );
              return;
            }

            await launchUrl(
              Uri.parse(link),
              mode: LaunchMode.externalApplication,
            );
          },
          child: Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: green.withValues(alpha: .12),
                    child: const Icon(
                      Icons.article_outlined,
                      color: green,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(item.description),
                        const SizedBox(height: 5),
                        Text(
                          item.uploadedBy,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        item.status,
                        style: const TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item.fileUrl.isNotEmpty ||
                          item.driveLink.isNotEmpty)
                        const Icon(
                          Icons.open_in_new,
                          color: green,
                          size: 18,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
Drawer _appDrawer(BuildContext context, {bool goBackHome = false}) {
  return Drawer(
    child: Column(
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(color: green),
          child: Center(
            child: Text(
              'WB School\nআমার স্কুল',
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
          onTap: () {
            Navigator.pop(context);

            if (goBackHome) {
              Navigator.pop(context);
            }
          },
        ),
        const Spacer(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout'),
          onTap: () => signOutToLogin(context),
        ),
      ],
    ),
  );
}
