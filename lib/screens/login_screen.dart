import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/custom_text_field.dart';

/// Mobile application login screen with vibrant purple top header,
/// rounded white content card, outlined inputs, and social login.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      AppRouter.isLoggedIn = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Text('Login successful!'),
            ],
          ),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );

      // Navigate to profile setup screen upon successful login
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          context.go('/profile-setup');
        }
      });
    } else {
      // Show error notification when login fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 10),
              Text('Login failed.'),
            ],
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _handleGoogleLogin() {
    AppRouter.isLoggedIn = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white),
            SizedBox(width: 10),
            Text('Google login successful! Proceeding to profile setup...'),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        context.go('/profile-setup');
      }
    });
  }

  void _handleForgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.mark_email_read_outlined, color: Colors.white),
            SizedBox(width: 10),
            Text('Password reset link sent to your email.'),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;

    return Scaffold(
      backgroundColor: AppColors.primaryPurple,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top portion: Solid vibrant purple background
            Container(
              width: double.infinity,
              color: AppColors.primaryPurple,
              padding: EdgeInsets.only(
                top: topPadding + 36,
                bottom: 40,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circular profile icon placeholder
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.4),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 44,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bold white text "Welcome back!"
                  Text(
                    'Welcome back!',
                    style: AppTypography.heading1.copyWith(
                      color: AppColors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Smaller subtitle "Login to continue your health journey"
                  Text(
                    'Login to continue your health journey',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // White content card with heavily rounded top corners
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: mediaQuery.size.height - (topPadding + 220),
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(36),
                  topRight: Radius.circular(36),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Email address field with dark label above
                    CustomTextField(
                      label: 'Email address',
                      hintText: 'Enter your email',
                      prefixIcon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email address';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Password field with dark label above, lock on left, eye on right
                    CustomTextField(
                      label: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.primaryPurple,
                          size: 22,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // Right-aligned purple text link "Forgot password?"
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: _handleForgotPassword,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 2,
                          ),
                          child: Text(
                            'Forgot password?',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Large, full-width purple button with bold white text "LOGIN"
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          foregroundColor: AppColors.white,
                          elevation: 3,
                          shadowColor: AppColors.purpleShadow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'LOGIN',
                          style: AppTypography.buttonText.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Horizontal line separator text "OR"
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: AppColors.borderColor,
                            thickness: 1.2,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OR',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            color: AppColors.borderColor,
                            thickness: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Outlined social login button (white background with purple text and icon) reading "Continue with Google"
                    SizedBox(
                      height: 56,
                      child: OutlinedButton(
                        onPressed: _handleGoogleLogin,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primaryPurple,
                          side: const BorderSide(
                            color: AppColors.primaryPurple,
                            width: 1.8,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Custom Purple Google Icon
                            CustomPaint(
                              size: const Size(22, 22),
                              painter: _PurpleGoogleLogoPainter(
                                color: AppColors.primaryPurple,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Continue with Google',
                              style: AppTypography.buttonText.copyWith(
                                color: AppColors.primaryPurple,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Footer text "Don't have an account? Sign up" with "Sign up" in a clickable purple
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.push('/signup');
                          },
                          child: Text(
                            'Sign up',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter for rendering authentic Google 'G' icon in purple color
class _PurpleGoogleLogoPainter extends CustomPainter {
  final Color color;

  _PurpleGoogleLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;

    final path = Path();
    path.moveTo(22.56 * scaleX, 12.25 * scaleY);
    path.cubicTo(22.56 * scaleX, 11.47 * scaleY, 22.49 * scaleX, 10.72 * scaleY, 22.36 * scaleX, 10.0 * scaleY);
    path.lineTo(12.0 * scaleX, 10.0 * scaleY);
    path.lineTo(12.0 * scaleX, 14.26 * scaleY);
    path.lineTo(17.92 * scaleX, 14.26 * scaleY);
    path.cubicTo(17.67 * scaleX, 15.63 * scaleY, 16.89 * scaleX, 16.79 * scaleY, 15.73 * scaleX, 17.57 * scaleY);
    path.lineTo(15.73 * scaleX, 20.34 * scaleY);
    path.lineTo(19.27 * scaleX, 20.34 * scaleY);
    path.cubicTo(21.34 * scaleX, 18.43 * scaleY, 22.56 * scaleX, 15.6 * scaleY, 22.56 * scaleX, 12.25 * scaleY);
    path.close();

    path.moveTo(12.0 * scaleX, 23.0 * scaleY);
    path.cubicTo(14.97 * scaleX, 23.0 * scaleY, 17.46 * scaleX, 22.02 * scaleY, 19.27 * scaleX, 20.34 * scaleY);
    path.lineTo(15.73 * scaleX, 17.57 * scaleY);
    path.cubicTo(14.75 * scaleX, 18.23 * scaleY, 13.48 * scaleX, 18.63 * scaleY, 12.0 * scaleX, 18.63 * scaleY);
    path.cubicTo(9.14 * scaleX, 18.63 * scaleY, 6.71 * scaleX, 16.7 * scaleY, 5.84 * scaleX, 14.1 * scaleY);
    path.lineTo(2.18 * scaleX, 14.1 * scaleY);
    path.lineTo(2.18 * scaleX, 16.94 * scaleY);
    path.cubicTo(3.99 * scaleX, 20.53 * scaleY, 7.7 * scaleX, 23.0 * scaleY, 12.0 * scaleX, 23.0 * scaleY);
    path.close();

    path.moveTo(5.84 * scaleX, 14.1 * scaleY);
    path.cubicTo(5.62 * scaleX, 13.44 * scaleY, 5.5 * scaleX, 12.73 * scaleY, 5.5 * scaleX, 12.0 * scaleY);
    path.cubicTo(5.5 * scaleX, 11.27 * scaleY, 5.62 * scaleX, 10.56 * scaleY, 5.84 * scaleX, 9.9 * scaleY);
    path.lineTo(5.84 * scaleX, 7.06 * scaleY);
    path.lineTo(2.18 * scaleX, 7.06 * scaleY);
    path.cubicTo(1.43 * scaleX, 8.55 * scaleY, 1.0 * scaleX, 10.22 * scaleY, 1.0 * scaleX, 12.0 * scaleY);
    path.cubicTo(1.0 * scaleX, 13.78 * scaleY, 1.43 * scaleX, 15.45 * scaleY, 2.18 * scaleX, 16.94 * scaleY);
    path.lineTo(5.84 * scaleX, 14.1 * scaleY);
    path.close();

    path.moveTo(12.0 * scaleX, 5.38 * scaleY);
    path.cubicTo(13.62 * scaleX, 5.38 * scaleY, 15.06 * scaleX, 5.94 * scaleY, 16.21 * scaleX, 7.03 * scaleY);
    path.lineTo(19.35 * scaleX, 3.89 * scaleY);
    path.cubicTo(17.45 * scaleX, 2.12 * scaleY, 14.97 * scaleX, 1.0 * scaleY, 12.0 * scaleX, 1.0 * scaleY);
    path.cubicTo(7.7 * scaleX, 1.0 * scaleY, 3.99 * scaleX, 3.47 * scaleY, 2.18 * scaleX, 7.06 * scaleY);
    path.lineTo(5.84 * scaleX, 9.9 * scaleY);
    path.cubicTo(6.71 * scaleX, 7.3 * scaleY, 9.14 * scaleX, 5.38 * scaleY, 12.0 * scaleX, 5.38 * scaleY);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PurpleGoogleLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

