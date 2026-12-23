import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../core/theme/app_theme.dart';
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
            decoration: const BoxDecoration(),
            child: Stack(
              children: [
                // Floating bean particles
                Positioned.fill(
                  child: CustomPaint(
                    painter: _AuthBeansPainter(
                      animation: _bgController.value,
                      color: AppTheme.accent,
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
                              color: AppTheme.card,
                              border: Border.all(
                                color: AppTheme.accent.withValues(alpha: 0.35),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accent.withValues(alpha: 0.18),
                                  blurRadius: 32,
                                  spreadRadius: 2,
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

                        Text(
                          'LOU.',
                          style: AppFonts.heading(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.foreground,
                            letterSpacing: 6,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          (_isSignUp ? 'Create your account' : 'Welcome back')
                              .toUpperCase(),
                          style: AppFonts.label(
                            fontSize: 11,
                            color: AppTheme.mutedFg,
                            letterSpacing: 2.0,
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
                                      style: AppFonts.body(
                                        fontSize: 13,
                                        color: AppTheme.danger,
                                      ),
                                      textAlign: TextAlign.center,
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
                                    child: _isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.paper,
                                            ),
                                          )
                                        : Text(
                                            _isSignUp
                                                ? 'Create Account'
                                                : 'Sign In',
                                            style: AppFonts.button(
                                              fontSize: 16,
                                              color: AppTheme.paper,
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
                                      style: AppFonts.body(
                                        fontSize: 14,
                                        color: AppTheme.mutedFg,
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
                                        style: AppFonts.button(
                                          fontSize: 14,
                                          color: AppTheme.accent,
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
