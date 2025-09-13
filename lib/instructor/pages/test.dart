import 'package:flutter/material.dart';
import 'package:fluttertest/instructor/pages/Feedback.dart';
import 'courses_page.dart';
import 'meetings_page.dart';
import 'Settings.dart';
import 'package:fluttertest/instructor/pages/student_page.dart';
import 'notifications_page.dart';
import 'quiz_assessment_builder.dart';
import 'instructor_profile_page.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart' as img;

// Global ValueNotifier for instructor name updates
final ValueNotifier<String> instructorNameNotifier = ValueNotifier<String>('');

class InstructorDashboard extends StatefulWidget {
  final String instructorName;

  const InstructorDashboard({Key? key, required this.instructorName})
    : super(key: key);

  @override
  State<InstructorDashboard> createState() => _InstructorDashboardState();
}

class _InstructorDashboardState extends State<InstructorDashboard> {
  int _selectedIndex = 0;
  int _unreadNotifications = 2;
  ThemeMode _themeMode = ThemeMode.system;
  late String _instructorName;
  File? _avatarImage;

  final ThemeData _lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF5F299E),
    colorScheme: ColorScheme.light(primary: const Color(0xFF5F299E)),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF5F299E),
      foregroundColor: Colors.white,
    ),
  );

  final ThemeData _darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF5F299E),
    colorScheme: ColorScheme.dark(primary: const Color(0xFF5F299E)),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF5F299E),
      foregroundColor: Colors.white,
    ),
  );

  @override
  void initState() {
    super.initState();
    _instructorName = widget.instructorName;
    instructorNameNotifier.addListener(() {
      if (mounted) {
        setState(() {
          _instructorName = instructorNameNotifier.value;
        });
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = img.ImagePicker();
    final pickedFile = await picker.pickImage(source: img.ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _avatarImage = File(pickedFile.path);
      });
    }
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Choose Theme',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5F299E),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _themeOption(
                      icon: Icons.wb_sunny,
                      label: 'Light',
                      value: ThemeMode.light,
                    ),
                    _themeOption(
                      icon: Icons.nightlight_round,
                      label: 'Dark',
                      value: ThemeMode.dark,
                    ),
                    _themeOption(
                      icon: Icons.settings,
                      label: 'System',
                      value: ThemeMode.system,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _themeOption({
    required IconData icon,
    required String label,
    required ThemeMode value,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _themeMode = value;
        });
        Navigator.pop(context);
      },
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: _themeMode == value
                ? const Color(0xFF5F299E)
                : Colors.grey[200],
            child: Icon(
              icon,
              color: _themeMode == value
                  ? Colors.white
                  : const Color(0xFF5F299E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: _themeMode == value
                  ? const Color(0xFF5F299E)
                  : Colors.black,
              fontWeight: _themeMode == value
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  final List<Widget> _dashboardPages = const [
    CoursesTab(),
    StudentPage(),
    MessagesTab(),
    AnalyticsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    ThemeData theme;
    if (_themeMode == ThemeMode.light) {
      theme = _lightTheme;
    } else if (_themeMode == ThemeMode.dark) {
      theme = _darkTheme;
    } else {
      theme = MediaQuery.of(context).platformBrightness == Brightness.dark
          ? _darkTheme
          : _lightTheme;
    }

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Welcome, $_instructorName'),
          backgroundColor: const Color(0xFF5F299E),
          foregroundColor: Colors.white,
          elevation: 2,
          actions: [
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () async {
                    final int? unread = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
                    );
                    if (unread != null) {
                      setState(() {
                        _unreadNotifications = unread;
                      });
                    }
                  },
                ),
                if (_unreadNotifications > 0)
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            IconButton(
              icon: CircleAvatar(
                radius: 18,
                backgroundImage: _avatarImage != null
                    ? FileImage(_avatarImage!)
                    : const AssetImage("assets/images/developer.png")
                          as ImageProvider,
              ),
              onPressed: () async {
                final updatedName = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InstructorProfilePage(
                      instructorName: _instructorName,
                      role: "Instructor",
                      about:
                          "Experienced instructor with 5+ years teaching Flutter and mobile app development.",
                      courses: const [
                        "Flutter Development Masterclass",
                        "Advanced React & Node.js",
                        "UI/UX Design Fundamentals",
                      ],
                      certifications: const [
                        "Google Certified Flutter Developer",
                        "AWS Certified Educator",
                      ],
                      rating: 4.5,
                    ),
                  ),
                );
                if (updatedName != null && updatedName is String) {
                  setState(() {
                    _instructorName = updatedName;
                    instructorNameNotifier.value = updatedName;
                  });
                }
              },
            ),
          ],
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF5F299E)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          backgroundImage: _avatarImage != null
                              ? FileImage(_avatarImage!)
                              : const AssetImage("assets/images/developer.png")
                                    as ImageProvider,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _instructorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Instructor',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.school),
                title: const Text('My Courses'),
                selected: _selectedIndex == 0,
                selectedColor: const Color(0xFF5F299E),
                onTap: () {
                  _onItemTapped(0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.people),
                title: const Text('Students'),
                selected: _selectedIndex == 1,
                selectedColor: const Color(0xFF5F299E),
                onTap: () {
                  _onItemTapped(1);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.message),
                title: const Text('Messages'),
                selected: _selectedIndex == 2,
                selectedColor: const Color(0xFF5F299E),
                onTap: () {
                  _onItemTapped(2);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics),
                title: const Text('Analytics'),
                selected: _selectedIndex == 3,
                selectedColor: const Color(0xFF5F299E),
                onTap: () {
                  _onItemTapped(3);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Meetings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MeetingsPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.star_rate),
                title: const Text('Feedback & Reviews'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FeedbackPage(),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Theme'),
                onTap: () {
                  Navigator.pop(context);
                  _showThemeDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.help),
                title: const Text('Help & Support'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/loginpage',
                    (Route<dynamic> route) => false,
                  );
                },
              ),
            ],
          ),
        ),
        body: _dashboardPages[_selectedIndex],
        bottomNavigationBar: Container(
          padding: const EdgeInsets.only(bottom: 2),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF5F299E),
            unselectedItemColor: Colors.grey,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.school),
                label: 'Courses',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people),
                label: 'Students',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.message),
                label: 'Messages',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.analytics),
                label: 'Analytics',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}

