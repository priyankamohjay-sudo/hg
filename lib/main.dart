import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

// Student Screens
import 'package:fluttertest/student/screens/courses/AddToCart.dart';
import 'package:fluttertest/student/screens/Home/CartPage.dart';
import 'package:fluttertest/student/screens/auth/UserProfileForm.dart';
import 'package:fluttertest/student/screens/Home/Dashboard.dart';
import 'package:fluttertest/student/screens/categories/SubCategories/DevOP.dart';
import 'package:fluttertest/student/screens/categories/DeveloperPage.dart';
import 'package:fluttertest/student/screens/categories/SubCategories/DigitalMarketing.dart';
import 'package:fluttertest/student/screens/categories/InterestBasedPage.dart';
import 'package:fluttertest/student/screens/auth/LoginPage.dart';
import 'package:fluttertest/student/screens/auth/SignUpPage.dart';
import 'package:fluttertest/student/screens/categories/TesterPage.dart';
import 'package:fluttertest/student/screens/auth/PhoneLoginPage.dart';
import 'package:fluttertest/student/screens/courses/AllCoursesPage.dart';

// Providers
import 'package:fluttertest/student/providers/theme_provider.dart';
import 'package:fluttertest/student/providers/app_state_provider.dart';
import 'package:fluttertest/student/providers/navigation_provider.dart';
import 'package:fluttertest/student/providers/chat_provider.dart';
import 'package:fluttertest/student/services/favorites_service.dart';
import 'package:fluttertest/student/services/auth_service.dart';
import 'package:fluttertest/student/services/offers_service.dart';
import 'package:fluttertest/student/services/cart_api_service.dart';
import 'package:fluttertest/student/repositories/course_repository.dart';
import 'package:fluttertest/student/repositories/user_repository.dart';

// Models
import 'package:fluttertest/student/models/user_role.dart';

// Instructor
import 'package:fluttertest/instructor/pages/instructor_dashboard.dart';
import 'package:fluttertest/instructor/pages/instructor_login_page.dart';
import 'package:fluttertest/instructor/pages/instructor_schedule_page.dart';
import 'package:fluttertest/instructor/pages/student_page.dart';
import 'package:fluttertest/instructor/pages/notifications_page.dart'; // 👈 Added

// Event
import 'package:fluttertest/event/main_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDQverV7mJ0iM5ZExxOvZ-unloThIH4zG4",
        authDomain: "miskills.firebaseapp.com",
        projectId: "miskills",
        storageBucket: "miskills.firebasestorage.app",
        messagingSenderId: "636779253778",
        appId: "1:636779253778:web:1f9dfd2aa4c565f15f88cb",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  // Check the saved role and run the correct app
  final prefs = await SharedPreferences.getInstance();
  final roleString = prefs.getString('user_role');

  if (roleString == UserRole.eventOrganizer.value) {
    runApp(MyApp(sharedPreferences: prefs));
  } else {
    runMainApp();
  }
}

// Main app for Students and Instructors
void runMainApp() async {
  final authService = AuthService();
  await authService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => AppStateProvider()),
        ChangeNotifierProvider(create: (context) => NavigationProvider()),
        ChangeNotifierProvider(create: (context) => ChatProvider()),
        ChangeNotifierProvider(create: (context) => FavoritesService()),
        ChangeNotifierProvider(create: (context) => OffersService()),
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(create: (context) => CartApiService()),
        Provider<CourseRepository>(create: (context) => CourseRepositoryImpl()),
        Provider<UserRepository>(create: (context) => UserRepositoryImpl()),
      ],
      child: const ScreenPage(),
    ),
  );
}

class ScreenPage extends StatelessWidget {
  const ScreenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, AuthService>(
      builder: (context, themeProvider, authService, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themeProvider.lightTheme,
          darkTheme: themeProvider.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const Signuppage(initialRole: UserRole.student, isSignUp: true),
          routes: {
            '/loginpage': (context) => LoginPage(),
            '/phonelogin': (context) => PhoneLoginPage(),
            '/userprofileform': (context) => UserProfileForm(),
            '/signuppage': (context) =>
                Signuppage(initialRole: UserRole.student, isSignUp: true),
            '/interestpage': (context) => InterestBasedPage(),
            '/developerpage': (context) => DeveloperPages(),
            '/testerpage': (context) => TesterPages(),
            '/digitalmarketingpage': (context) => DigitalMarketingPages(),
            '/devoppage': (context) => DevOpPages(),
            '/dashboard': (context) => Dashboard(),
            '/addtocart': (context) => AddToCartPage(
              courseTitle: 'Sample Course',
              courseAuthor: 'Sample Author',
              courseImage: 'assets/images/developer.png',
              coursePrice: '\$99.00',
            ),
            '/cart': (context) => CartPage(),
            '/all-courses': (context) =>
                AllCoursesPage(selectedLanguage: 'English'),
            '/instructorlogin': (context) => const InstructorLoginPage(),
            '/instructorschedule': (context) => const InstructorSchedulePage(),
            '/instructordashboard': (context) {
              final args = ModalRoute.of(context)?.settings.arguments;
              final instructorName = args is String ? args : 'Instructor';
              return InstructorDashboard(instructorName: instructorName);
            },
            '/studentpage': (context) =>
                const StudentPage(isInDashboard: false),

            // 👇 New Notifications Route
            '/notifications': (context) => const NotificationsPage(),
          },
        );
      },
    );
  }
}
