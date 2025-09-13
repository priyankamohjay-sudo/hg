import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertest/instructor/pages/instructor_dashboard.dart';
import 'package:fluttertest/instructor/services/auth_service.dart';
import 'package:fluttertest/instructor/widgets/instructor_wrapper.dart';
import 'package:fluttertest/event/src/core/services/event_auth_service.dart';
import 'package:fluttertest/event/src/core/api/api_client.dart' as event_api;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_service.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_client.dart';
import '../../config/api_config.dart';
import '../../models/user_role.dart';
import 'package:fluttertest/event/src/features/presentation/home_page.dart' as event_home;
import 'package:fluttertest/event/main_event.dart' show MainPage;

class OtpVerificationPage extends StatefulWidget {
  final String phoneNumber;
  final String? autoFillOtp;
  final String role; // <-- Add this

  const OtpVerificationPage({
    required this.phoneNumber,
    this.autoFillOtp,
    this.role = 'student', // <-- Default to student
    super.key,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get _otpCode {
    return _otpControllers.map((controller) => controller.text).join();
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Auto-verify when all digits are entered
    if (_otpCode.length == 6) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCode.length != 6) {
      setState(() {
        _errorMessage = 'Please enter complete OTP';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.role == 'instructor') {
        // Use instructor API for OTP verification
        final result = await InstructorAuthService.verifyOTP(
          widget.phoneNumber,
          _otpCode,
        );

        if (result['success'] == true && mounted) {
          String instructorName = 'Instructor';
          if (result['data'] != null &&
              result['data']['user'] != null &&
              result['data']['user']['name'] != null) {
            instructorName = result['data']['user']['name'];
          }

          // Navigate to instructor dashboard using named route
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/instructordashboard',
            (route) => false,
            arguments: instructorName,
          );
          return;
        } else {
          setState(() {
            _errorMessage = result['message'] ?? 'Invalid OTP';
          });
          return;
        }
      }

      if (widget.role == 'event') {
        // Use event auth service for event organizer OTP verification
        final prefs = await SharedPreferences.getInstance();
        final apiClient = event_api.ApiClient(prefs);
        final eventAuthService = EventAuthService(apiClient, prefs);
        
        try {
          final response = await eventAuthService.verifyOtp(widget.phoneNumber, _otpCode);
          
          if (response.success && mounted) {
            // Navigate directly to event home page
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainPage()),
              (route) => false,
            );
            return;
          } else {
            setState(() {
              _errorMessage = response.message ?? 'Invalid OTP';
            });
            return;
          }
        } catch (e) {
          setState(() {
            _errorMessage = 'Verification failed. Please try again.';
          });
          return;
        }
      }

      // --- Student logic (existing) ---
      final authService = Provider.of<AuthService>(context, listen: false);
      final success = await authService.verifyOtp(_otpCode);

      if (success && mounted) {
        final userRole = authService.currentUser?.role ?? UserRole.student;
        final instructorName = authService.currentUser?.name ?? 'Instructor';

        if (userRole == UserRole.instructor) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/instructordashboard',
            (route) => false,
            arguments: instructorName,
          );
          return;
        }

        // Existing student logic
        final user = authService.currentUser;
        final hasStudentId =
            (user?.studentId != null && user!.studentId!.isNotEmpty);

        // If no student ID, go to profile form (new user)
        if (!hasStudentId) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/userprofileform',
            (route) => false,
          );
          return;
        }

        // Check if user is returning after generating student ID
        try {
          final client = ApiClient();
          final resp = await client.get<Map<String, dynamic>>(
            ApiConfig.interestsStatus,
          );
          
          // Debug logging - focused output
          print('=== INTERESTS DEBUG ===');
          print('API Success: ${resp.isSuccess}');
          print('Has data: ${resp.data != null}');
          if (resp.data != null) {
            print('Data keys: ${resp.data!.keys.toList()}');
            if (resp.data!.containsKey('data')) {
              print('Inner data: ${resp.data!['data']}');
            }
          }
          
          final isInterestsSet =
              resp.isSuccess &&
              resp.data != null &&
              (resp.data!['data']?['isInterestsSet'] == true);
              
          print('Final isInterestsSet: $isInterestsSet');
          print('====================');

          if (isInterestsSet) {
            // Existing user with interests set - go to HomePage
            print('Navigating to dashboard - interests are set');
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/dashboard',
              (route) => false,
            );
          } else {
            // User has student ID but no interests set
            // This could be a new user or returning user who closed app
            print('Navigating to interest page - interests not set');
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/interestpage',
              (route) => false,
            );
          }
        } catch (e) {
          // If interests status check fails, assume new user needs to set interests
          print('Error checking interests status: $e');
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/interestpage',
            (route) => false,
          );
        }
      } else {
        setState(() {
          _errorMessage = authService.errorMessage ?? 'Invalid OTP';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verification failed. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resendOtp() async {
    try {
      if (widget.role == 'instructor') {
        // Use instructor API for resending OTP
        final result = await InstructorAuthService.sendOTP(widget.phoneNumber);
        
        if (result['success'] == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception(result['message'] ?? 'Failed to send OTP');
        }
      } else if (widget.role == 'event') {
        // Use event auth service for resending OTP
        final prefs = await SharedPreferences.getInstance();
        final apiClient = event_api.ApiClient(prefs);
        final eventAuthService = EventAuthService(apiClient, prefs);
        
        final response = await eventAuthService.sendOtp(widget.phoneNumber, 'Event Organizer');
        
        if (response.success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception(response.message ?? 'Failed to send OTP');
        }
      } else {
        // Use student auth service for resending OTP
        final authService = Provider.of<AuthService>(context, listen: false);
        await authService.sendOtp(widget.phoneNumber);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend OTP: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Auto-fill OTP if provided
    if (widget.autoFillOtp != null && widget.autoFillOtp!.length == 6) {
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = widget.autoFillOtp![i];
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _verifyOtp();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Title
              Text(
                'Verify Phone Number',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                'Enter the 6-digit code sent to\n${widget.phoneNumber}',
                style: TextStyle(
                  fontSize: 16,
                  color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 40),

              // OTP Input Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    height: 55,
                    child: TextFormField(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: isDarkMode
                            ? const Color(0xFF2D2D2D)
                            : Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode ? Colors.grey[600]! : Colors.grey,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDarkMode
                                ? Colors.grey[600]!
                                : Colors.black,
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF5F299E),
                            width: 2,
                          ),
                        ),
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) => _onOtpChanged(index, value),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 20),

              // Error Message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withAlpha(76)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              const SizedBox(height: 10),

              // Verify Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5F299E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // Resend OTP
              Center(
                child: Consumer<AuthService>(
                  builder: (context, authService, child) {
                    return TextButton(
                      onPressed: authService.canResendOtp ? _resendOtp : null,
                      child: Text(
                        authService.canResendOtp
                            ? 'Resend OTP'
                            : 'Resend in ${authService.otpTimeRemaining}s',
                        style: TextStyle(
                          color: authService.canResendOtp
                              ? const Color(0xFF5F299E)
                              : Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              // Help Text
              Center(
                child: Text(
                  'Didn\'t receive the code? Check your SMS or try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Role selection removed per requirement
}