class CoursesTab extends StatefulWidget {
  const CoursesTab({Key? key}) : super(key: key);

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double cardPadding = constraints.maxWidth < 600 ? 16 : 32;
        return SingleChildScrollView(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader('My Courses'),
              SizedBox(height: cardPadding),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.school,
                            color: Color(0xFF5F299E),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Courses',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Manage your courses and categories',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CoursesPage(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5F299E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_forward, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Go to Courses',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: cardPadding),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.videocam,
                            color: Color(0xFF5F299E),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Meetings',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Schedule and join virtual meetings with students',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MeetingsPage(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5F299E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_forward, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Go to Meetings',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: cardPadding + 8),
              _buildActionButton(
                context: context,
                title: 'Create New Course',
                icon: Icons.add,
                onTap: () {
                  // Navigate to course creation page
                },
              ),
              SizedBox(height: cardPadding + 8),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final bool compact = constraints.maxWidth < 420;
                      final Widget icon = const CircleAvatar(
                        backgroundColor: Color(0xFF5F299E),
                        child: Icon(Icons.build, color: Colors.white),
                      );
                      final Widget texts = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Quiz & Assessment Builder',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF5F299E),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Create quizzes with four options and select the correct one, or build assessments. Responsive for mobile and desktop.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      );
                      final Widget action = ElevatedButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Open Builder'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5F299E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const QuizAssessmentBuilderPage(),
                            ),
                          );
                        },
                      );

                      if (compact) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                icon,
                                const SizedBox(width: 12),
                                Expanded(child: texts),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(width: double.infinity, child: action),
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          icon,
                          const SizedBox(width: 12),
                          Expanded(child: texts),
                          const SizedBox(width: 12),
                          action,
                        ],
                      );
                    },
                  ),
                ),
              ),
              _buildCourseCard(
                title: 'Flutter Development Masterclass',
                students: 42,
                progress: 0.8,
                image: 'assets/images/developer.png',
              ),
              _buildCourseCard(
                title: 'Advanced React & Node.js',
                students: 28,
                progress: 0.6,
                image: 'assets/images/devop.png',
              ),
              _buildCourseCard(
                title: 'UI/UX Design Fundamentals',
                students: 35,
                progress: 0.9,
                image: 'assets/images/digital.jpg',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF5F299E).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF5F299E).withOpacity(0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: Color(0xFF5F299E)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF5F299E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCourseCard({
    required String title,
    required int students,
    required double progress,
    required String image,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$students students enrolled',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[200],
                          color: const Color(0xFF5F299E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          // View/Edit course
                        },
                        child: const Text(
                          'Edit',
                          style: TextStyle(color: Color(0xFF5F299E)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // View course analytics
                        },
                        child: const Text(
                          'View',
                          style: TextStyle(color: Color(0xFF5F299E)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentsTab extends StatelessWidget {
  const StudentsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Students',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search students...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildStudentItem(
            name: 'Alice Johnson',
            email: 'alice.j@example.com',
            avatar: 'A',
            courses: 3,
          ),
          _buildStudentItem(
            name: 'Bob Smith',
            email: 'bob.smith@example.com',
            avatar: 'B',
            courses: 1,
          ),
          _buildStudentItem(
            name: 'Charlie Brown',
            email: 'charlie.b@example.com',
            avatar: 'C',
            courses: 2,
          ),
          _buildStudentItem(
            name: 'Diana Prince',
            email: 'diana.p@example.com',
            avatar: 'D',
            courses: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildStudentItem({
    required String name,
    required String email,
    required String avatar,
    required int courses,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF5F299E),
          child: Text(
            avatar,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(email),
        trailing: Chip(
          label: Text(
            '$courses courses',
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF5F299E),
        ),
        onTap: () {
          // View student details
        },
      ),
    );
  }
}

class MessagesTab extends StatelessWidget {
  const MessagesTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search messages...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              _buildMessageItem(
                name: 'Alice Johnson',
                message: 'Hi, I have a question about the Flutter course.',
                time: '10:30 AM',
                avatar: 'A',
                isRead: false,
              ),
              _buildMessageItem(
                name: 'Bob Smith',
                message: 'Thanks for your help with the assignment!',
                time: 'Yesterday',
                avatar: 'B',
                isRead: true,
              ),
              _buildMessageItem(
                name: 'Charlie Brown',
                message: 'When is the next live session?',
                time: 'Yesterday',
                avatar: 'C',
                isRead: true,
              ),
              _buildMessageItem(
                name: 'Diana Prince',
                message: 'I submitted my project for review.',
                time: '2 days ago',
                avatar: 'D',
                isRead: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageItem({
    required String name,
    required String message,
    required String time,
    required String avatar,
    required bool isRead,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF5F299E),
        child: Text(
          avatar,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        name,
        style: TextStyle(
          fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      subtitle: Text(
        message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          if (!isRead)
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF5F299E),
              ),
            ),
        ],
      ),
      onTap: () {
        // Navigate to message detail
      },
    );
  }
}

class AnalyticsTab extends StatelessWidget {
  const AnalyticsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analytics Dashboard',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildAnalyticCards(),
          const SizedBox(height: 24),
          const Text(
            'Course Performance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('Course Performance Chart')),
          ),
          const SizedBox(height: 24),
          const Text(
            'Student Engagement',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('Student Engagement Data')),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticCards() {
    return Row(
      children: [
        Expanded(
          child: _buildAnalyticCard(
            title: 'Total Students',
            value: '105',
            icon: Icons.people,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildAnalyticCard(
            title: 'Courses',
            value: '3',
            icon: Icons.school,
            color: const Color(0xFF5F299E),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
