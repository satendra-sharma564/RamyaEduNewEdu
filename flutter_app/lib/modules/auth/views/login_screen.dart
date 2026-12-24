import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/dio_client.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController controller = Get.put(AuthController());

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _warmUpBackend();
  }

  Future<void> _warmUpBackend() async {
    try {
      await DioClient.instance.get('/api/health');
    } catch (_) {
      // Best-effort warmup so Render free-tier cold start begins early.
    }
  }

  static const Color primaryBlue = Color(0xFF0755C9);
  static const Color darkBlue = Color(0xFF082D69);
  static const Color accentYellow = Color(0xFFFFC928);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await controller.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Get.snackbar(
        'Login Successful',
        'Welcome to RamyaEdu!',
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
      );

      // Dashboard navigation will be handled
      // through the authentication guard.
    } else {
      Get.snackbar(
        'Login Failed',
        controller.errorMessage.value,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }

  // Future<void> _forgotPassword() async {
  //   if (!_formKey.currentState!.validate()) {
  //     // Validate email separately; password is not required.
  //     final email = _emailController.text.trim();

  //     if (!GetUtils.isEmail(email)) {
  //       Get.snackbar(
  //         'Invalid Email',
  //         'Please enter your registered email address.',
  //       );
  //       return;
  //     }
  //   }

  //   final email = _emailController.text.trim();

  //   if (!GetUtils.isEmail(email)) {
  //     Get.snackbar(
  //       'Invalid Email',
  //       'Please enter a valid email address.',
  //     );
  //     return;
  //   }

  //   final success = await controller.forgotPassword(email: email);

  //   if (!mounted) return;

  //   if (success) {
  //     Get.snackbar(
  //       'Email Sent',
  //       'Password reset link has been sent to $email',
  //       backgroundColor: Colors.green.shade600,
  //       colorText: Colors.white,
  //     );
  //   } else {
  //     Get.snackbar(
  //       'Failed',
  //       controller.errorMessage.value,
  //       backgroundColor: Colors.red.shade600,
  //       colorText: Colors.white,
  //     );
  //   }
  // }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        'Invalid Email',
        'Please enter a valid email address first.',
      );
      return;
    }

    final success = await controller.forgotPassword(email: email);

    if (!mounted) return;

    Get.snackbar(
      success ? 'Email Sent' : 'Failed',
      success
          ? 'Password reset link sent to $email'
          : controller.errorMessage.value,
      backgroundColor: success ? Colors.green.shade600 : Colors.red.shade600,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            return Center(
              child: Container(
                width: 1450,
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isDesktop)
                      Expanded(
                        flex: 5,
                        child: _buildBrandPanel(),
                      ),
                    Expanded(
                      flex: 6,
                      child: _buildLoginPanel(isDesktop),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandPanel() {
    return Container(
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF063A91),
            Color(0xFF0876E8),
            Color(0xFF45B6F5),
          ],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.school_rounded,
                  color: accentYellow,
                  size: 46,
                ),
                SizedBox(width: 12),
                Text(
                  'Ramya',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Edu',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: accentYellow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.only(left: 58),
              child: Text(
                'SCHOOL ERP',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Smart School Management\nfor a Brighter Future',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            _feature(Icons.groups_rounded, 'Student Management'),
            _feature(Icons.person_outline, 'Teacher Management'),
            _feature(Icons.analytics_outlined, 'Academic Reports'),
            _feature(Icons.calendar_month, 'Attendance Tracking'),
            _feature(Icons.description_outlined, 'School Documents'),
            const SizedBox(height: 12),
            const Text(
              'Educate  •  Empower  •  Excel',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: Colors.white.withOpacity(0.18),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPanel(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 55 : 28,
        vertical: 45,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isDesktop) ...[
                const Icon(
                  Icons.school_rounded,
                  color: primaryBlue,
                  size: 55,
                ),
                const SizedBox(height: 10),
                const Text(
                  'RamyaEdu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(height: 35),
              ],
              const Text(
                'Welcome to RamyaEdu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Sign in to your School ERP Account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blueGrey.shade500,
                ),
              ),
              const SizedBox(height: 42),
              _buildLabel('Email Address'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(
                  hint: 'Enter your email address',
                  icon: Icons.email_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email address is required';
                  }

                  if (!GetUtils.isEmail(value.trim())) {
                    return 'Enter a valid email address';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 24),
              _buildLabel('Password'),
              const SizedBox(height: 9),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration(
                  hint: 'Enter your password',
                  icon: Icons.lock_outline,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    activeColor: primaryBlue,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                  ),
                  const Text('Remember Me'),
                  const Spacer(),
                  // TextButton(
                  //   onPressed: () {
                  //     Get.snackbar(
                  //       'Forgot Password',
                  //       'Please contact your school administrator.',
                  //     );
                  //   },
                  //   child: const Text('Forgot Password?'),
                  // ),
                  TextButton(
                    onPressed:
                        controller.isLoading.value ? null : _forgotPassword,
                    child: const Text('Forgot Password?'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Obx(
                () => SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.login_rounded),
                              SizedBox(width: 12),
                              Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Secure School Management Platform',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey.shade400,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 55),
              Text(
                '© 2026 RamyaEdu. All rights reserved.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey.shade400,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: darkBlue,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: primaryBlue),
      filled: true,
      fillColor: const Color(0xFFF8FAFE),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE4F2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE4F2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }
}
