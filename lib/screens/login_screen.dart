import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'student_dash.dart';
import 'teacher_dash.dart';

class MockLoginScreen extends StatefulWidget {
  const MockLoginScreen({super.key});

  @override
  State<MockLoginScreen> createState() => _MockLoginScreenState();
}

class _MockLoginScreenState extends State<MockLoginScreen> {
  String selectedRole = 'student';
  String currentLang = 'bn';
  bool isSignUp = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  final _authService = AuthService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _teacherCodeController = TextEditingController();

  String txt(String key) {
    final values = {
      'email': {'bn': 'ইমেল', 'en': 'Email'},
      'password': {'bn': 'পাসওয়ার্ড', 'en': 'Password'},
      'name': {'bn': 'সম্পূর্ণ নাম', 'en': 'Full Name'},
      'teacherCode': {'bn': 'শিক্ষক কোড', 'en': 'Teacher Code'},
      'signin': {'bn': 'সাইন ইন করুন', 'en': 'Sign In'},
      'signup': {'bn': 'অ্যাকাউন্ট তৈরি করুন', 'en': 'Create Account'},
      'forgot': {'bn': 'পাসওয়ার্ড ভুলে গেছেন?', 'en': 'Forgot Password?'},
      'switchSignup': {'bn': 'নতুন ব্যবহারকারী? রেজিস্টার করুন', 'en': 'New user? Register'},
      'switchSignin': {'bn': 'ইতিমধ্যে অ্যাকাউন্ট আছে? সাইন ইন', 'en': 'Already have account? Sign In'},
    };

    return values[key]?[currentLang] ?? '';
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMsg('Please enter email and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final appUser = await _authService.signIn(
        email: email,
        password: password,
      );

      if (!mounted) return;

      _openDashboard(appUser.role);
    } on FirebaseAuthException catch (e) {
      _showMsg(_authMessage(e));
    } catch (e) {
      _showMsg('Unable to sign in');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final teacherCode = _teacherCodeController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMsg('Please fill all fields');
      return;
    }

    if (selectedRole == 'teacher' && teacherCode.isEmpty) {
      _showMsg('Please enter teacher code');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final appUser = await _authService.register(
        email: email,
        password: password,
        role: selectedRole,
        displayName: name,
        teacherCode: teacherCode,
      );

      if (!mounted) return;

      _openDashboard(appUser.role);
    } on FirebaseAuthException catch (e) {
      _showMsg(_authMessage(e));
    } catch (e) {
      _showMsg('Unable to create account');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final teacherCode = _teacherCodeController.text.trim();

    if (selectedRole == 'teacher' && teacherCode.isEmpty) {
      _showMsg('Please enter teacher code');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final appUser = await _authService.signInWithGoogle(
        role: selectedRole,
        teacherCode: teacherCode,
      );

      if (!mounted) return;

      _openDashboard(appUser.role);
    } on FirebaseAuthException catch (e) {
      _showMsg('${_authMessage(e)} (${e.code})');
    } catch (error) {
      _showMsg('Google sign in failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMsg('Please enter email first');
      return;
    }

    try {
      await _authService.sendPasswordReset(email);
      _showMsg('If this email is registered, a reset link has been sent');
    } on FirebaseAuthException catch (e) {
      _showMsg('${_authMessage(e)} (${e.code})');
    } catch (_) {
      _showMsg('Unable to send reset email. Please check the email address');
    }
  }

  void _openDashboard(String role) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => role == 'teacher'
            ? const MockTeacherDashboard()
            : const MockStudentDashboard(),
      ),
      (_) => false,
    );
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect';
      case 'email-already-in-use':
        return 'This email already has an account. Please sign in instead';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'network-request-failed':
        return 'Network problem. Please check internet and try again';
      case 'popup-closed-by-user':
      case 'canceled':
        return 'Google sign in was cancelled';
      default:
        return e.message ?? 'Authentication failed';
    }
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _teacherCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'lib/assets/school_bg.png',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Container(color: Colors.white.withValues(alpha: 0.45)),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                child: Column(
                  children: [
                    const Text(
                      'গাঙ্গুলীডাঙ্গা অবৈতনিক প্রাথমিক বিদ্যালয়',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Gangulidanga Free Primary School',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _languageButton('বাংলা', 'bn'),
                        const SizedBox(width: 12),
                        _languageButton('English', 'en'),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Container(
                      constraints: const BoxConstraints(maxWidth: 460),
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4FFF7).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            isSignUp
                                ? 'Student / Teacher Sign Up'
                                : 'Student / Teacher Sign In',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 18),

                          Row(
                            children: [
                              Expanded(child: _roleButton('Student', 'student')),
                              const SizedBox(width: 8),
                              Expanded(child: _roleButton('Teacher', 'teacher')),
                            ],
                          ),

                          const SizedBox(height: 18),

                          if (isSignUp) ...[
                            _input(
                              controller: _nameController,
                              hint: txt('name'),
                              icon: Icons.person,
                            ),
                            const SizedBox(height: 14),
                          ],

                          _input(
                            controller: _emailController,
                            hint: txt('email'),
                            icon: Icons.email,
                          ),

                          const SizedBox(height: 14),

                          _input(
                            controller: _passwordController,
                            hint: txt('password'),
                            icon: Icons.lock,
                            isPassword: true,
                          ),

                          if (isSignUp && selectedRole == 'teacher') ...[
                            const SizedBox(height: 14),
                            _input(
                              controller: _teacherCodeController,
                              hint: txt('teacherCode'),
                              icon: Icons.verified_user,
                            ),
                          ],

                          if (!isSignUp && selectedRole == 'teacher') ...[
                            const SizedBox(height: 14),
                            _input(
                              controller: _teacherCodeController,
                              hint: txt('teacherCode'),
                              icon: Icons.verified_user,
                            ),
                          ],

                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : isSignUp
                                      ? _handleRegister
                                      : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF075817),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                _isLoading
                                    ? 'Please wait...'
                                    : isSignUp
                                        ? txt('signup')
                                        : txt('signin'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed:
                                  _isLoading ? null : _handleGoogleSignIn,
                              icon: const Icon(Icons.login),
                              label: const Text(
                                'Continue with Google',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF075817),
                                side: const BorderSide(
                                  color: Color(0xFF075817),
                                  width: 1.4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          if (!isSignUp)
                            TextButton(
                              onPressed: _isLoading ? null : _handleForgotPassword,
                              child: Text(
                                txt('forgot'),
                                style: const TextStyle(
                                  color: Colors.black,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),

                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    setState(() {
                                      isSignUp = !isSignUp;
                                    });
                                  },
                            child: Text(
                              isSignUp
                                  ? txt('switchSignin')
                                  : txt('switchSignup'),
                              style: const TextStyle(
                                color: Colors.black,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? _obscurePassword : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF075817)),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _languageButton(String title, String value) {
    final active = currentLang == value;

    return GestureDetector(
      onTap: () => setState(() => currentLang = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF075817) : Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: active ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _roleButton(String title, String value) {
    final active = selectedRole == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = value;
          _teacherCodeController.clear();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF075817) : Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
