import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fluttertest/student/screens/auth/UserProfileForm.dart';
import 'package:fluttertest/instructor/pages/instructor_dashboard.dart';
import 'package:fluttertest/student/screens/categories/InterestBasedPage.dart';
import 'package:fluttertest/student/screens/auth/app_restart_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart' as app_models;
import '../models/user_role.dart';
import 'api_client.dart';
import 'token_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient();
  final TokenService _tokenService = TokenService();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Authentication state
  bool _isAuthenticated = false;
  app_models.User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // OTP state
  String? _pendingPhoneNumber;
  String? _otpSessionId;
  Timer? _otpTimer;
  int _otpTimeRemaining = 0;
  String _lastRole = 'student';
  String? _tempGoogleIdToken; // Store Google ID token until phone verification

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  app_models.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get pendingPhoneNumber => _pendingPhoneNumber;
  bool get hasOtpSession => _otpSessionId != null;
  int get otpTimeRemaining => _otpTimeRemaining;
  bool get canResendOtp => _otpTimeRemaining == 0;

  bool get needsPhoneVerification {
    return _currentUser?.phoneNumber == null ||
        _currentUser!.phoneNumber!.isEmpty;
  }

  // Initialize auth service
  Future<void> initialize() async {
    try {
      await _tokenService.initialize();

      // Check if user is already signed in with Firebase
      User? firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser != null) {
        _isAuthenticated = true;
        // Create user object from Firebase user with null-safe defaults
        _currentUser = app_models.User(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '', // Fixed: Handle null email
          name:
          firebaseUser.displayName ??
              'User', // Fixed: Handle null displayName
          phoneNumber:
          firebaseUser.phoneNumber ?? '', // Fixed: Handle null phoneNumber
          avatar: firebaseUser.photoURL ?? '', // Fixed: Handle null photoURL
          role: UserRole.student, // Default role
          isVerified: firebaseUser.emailVerified,
          joinDate: DateTime.now(),
        );
      } else if (_tokenService.isAuthenticated) {
        await loadCurrentUser();
        _isAuthenticated = _tokenService.hasValidToken;
      }

      notifyListeners();
    } catch (e) {}
  }

  // Firebase Google Sign-In (Simplified)
  Future<bool> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    try {
      _setLoading(true);
      _clearError();
      _lastRole = role.value;

      // Create user with email and password
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        _setError('Failed to create user account');
        return false;
      }

      // Update user profile with display name
      await userCredential.user!.updateDisplayName(name);
      await userCredential.user!.reload();

      // Create user object
      _currentUser = app_models.User(
        id: userCredential.user!.uid,
        email: email,
        name: name,
        phoneNumber: '',
        avatar: '',
        role: role,
        isVerified: userCredential.user!.emailVerified,
        joinDate: DateTime.now(),
      );

      // Get ID token
      final idToken = await userCredential.user!.getIdToken();
      if (idToken == null) {
        _setError('Failed to get ID token');
        return false;
      }

      // Save tokens
      await _tokenService.saveTokens(
        accessToken: idToken,
        refreshToken: userCredential.user!.refreshToken,
        expiresInSeconds: 3600,
        phoneNumber: '',
      );

      _isAuthenticated = true;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithGoogle({String role = 'student'}) async {
    try {
      _setLoading(true);
      _clearError();
      _lastRole = role;

      GoogleSignInAccount? googleUser;
      User? firebaseUser;

      if (kIsWeb) {
        // Web implementation - Fixed: Using correct web client ID from skillme-e2dd0 project
        // Web implementation - Fixed: Using correct web client ID from skillme-e2dd0 project
        const String webClientId =
            '139812309215-oaeaeb4bb51n4223gomf9mfj13mss99v.apps.googleusercontent.com';
            '139812309215-oaeaeb4bb51n4223gomf9mfj13mss99v.apps.googleusercontent.com';
        final GoogleSignIn googleSignIn = GoogleSignIn(
          clientId: webClientId,
          scopes: <String>['email', 'profile', 'openid'],
        );

        // Force account selection by signing out first
        await googleSignIn.signOut();

        googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          _setError('Google sign-in was cancelled');
          return false;
        }

        final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

        // Create Firebase credential
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Sign in to Firebase
        final UserCredential userCredential = await _firebaseAuth
            .signInWithCredential(credential);
        firebaseUser = userCredential.user;
      } else {
        // Mobile implementation
        final GoogleSignIn googleSignIn = GoogleSignIn();

        // Force account selection by signing out first
        await googleSignIn.signOut();

        googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          _setError('Google sign-in was cancelled');
          return false;
        }

        final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

        // Create Firebase credential
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Sign in to Firebase
        final UserCredential userCredential = await _firebaseAuth
            .signInWithCredential(credential);
        firebaseUser = userCredential.user;
      }

      if (firebaseUser == null) {
        _setError('Firebase authentication failed');
        return false;
      }

      // Create user object from Firebase user data with null-safe defaults
      _currentUser = app_models.User(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? '', // Fixed: Handle null email
        name:
        firebaseUser.displayName ??
            'User', // Fixed: Handle null displayName
        phoneNumber:
        firebaseUser.phoneNumber ?? '', // Fixed: Handle null phoneNumber
        avatar: firebaseUser.photoURL ?? '', // Fixed: Handle null photoURL
        role: _parseUserRole(role),
        isVerified: firebaseUser.emailVerified,
        joinDate: DateTime.now(),
      );

      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', role);

      // Fixed: Handle nullable ID token
      final idToken = await firebaseUser.getIdToken();
      if (idToken == null) {
        _setError('Failed to get ID token');
        return false;
      }

      // Don't save tokens yet - user needs to complete phone verification first
      // Store the ID token temporarily for later use after phone verification
      _tempGoogleIdToken = idToken;

      notifyListeners();
      return true;
    } catch (e) {
      String errorMessage = 'Failed to sign in with Google. Please try again.';

      // Enhanced error handling to prevent crashes
      // Enhanced error handling to prevent crashes
      if (e.toString().contains('sign_in_canceled')) {
        errorMessage = 'Google sign-in was cancelled';
      } else if (e.toString().contains('sign_in_failed')) {
        errorMessage = 'Google sign-in failed. Please check your internet connection.';
      } else if (e.toString().contains('network_error')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('firebase')) {
        errorMessage = 'Authentication service temporarily unavailable';
      } else if (e.toString().contains('PlatformException')) {
        // Handle platform-specific errors that cause crashes
        if (e.toString().contains('ApiException: 10')) {
          errorMessage = 'Configuration error. Please contact support.';
        } else if (e.toString().contains('ApiException: 7')) {
          errorMessage = 'Network error. Please check your connection.';
        } else {
          errorMessage = 'Authentication failed. Please try again.';
        }
      } else if (e.toString().contains('403')) {
        errorMessage =
            'Service temporarily unavailable. Please try again later.';
      }

      _setError(errorMessage);
      debugPrint('Google Sign-In error: $e');

      // Safely sign out without throwing additional errors
      try {
        await _signOutFromGoogle();
      } catch (signOutError) {
        debugPrint('Error during sign out: $signOutError');
      }

      // Safely sign out without throwing additional errors
      try {
        await _signOutFromGoogle();
      } catch (signOutError) {
        debugPrint('Error during sign out: $signOutError');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Sign out from Google and Firebase
  Future<void> _signOutFromGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();

      // Sign out from Firebase
      await _firebaseAuth.signOut();

      // Clear local tokens
      await _tokenService.clearTokens();

      _isAuthenticated = false;
      _currentUser = null;
      notifyListeners();
    } catch (e) {}
  }

  // Send OTP to phone number (kept for phone auth if needed)
  Future<String?> sendOtp(String phoneNumber, {String role = 'student'}) async {
    try {
      _setLoading(true);
      _clearError();

      if (!_isValidPhoneNumber(phoneNumber)) {
        _setError('Please enter a valid phone number');
        return null;
      }

      _lastRole = role;

      final response = await _apiClient.post(
        ApiConfig.sendOtp,
        data: {'phoneNumber': phoneNumber, 'role': role},
      );

      if (response.isSuccess) {
        _pendingPhoneNumber = phoneNumber;
        _otpSessionId = response.data['sessionId'] ?? 'temp_session';
        _startOtpTimer();

        final otp = response.data['data']?['otp']?.toString();
        debugPrint('OTP sent successfully to $phoneNumber, OTP: $otp');
        return otp;
      } else {
        _setError(response.error?.message ?? 'Failed to send OTP');
        return null;
      }
    } catch (e) {
      _setError('Failed to send OTP. Please try again.');
      debugPrint('Send OTP error: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Verify OTP (kept for phone auth if needed)
  Future<bool> verifyOtp(String otp) async {
    try {
      _setLoading(true);
      _clearError();

      if (_pendingPhoneNumber == null || _pendingPhoneNumber!.isEmpty) {
        _setError('No phone found for OTP. Please request a new OTP.');
        return false;
      }

      if (otp.length != ApiConfig.otpLength) {
        _setError('Please enter a valid ${ApiConfig.otpLength}-digit OTP');
        return false;
      }

      final response = await _apiClient.post(
        ApiConfig.verifyOtp,
        data: {'phoneNumber': _pendingPhoneNumber, 'otp': otp},
      );

      if (response.isSuccess) {
        final responseData = response.data;
        final data = responseData is Map<String, dynamic>
            ? (responseData['data'] as Map<String, dynamic>?) ?? {}
            : {};

        final accessToken =
            data['accessToken'] ?? data['access_token'] ?? data['token'] ?? '';
        final refreshToken = data['refreshToken'] ?? data['refresh_token'];
        final expiresIn = data['expiresIn'] ?? data['expires_in'];
        final phoneNumber = _pendingPhoneNumber!;

        if (accessToken.isNotEmpty) {
          // Use Google ID token if available (for Google Sign-In users), otherwise use phone auth token
          final finalAccessToken = _tempGoogleIdToken ?? accessToken;

          await _tokenService.saveTokens(
            accessToken: finalAccessToken,
            refreshToken: refreshToken?.toString(),
            expiresInSeconds: expiresIn is int
                ? expiresIn
                : (expiresIn is String ? int.tryParse(expiresIn) : null),
            phoneNumber: phoneNumber,
          );

          // Clear temporary Google token after saving
          _tempGoogleIdToken = null;

          // Clear temporary Google token after saving
          _tempGoogleIdToken = null;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_role', _lastRole);

          try {
            if (data['user'] != null) {
              _currentUser = app_models.User.fromMap(data['user']);
            } else {
              await loadCurrentUser();
            }
          } catch (e) {
            debugPrint('Error parsing user data: $e');
          }

          _isAuthenticated = true;
          _clearOtpSession();

          debugPrint('Authentication successful');
          notifyListeners();
          return true;
        } else {
          _setError('Authentication failed: No valid token received');
          return false;
        }
      } else {
        _setError(response.error?.message ?? 'Invalid OTP. Please try again.');
        return false;
      }
    } catch (e) {
      _setError('Failed to verify OTP. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Resend OTP
  Future<bool> resendOtp() async {
    if (_pendingPhoneNumber == null) {
      _setError('No phone number found. Please start over.');
      return false;
    }

    if (!canResendOtp) {
      _setError('Please wait before requesting a new OTP');
      return false;
    }

    final otp = await sendOtp(_pendingPhoneNumber!, role: _lastRole);
    return otp != null;
  }

  // Load current user profile
  Future<void> loadCurrentUser() async {
    try {
      final response = await _apiClient.get(ApiConfig.profile);

      if (response.isSuccess) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('data') &&
              responseData['data'] is Map<String, dynamic>) {
            final data = responseData['data'] as Map<String, dynamic>;
            if (data.containsKey('user')) {
              _currentUser = app_models.User.fromMap(data['user']);
            }
          } else if (responseData.containsKey('user')) {
            _currentUser = app_models.User.fromMap(responseData['user']);
          } else {
            _currentUser = app_models.User.fromMap(response.data);
          }
        }
      } else {
        debugPrint('Failed to load user profile: ${response.error?.message}');
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    try {
      _setLoading(true);
      _clearError();

      // Only send allowed fields to backend (phone number cannot be updated)
      final allowedFields = ['name', 'avatar', 'bio', 'address'];
      final updateData = <String, dynamic>{};

      for (final field in allowedFields) {
        if (profileData.containsKey(field) &&
            profileData[field] != null &&
            profileData[field].toString().trim().isNotEmpty) {
          updateData[field] = profileData[field];
        }
      }

      final response = await _apiClient.put(
        ApiConfig.updateProfile,
        data: updateData,
      );

      if (response.isSuccess) {
        // Backend returns user data directly, not nested under 'data'
        _currentUser = app_models.User.fromMap(
          response.data['user'] ?? response.data,
        );
        debugPrint('Profile updated successfully: ${_currentUser?.name}');
        notifyListeners();
        return true;
      } else {
        _setError(response.error?.message ?? 'Failed to update profile');
        return false;
      }
    } catch (e) {
      _setError('Failed to update profile. Please try again.');
      debugPrint('Update profile error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      _setLoading(true);

      // Sign out from Google / Firebase
      await _signOutFromGoogle();

      debugPrint('Logout successful');
      notifyListeners();
    } catch (e) {
      debugPrint('Logout error: $e');
      // Clear local state even if API call fails
      await _tokenService.clearTokens();
      await _signOutFromGoogle();
      _isAuthenticated = false;
      _currentUser = null;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Handle 401 Unauthorized from API globally
  Future<void> handleUnauthorized() async {
    try {
      await _tokenService.clearTokens();
      await _signOutFromGoogle();
      _isAuthenticated = false;
      _currentUser = null;
      _clearOtpSession();
      notifyListeners();
    } catch (e) {
      debugPrint('handleUnauthorized error: $e');
    }
  }

  // New method to explicitly save the role
  Future<void> checkAndSetRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
    _lastRole = role;
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _handleAuthError(FirebaseAuthException e) {
    String errorMessage;
    switch (e.code) {
      case 'email-already-in-use':
        errorMessage = 'An account already exists with this email address';
        break;
      case 'invalid-email':
        errorMessage = 'The email address is not valid';
        break;
      case 'operation-not-allowed':
        errorMessage = 'Email/password accounts are not enabled';
        break;
      case 'weak-password':
        errorMessage = 'The password is too weak';
        break;
      case 'user-disabled':
        errorMessage = 'This user account has been disabled';
        break;
      case 'user-not-found':
        errorMessage = 'No user found with this email';
        break;
      case 'wrong-password':
        errorMessage = 'Incorrect password';
        break;
      case 'too-many-requests':
        errorMessage = 'Too many attempts. Please try again later';
        break;
      default:
        errorMessage = 'An error occurred. Please try again';
        break;
    }
    _setError(errorMessage);
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _startOtpTimer() {
    _otpTimeRemaining = ApiConfig.otpResendDelay.inSeconds;
    _otpTimer?.cancel();

    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_otpTimeRemaining > 0) {
        _otpTimeRemaining--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void _clearOtpSession() {
    _pendingPhoneNumber = null;
    _otpSessionId = null;
    _otpTimer?.cancel();
    _otpTimeRemaining = 0;
  }

  bool _isValidPhoneNumber(String phoneNumber) {
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
    return phoneRegex.hasMatch(phoneNumber.trim());
  }

  // Get formatted time remaining for OTP
  String getFormattedOtpTime() {
    final minutes = _otpTimeRemaining ~/ 60;
    final seconds = _otpTimeRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  UserRole _parseUserRole(String role) {
    return UserRole.values.firstWhere(
          (e) => e.toString().split('.').last == role,
      orElse: () => UserRole.student,
    );
  }

  Widget getHomeScreenForRole(
      UserRole role, {
        String instructorName = 'Instructor',
      }) {
    debugPrint('Navigating to home screen for role: ${role.toString()}');
    switch (role) {
      case UserRole.student:
      // For students, go to the profile form first
        return UserProfileForm();
      case UserRole.instructor:
      // For instructors, go directly to the dashboard
        return InstructorDashboard(instructorName: instructorName);
      case UserRole.eventOrganizer:
        // Return a restart screen that will trigger app restart
        return const AppRestartScreen(); 
      case UserRole.student:
      default:
        return InterestBasedPage();
    }
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }
}

class ComingSoonPage extends StatelessWidget {
  final String roleName;
  const ComingSoonPage({super.key, required this.roleName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$roleName Page Coming Soon')),
      body: Center(
        child: Text(
          '$roleName page is under development.',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
