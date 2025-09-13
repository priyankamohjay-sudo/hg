import 'package:flutter/material.dart';
import 'package:fluttertest/student/models/user_role.dart';
import 'package:fluttertest/student/providers/theme_provider.dart';
import 'package:fluttertest/instructor/services/api_service.dart';
import 'package:fluttertest/student/screens/auth/SignUpPage.dart';
import 'package:provider/provider.dart';
import 'package:fluttertest/instructor/pages/Feedback.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'courses_page.dart';
import 'meetings_page.dart';
import 'dart:convert';
import 'Settings.dart';
import 'package:fluttertest/instructor/pages/student_page.dart';
import 'notifications_page.dart';
import 'instructor_profile_page.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart' as img;
import 'create_course_page.dart';
import 'groups_page.dart';
import 'avatar_management.dart' as avatar;
import 'package:http/http.dart' as http;
import 'dart:convert'; // for jsonDecode, jsonEncode
import 'package:shared_preferences/shared_preferences.dart';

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
  late String _instructorName;
  File? _avatarImage;

  @override
  void initState() {
    super.initState();
    fetchProfile();
    loadSavedProfile();
    _instructorName = widget.instructorName;
    avatar.AvatarManagement.instructorNameNotifier.addListener(() {
      if (mounted) {
        setState(() {
          _instructorName =
              avatar.AvatarManagement.instructorNameNotifier.value;
        });
      }
    });
    avatar.AvatarManagement.avatarBytesNotifier.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    avatar.AvatarManagement.avatarUrlNotifier.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    avatar.AvatarManagement().initialize(instructorName: _instructorName);
  }

  Future<void> fetchProfile() async {
    final response = await ApiService.getProfile();
    print(
      ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>",
    );
    print(response);
    if (response != null && response['user'] != null) {
      final data = response;

      // Example assuming response has "avatar_url"
      final String avatarUrl = data['user']['avatar'] != null
          ? 'https://lms-latest-dsrn.onrender.com${data['user']['avatar']}'
          : "";
      print("Avatar URL: $avatarUrl");
      // Update instructor name
      avatar.AvatarManagement.instructorNameNotifier.value =
          data['user']["name"];

      // Update avatar URL
      avatar.AvatarManagement.avatarUrlNotifier.value = avatarUrl;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("avatarUrl", avatarUrl);
      await prefs.setString("instructorName", data['user']["name"] ?? "");
    } else {
      throw Exception("Failed to load profile");
    }
  }

  Future<void> loadSavedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString("avatarUrl");
    final savedName = prefs.getString("instructorName");

    if (savedUrl != null && savedUrl.isNotEmpty) {
      avatar.AvatarManagement.avatarUrlNotifier.value = savedUrl;
    }
    if (savedName != null && savedName.isNotEmpty) {
      avatar.AvatarManagement.instructorNameNotifier.value = savedName;
    }
  }

  @override
  void dispose() {
    avatar.AvatarManagement.instructorNameNotifier.removeListener(() {});
    avatar.AvatarManagement.avatarBytesNotifier.removeListener(() {});
    avatar.AvatarManagement.avatarUrlNotifier.removeListener(() {});
    super.dispose();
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

  final List<Widget> _dashboardPages = const [
    CoursesTab(),
    StudentPage(isInDashboard: true),
    GroupsTab(),
    AnalyticsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        ThemeData currentTheme = themeProvider.themeMode == ThemeMode.light
            ? themeProvider.lightTheme
            : themeProvider.themeMode == ThemeMode.dark
            ? themeProvider.darkTheme
            : ThemeData(
                brightness: MediaQuery.of(context).platformBrightness,
                primaryColor: const Color(0xFF5F299E),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Color(0xFF5F299E),
                  foregroundColor: Colors.white,
                ),
              );

        return Theme(
          data: currentTheme,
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
                  icon: ValueListenableBuilder<String?>(
                    valueListenable: avatar.AvatarManagement.avatarUrlNotifier,
                    builder: (context, avatarUrl, _) {
                      return CircleAvatar(
                        radius: 18,
                        backgroundImage:
                            (avatarUrl != null && avatarUrl.isNotEmpty)
                            ? NetworkImage(avatarUrl)
                            : const AssetImage("assets/images/developer.png")
                                  as ImageProvider,
                      );
                    },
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
                        avatar.AvatarManagement.instructorNameNotifier.value =
                            updatedName;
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
                            ValueListenableBuilder<String?>(
                              valueListenable:
                                  avatar.AvatarManagement.avatarUrlNotifier,
                              builder: (context, avatarUrl, _) {
                                return CircleAvatar(
                                  radius: 40,
                                  backgroundColor: Colors.white,
                                  backgroundImage:
                                      (avatarUrl != null &&
                                          avatarUrl.isNotEmpty)
                                      ? NetworkImage(avatarUrl)
                                      : const AssetImage(
                                              "assets/images/developer.png",
                                            )
                                            as ImageProvider,
                                );
                              },
                            ),

                            // Positioned(
                            //   bottom: 0,
                            //   right: 0,
                            //   child: GestureDetector(
                            //     onTap: _pickImage,
                            //     child: Container(
                            //       padding: const EdgeInsets.all(4),
                            //       decoration: const BoxDecoration(
                            //         color: Colors.white,
                            //         shape: BoxShape.circle,
                            //       ),
                            //       child: const Icon(
                            //         Icons.edit,
                            //         size: 18,
                            //         color: Colors.black,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ValueListenableBuilder<String>(
                                valueListenable: avatar
                                    .AvatarManagement
                                    .instructorNameNotifier,
                                builder: (context, name, _) {
                                  return Text(
                                    name.isNotEmpty ? name : _instructorName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  );
                                },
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
                    leading: const Icon(Icons.groups),
                    title: const Text('Groups'),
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
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('Schedule'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/instructorschedule');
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
                    trailing: DropdownButton<ThemeMode>(
                      value: themeProvider.themeMode,
                      icon: const Icon(Icons.arrow_drop_down),
                      iconSize: 24,
                      elevation: 16,
                      style: const TextStyle(
                        color: Color(0xFF5F299E),
                        fontSize: 16,
                      ),
                      underline: Container(
                        height: 2,
                        color: const Color(0xFF5F299E),
                      ),
                      onChanged: (ThemeMode? newValue) {
                        if (newValue != null) {
                          themeProvider.setThemeMode(newValue);
                        }
                      },
                      items: <DropdownMenuItem<ThemeMode>>[
                        DropdownMenuItem<ThemeMode>(
                          value: ThemeMode.light,
                          child: Row(
                            children: const [
                              Icon(Icons.wb_sunny, color: Color(0xFF5F299E)),
                              SizedBox(width: 8),
                              Text('Light'),
                            ],
                          ),
                        ),
                        DropdownMenuItem<ThemeMode>(
                          value: ThemeMode.dark,
                          child: Row(
                            children: const [
                              Icon(
                                Icons.nightlight_round,
                                color: Color(0xFF5F299E),
                              ),
                              SizedBox(width: 8),
                              Text('Dark'),
                            ],
                          ),
                        ),
                        DropdownMenuItem<ThemeMode>(
                          value: ThemeMode.system,
                          child: Row(
                            children: const [
                              Icon(Icons.settings, color: Color(0xFF5F299E)),
                              SizedBox(width: 8),
                              Text('System'),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                    onTap: () async {
                      // Get SharedPreferences instance
                      final prefs = await SharedPreferences.getInstance();

                      // Remove access and refresh tokens
                      await prefs.clear();

                      // Navigate to login page and clear stack
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const Signuppage(
                            initialRole: UserRole.student,
                            isSignUp: true,
                          ),
                        ),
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
                    icon: Icon(Icons.groups),
                    label: 'Groups',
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
      },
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
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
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
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Manage your courses and categories',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 14,
                            ),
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
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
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
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Schedule and join virtual meetings with students',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 14,
                            ),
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
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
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
                      try {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateCoursePage(),
                          ),
                        );
                      } catch (e) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Error'),
                              content: Text(
                                'Could not open create course page: $e',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('OK'),
                                ),
                              ],
                            );
                          },
                        );
                      }
                    },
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
      },
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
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
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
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
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$students students enrolled',
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant,
                          color: const Color(0xFF5F299E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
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
                        child: Text(
                          'Edit',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // View course analytics
                        },
                        child: Text(
                          'View',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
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

class GroupsTab extends StatelessWidget {
  const GroupsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return const GroupsPage(isInDashboard: true);
      },
    );
  }
}

class AnalyticsTab extends StatelessWidget {
  const AnalyticsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analytics Dashboard',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildAnalyticCards(context),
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
                  color: Theme.of(context).colorScheme.surfaceVariant,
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
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('Student Engagement Data')),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildAnalyticCard(
            context: context,
            title: 'Total Students',
            value: '105',
            icon: Icons.people,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildAnalyticCard(
            context: context,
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
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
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
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
