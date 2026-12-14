import 'package:flutter/material.dart';
import 'package:email_otp/email_otp.dart';
import 'package:timer_count_down/timer_count_down.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../../widgets/botanical_background.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isOtpSent = false;
  bool _isLoading = false;
  bool _canResend = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  EmailOTP myAuth = EmailOTP();

  bool _isValidEmail(String email) => Validators.isValidEmail(email);

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    if (_nameController.text.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar("Please fill all fields");
      return;
    }

    if (!Validators.isValidEmail(email)) {
      _showSnackBar("Invalid email format");
      return;
    }

    if (!Validators.hasMinLength(password) || 
        !Validators.hasUppercase(password) || 
        !Validators.hasDigits(password) || 
        !Validators.hasSpecialCharacters(password)) {
      _showSnackBar("Password requirements not met");
      return;
    }

    if (password != _confirmPasswordController.text) {
      _showSnackBar("Passwords do not match");
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      myAuth.setConfig(
        appEmail: "wheatguard.app@gmail.com",
        appName: "WheatGuard Security",
        userEmail: email,
        otpLength: 6,
      );

      myAuth.setSMTP(
        host: "smtp.gmail.com",
        auth: true,
        username: "wheatguard.app@gmail.com",
        password: "szja yepr zljh njxr", 
        secure: "TLS",
        port: 587,
      );

      bool result = await myAuth.sendOTP();
      if (result) {
        _showSnackBar("OTP sent! Check your Inbox or Spam folder.");
        setState(() {
          _isOtpSent = true;
          _canResend = false;
        });
      } else {
        _showSnackBar("Failed to send code.");
      }
    } catch (e) {
      _showSnackBar("Service error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.length < 6) {
      _showSnackBar("Enter the 6-digit code");
      return;
    }

    setState(() => _isLoading = true);
    try {
      bool isVerified = await myAuth.verifyOTP(otp: _otpController.text);
      if (isVerified) {
        if (!mounted) return;
        final authService = context.read<AuthService>();
        await authService.registerWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
        );
        _showSnackBar("Account created successfully!");
        if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
      } else {
        _showSnackBar("Invalid code.");
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleRegister() async {
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      final result = await authService.signInWithGoogle();
      if (result != null) {
        final exists = await authService.checkUserExists(result.user!.uid);
        if (exists) {
          await authService.signOut();
          _showSnackBar("Account already exists. Please sign in.");
        } else {
          await authService.createUserInFirestore(
            result.user!.uid,
            result.user!.displayName ?? "User",
            result.user!.email ?? "",
            'google',
            photoUrl: result.user!.photoURL,
          );
          if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
        }
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text("Join WheatGuard"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? AppTheme.goldAccent : Colors.white),
      ),
      body: BotanicalBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        if (!_isOtpSent) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: 80,
                            height: 80,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Container(
                                color: isDark ? const Color(0xFF142B1A) : Colors.white,
                                child: Transform.scale(
                                  scale: 1.6,
                                  child: Image.asset(
                                    'assets/logo/logo.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Create professional account".toUpperCase(), 
                            textAlign: TextAlign.center, 
                            style: TextStyle(
                              color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
                          ),
                          const SizedBox(height: 32),
                          _buildField(context, _nameController, "Full Name", Icons.person),
                          const SizedBox(height: 16),
                          _buildField(context, _emailController, "Email Address", Icons.email),
                          const SizedBox(height: 16),
                          _buildField(
                            context,
                            _passwordController, 
                            "Password", 
                            Icons.lock_outline, 
                            isPassword: true, 
                            obscure: _obscurePassword,
                            onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                            onChanged: (val) => setState(() {}),
                          ),
                          const SizedBox(height: 16),
                          _buildField(
                            context,
                            _confirmPasswordController, 
                            "Confirm Password", 
                            Icons.lock_reset, 
                            isPassword: true,
                            obscure: _obscureConfirmPassword,
                            onToggleObscure: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword)
                          ),
                          const SizedBox(height: 16),
                          // Password Requirements Checklist
                          _buildPasswordChecklist(),
                          const SizedBox(height: 32),
                          _isLoading 
                            ? CircularProgressIndicator(color: theme.colorScheme.primary)
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ElevatedButton(onPressed: _sendOtp, child: const Text("SEND VERIFICATION CODE")),
                                  const SizedBox(height: 24),
                                  Center(child: Text("OR", style: TextStyle(color: isDark ? Colors.grey : Colors.grey[600]))),
                                  const SizedBox(height: 24),
                                  OutlinedButton.icon(
                                    onPressed: _googleRegister,
                                    icon: const Icon(FontAwesomeIcons.google, size: 18),
                                    label: const Text("Continue with Google"),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: isDark ? Colors.white : theme.colorScheme.primary,
                                      side: BorderSide(color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ],
                              ),
                        ] else ...[
                          const SizedBox(height: 40),
                          Icon(Icons.mark_email_read, size: 80, color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary),
                          const SizedBox(height: 24),
                          const Text("Verify Your Identity", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text("Code sent to: ${_emailController.text}", style: TextStyle(color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary), textAlign: TextAlign.center),
                          const SizedBox(height: 32),
                          _buildField(context, _otpController, "Enter 6-Digit Code", Icons.security, isNumber: true),
                          const SizedBox(height: 32),
                          _isLoading
                            ? CircularProgressIndicator(color: theme.colorScheme.primary)
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ElevatedButton(onPressed: _verifyOtp, child: const Text("VERIFY & REGISTER")),
                                  if (_canResend)
                                    TextButton(onPressed: _sendOtp, child: const Text("Resend Code"))
                                  else ...[
                                    const SizedBox(height: 16),
                                    Countdown(
                                      seconds: 60,
                                      build: (_, double time) => Text("Resend available in ${time.toInt()}s", textAlign: TextAlign.center, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                                      onFinished: () => setState(() => _canResend = true),
                                    ),
                                  ],
                                ],
                              ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context, TextEditingController ctrl, String label, IconData icon, {bool isPassword = false, bool isNumber = false, bool obscure = false, VoidCallback? onToggleObscure, Function(String)? onChanged}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.glassWhite : Colors.white.withOpacity(0.6), 
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : theme.colorScheme.primary.withOpacity(0.1)),
      ),
      child: TextField(
        controller: ctrl,
        onChanged: onChanged,
        obscureText: isPassword ? obscure : false,
        keyboardType: isNumber ? TextInputType.number : (label.contains("Email") ? TextInputType.emailAddress : TextInputType.text),
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary),
          prefixIcon: Icon(icon, color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary),
          suffixIcon: isPassword 
            ? IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: isDark ? Colors.white38 : Colors.black38),
                onPressed: onToggleObscure,
              )
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildPasswordChecklist() {
    final p = _passwordController.text;
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _RequirementChip(label: "8+ Chars", isMet: Validators.hasMinLength(p))),
            const SizedBox(width: 8),
            Expanded(child: _RequirementChip(label: "Uppercase", isMet: Validators.hasUppercase(p))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _RequirementChip(label: "Number", isMet: Validators.hasDigits(p))),
            const SizedBox(width: 8),
            Expanded(child: _RequirementChip(label: "Symbol", isMet: Validators.hasSpecialCharacters(p))),
          ],
        ),
      ],
    );
  }
}

class _RequirementChip extends StatelessWidget {
  final String label;
  final bool isMet;
  const _RequirementChip({required this.label, required this.isMet});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: isMet ? Colors.greenAccent.withOpacity(0.1) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isMet ? Colors.greenAccent.withOpacity(0.5) : Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isMet ? Icons.check_circle : Icons.circle_outlined, 
               color: isMet ? Colors.greenAccent : Colors.white24, size: 14),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: isMet ? Colors.greenAccent : Colors.white38, fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
