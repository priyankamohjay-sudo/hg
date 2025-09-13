import 'package:flutter/material.dart';
import 'package:fluttertest/instructor/services/auth_service.dart';
import 'package:fluttertest/event/src/core/services/event_auth_service.dart';
import 'package:fluttertest/event/src/core/api/api_client.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_service.dart';
import 'OtpVerificationPage.dart';
import 'package:flutter/services.dart';

class PhoneLoginPage extends StatefulWidget {
  final String selectedRole; // Added parameter

  const PhoneLoginPage({
    super.key,
    this.selectedRole = 'student', // Default fallback
  });

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedRole = 'student';

  void _sendOtp(AuthService authService) async {
    if (!_formKey.currentState!.validate()) return;

    final phoneNumber = _phoneController.text.replaceAll(RegExp(r'\D'), '');

    try {
      if (_selectedRole == 'instructor') {
        // Use the instructor service for instructor role
        final result = await InstructorAuthService.sendOTP(phoneNumber);
        final otp = result['data']?['otp']?.toString();

        if (otp != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationPage(
                phoneNumber: phoneNumber,
                autoFillOtp: otp,
                role: _selectedRole,
              ),
            ),
          );
        } else {
          _showErrorSnackBar(result['message'] ?? 'Failed to send OTP. Please try again.');
        }
      } else if (_selectedRole == 'event') {
        // Use the event service for event organizer role
        final prefs = await SharedPreferences.getInstance();
        final apiClient = ApiClient(prefs);
        final eventAuthService = EventAuthService(apiClient, prefs);
        
        final response = await eventAuthService.sendOtp(phoneNumber, 'Event Organizer');
        
        if (response.success && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationPage(
                phoneNumber: phoneNumber,
                autoFillOtp: null, // Event service doesn't return OTP in response
                role: _selectedRole,
              ),
            ),
          );
        } else {
          _showErrorSnackBar(response.message ?? 'Failed to send OTP. Please try again.');
        }
      } else {
        // Use the student service for student role
        final otp = await authService.sendOtp(phoneNumber, role: _selectedRole);

        if (otp != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationPage(
                phoneNumber: phoneNumber,
                autoFillOtp: otp,
                role: _selectedRole,
              ),
            ),
          );
        } else {
          _showErrorSnackBar('Failed to send OTP. Please try again.');
        }
      }
    } catch (e) {
      print('🚨 Error sending OTP: $e');
      _showErrorSnackBar('Error: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.selectedRole; // Set from passed role
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Consumer<AuthService>(
            builder: (context, authService, child) {
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),

                    // Title
                    const Text(
                      'Enter your phone number',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      'We\'ll send you a verification code to confirm your number',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 40),

                    // Phone number input
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(15),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter your phone number',
                        prefixIcon: const Icon(Icons.phone),
                        // prefixText: '+1 ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF5F299E),
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.red,
                            width: 2,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number';
                        }
                        if (value.length < 10) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _sendOtp(authService),
                    ),
                    const SizedBox(height: 16),

                    // Error message
                    if (authService.errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red[700],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                authService.errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const Spacer(),

                    // Role selector
                    Text(
                      'Select your role',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildRoleChip('student', Icons.school),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildRoleChip(
                            'instructor',
                            Icons.person_outline,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildRoleChip(
                            'event',
                            Icons.admin_panel_settings,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Send OTP button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: authService.isLoading
                            ? null
                            : () => _sendOtp(authService),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5F299E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: authService.isLoading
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
                                'Send Verification Code',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Debug: Test Buttons
                    // Column(
                    //   children: [
                    //     Row(
                    //       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    //       children: [
                    //         TextButton(
                    //           onPressed: () {
                    //             Navigator.pushNamed(
                    //               context,
                    //               '/connectivity-test',
                    //             );
                    //           },
                    //           child: Text(
                    //             'Test Connection',
                    //             style: TextStyle(
                    //               fontSize: 10,
                    //               color: Colors.grey[600],
                    //               decoration: TextDecoration.underline,
                    //             ),
                    //           ),
                    //         ),
                    //         TextButton(
                    //           onPressed: () {
                    //             Navigator.pushNamed(
                    //               context,
                    //               '/courses-api-test',
                    //             );
                    //           },
                    //           child: Text(
                    //             'Test Courses',
                    //             style: TextStyle(
                    //               fontSize: 10,
                    //               color: Colors.grey[600],
                    //               decoration: TextDecoration.underline,
                    //             ),
                    //           ),
                    //         ),
                    //         TextButton(
                    //           onPressed: () {
                    //             Navigator.pushNamed(
                    //               context,
                    //               '/offers-api-test',
                    //             );
                    //           },
                    //           child: Text(
                    //             'Test Offers',
                    //             style: TextStyle(
                    //               fontSize: 10,
                    //               color: Colors.grey[600],
                    //               decoration: TextDecoration.underline,
                    //             ),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 8),

                    // Terms and privacy
                    Text(
                      'By continuing, you agree to our Terms of Service and Privacy Policy',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _buildRoleChip(String role, IconData icon) {
  return Builder(
    builder: (context) {
      final state = context.findAncestorStateOfType<_PhoneLoginPageState>()!;
      final isSelected = state._selectedRole == role;
      return GestureDetector(
        onTap: () => state.setState(() => state._selectedRole = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF5F299E).withAlpha(25)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? const Color(0xFF5F299E) : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? const Color(0xFF5F299E) : Colors.grey[700],
              ),
              const SizedBox(width: 6),
              Text(
                role[0].toUpperCase() + role.substring(1),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF5F299E)
                      : Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
