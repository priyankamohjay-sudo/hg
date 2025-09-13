import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import '../user/user_screen.dart';
import '../event_management/event_management_screen.dart';
import '../instructor_management/instructor_management_screen.dart';
import '../course_management/course_management_screen.dart';
import '../group/group_screen.dart';
import '../settings_screen.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/custom_navbar.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _screens = const [
    HomeScreen(),
    UserScreen(),
    InstructorManagementScreen(),
    EventManagementScreen(),
    CourseManagementScreen(),
    GroupScreen(),
    SettingsScreen(),
  ];

  final List<String> _titles = const [
    'Dashboard',
    'User Management',
    'Instructors Management',
    'Event Management',
    'Course',
    'Group',
    'Settings',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context); // Close drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomNavbar(
        title: _titles[_selectedIndex],
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: CustomDrawer(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_selectedIndex],
      ),
    );
  }
}
