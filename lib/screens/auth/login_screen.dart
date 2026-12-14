import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/botanical_background.dart';
import 'register_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar("Please fill all fields");
      return;
    }
    if (!Validators.isValidEmail(email)) {
      _showSnackBar("Invalid email format");
      return;
    }
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      await authService.loginWithEmail(
        email,
        _passwordController.text.trim(),
      );
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      final result = await authService.signInWithGoogle();
      if (result != null) {
        final exists = await authService.checkUserExists(result.user!.uid);
        if (!exists) {
          await authService.signOut();
          _showSnackBar("No WheatGuard account found. Please sign up first.");
        } else {
          final userData = await authService.getUserData(result.user!.uid);
          if (userData?.status == 'banned') {
            await authService.signOut();
            _showSnackBar("This account has been permanently terminated.");
          }
        }
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showForgotPasswordDialog() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final emailController = TextEditingController(text: _emailController.text);
    bool isResetting = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: theme.cardColor,
            surfaceTintColor: Colors.transparent,
            scrollable: true,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              "Reset Password", 
              style: TextStyle(color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, fontWeight: FontWeight.bold)
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Enter your email and we'll send a secure link to reset your password.",
                  style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 13),
                ),
                const SizedBox(height: 24),
                _buildGlassTextField(
                  context: context,
                  controller: emailController,
                  label: 'Email Address',
                  icon: Icons.email,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isResetting ? null : () => Navigator.pop(context),
                child: Text("CANCEL", style: TextStyle(color: isDark ? AppTheme.sageGreen : Colors.grey)),
              ),
              ElevatedButton(
                onPressed: isResetting ? null : () async {
                  final email = emailController.text.trim();
                  if (email.isEmpty || !Validators.isValidEmail(email)) {
                    _showSnackBar("Please enter a valid email");
                    return;
                  }

                  setDialogState(() => isResetting = true);
                  try {
                    await context.read<AuthService>().sendPasswordResetEmail(email);
                    if (context.mounted) {
                      Navigator.pop(context);
                      _showResetSuccessDialog(email);
                    }
                  } catch (e) {
                    setDialogState(() => isResetting = false);
                    _showSnackBar(e.toString());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child: isResetting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text("SEND LINK"),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showResetSuccessDialog(String email) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mark_email_read_outlined, color: theme.colorScheme.primary, size: 60),
            const SizedBox(height: 24),
            Text(
              "Email Sent!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              "A secure password reset link has been sent to $email. Please check your inbox and spam folder.",
              textAlign: TextAlign.center,
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
              child: const Text("GOT IT"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 32),
                        Center(
                          child: Container(
                            width: 90,
                            height: 90,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Container(
                                color: isDark ? const Color(0xFF142B1A) : Colors.white,
                                child: Transform.scale(
                                  scale: 1.6, // Increased to hide white/checkered borders in the asset
                                  child: Image.asset(
                                    'assets/logo/logo.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            'WheatGuard',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                              letterSpacing: 1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            'Professional Crop Health Assistant'.toUpperCase(),
                            style: TextStyle(
                              color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary.withOpacity(0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 48),
                        _buildGlassTextField(
                          context: context,
                          controller: _emailController,
                          label: 'Email',
                          icon: Icons.email,
                        ),
                        const SizedBox(height: 16),
                        _buildGlassTextField(
                          context: context,
                          controller: _passwordController,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          isPassword: true,
                          obscure: _obscurePassword,
                          onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _showForgotPasswordDialog,
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _isLoading
                            ? Center(child: CircularProgressIndicator(color: theme.colorScheme.primary))
                            : ElevatedButton(
                                onPressed: _login,
                                child: const Text('SIGN IN'),
                              ),
                        const SizedBox(height: 16),
                        Center(child: Text("OR", style: TextStyle(color: isDark ? Colors.grey[600] : Colors.grey[500]))),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: _googleSignIn,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white : theme.colorScheme.primary,
                            side: BorderSide(color: isDark ? AppTheme.sageGreen : theme.colorScheme.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FontAwesomeIcons.google, size: 18),
                              SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'Continue with Google',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text("Need a professional account? ", style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                              child: Text(
                                "Sign Up",
                                style: TextStyle(color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildGlassTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggleObscure,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.glassWhite : Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : theme.colorScheme.primary.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? obscure : false,
        keyboardType: label.contains('Email') ? TextInputType.emailAddress : TextInputType.text,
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
}
