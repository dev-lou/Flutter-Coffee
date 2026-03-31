import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _errorMessage;

  late AnimationController _entryController;
  late AnimationController _bgController;
  late Animation<double> _logoSlide;
  late Animation<double> _formFade;
  late Animation<double> _formSlide;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _logoSlide = Tween<double>(begin: -40, end: 0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    _formFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeIn),
      ),
    );

    _formSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _entryController.forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    _bgController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithEmail() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      if (_isSignUp) {
        if (_nameController.text.isEmpty) {
          setState(() {
            _errorMessage = 'Please enter your name';
            _isLoading = false;
          });
          return;
        }
        await repo.signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
        );
      } else {
        await repo.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
      if (mounted) context.go('/');
    } catch (e) {
      setState(() => _errorMessage = _friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (_emailController.text.isEmpty) {
      setState(() => _errorMessage = 'Enter your email first');
      return;
    }
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(_emailController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent')),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  String _friendlyError(String error) {
    if (error.contains('Invalid login credentials')) {
      return 'Incorrect email or password';
    }
    if (error.contains('User already registered')) {
      return 'Email already registered';
    }
    if (error.contains('Password should be at least 6 characters')) {
      return 'Password must be at least 6 characters';
    }
    if (error.contains('Email address is invalid')) {
      return 'Invalid email address';
    }
    return error
        .replaceAll('Exception: ', '')
        .replaceAll('AuthException: ', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                  Color(0xFF1A0A00),
                  Color(0xFF0D0D16),
                  Color(0xFF0D0D16),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Floating bean particles
                Positioned.fill(
                  child: CustomPaint(
                    painter: _AuthBeansPainter(
                      animation: _bgController.value,
                      color: const Color(0xFFC8860A),
                    ),
                  ),
                ),

                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.08,
                        ),

                        // Logo with slide-in
                        Transform.translate(
                          offset: Offset(0, _logoSlide.value),
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFD4941A), Color(0xFF8B4513)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFC8860A,
                                  ).withValues(alpha: 0.25),
                                  blurRadius: 30,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/logo.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'LOU.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'serif',
                            letterSpacing: 1.5,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          _isSignUp ? 'Create your account' : 'Welcome back',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 15,
                            letterSpacing: 0.5,
                          ),
                        ),

                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.05,
                        ),

                        // Form with fade+slide
                        Opacity(
                          opacity: _formFade.value,
                          child: Transform.translate(
                            offset: Offset(0, _formSlide.value),
                            child: Column(
                              children: [
                                // Google button
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: OutlinedButton.icon(
                                    onPressed: _isLoading
                                        ? null
                                        : _signInWithGoogle,
                                    icon: const Icon(
                                      Icons.g_mobiledata,
                                      size: 28,
                                    ),
                                    label: const Text('Sign in with Google'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.white.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 28),

                                // Divider
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: Colors.white.withValues(
                                          alpha: 0.08,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Text(
                                        'or continue with email',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                          fontSize: 12,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: Colors.white.withValues(
                                          alpha: 0.08,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 28),

                                // Name field
                                if (_isSignUp) ...[
                                  AuthTextField(
                                    controller: _nameController,
                                    label: 'Name',
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // Email
                                AuthTextField(
                                  controller: _emailController,
                                  label: 'Email',
                                  keyboardType: TextInputType.emailAddress,
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                const SizedBox(height: 16),

                                // Password
                                AuthTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  obscureText: true,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                ),

                                // Error
                                if (_errorMessage != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: 13,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),

                                // Forgot password
                                if (!_isSignUp)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _forgotPassword,
                                      child: Text(
                                        'Forgot password?',
                                        style: TextStyle(
                                          color: const Color(
                                            0xFFC8860A,
                                          ).withValues(alpha: 0.7),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 20),

                                // Primary button
                                SizedBox(
                                  width: double.infinity,
                                  height: 58,
                                  child: ElevatedButton(
                                    onPressed: _isLoading
                                        ? null
                                        : _signInWithEmail,
                                    style: ElevatedButton.styleFrom(
                                      shadowColor: const Color(
                                        0xFFC8860A,
                                      ).withValues(alpha: 0.3),
                                      elevation: 8,
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            _isSignUp
                                                ? 'Create Account'
                                                : 'Sign In',
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Toggle
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isSignUp
                                          ? 'Already have an account?'
                                          : "Don't have an account?",
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.4,
                                        ),
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _isSignUp = !_isSignUp;
                                          _errorMessage = null;
                                        });
                                      },
                                      child: Text(
                                        _isSignUp
                                            ? 'Sign In'
                                            : 'Create Account',
                                        style: const TextStyle(
                                          color: Color(0xFFC8860A),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.05,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AuthBeansPainter extends CustomPainter {
  final double animation;
  final Color color;
  final math.Random _rng = math.Random(99);

  _AuthBeansPainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 10; i++) {
      final baseX = _rng.nextDouble() * size.width;
      final baseY = _rng.nextDouble() * size.height;
      final speed = 0.2 + _rng.nextDouble() * 0.4;
      final scale = 0.5 + _rng.nextDouble() * 0.5;

      final x = baseX + math.sin(animation * math.pi * 2 * speed + i) * 20;
      final y = (baseY + animation * speed * 40) % (size.height + 30) - 15;

      final opacity = (0.04 + _rng.nextDouble() * 0.06).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(animation * speed * math.pi);

      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 8 * scale,
          height: 14 * scale,
        ),
        paint,
      );

      final linePaint = Paint()
        ..color = paint.color.withValues(alpha: paint.color.a * 0.5)
        ..strokeWidth = 0.5;
      canvas.drawLine(Offset(0, -5 * scale), Offset(0, 5 * scale), linePaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AuthBeansPainter old) =>
      old.animation != animation;
}
