import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Import to reuse TopographicPainter
import 'mock_data.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _obscurePassword = true;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both username and password.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (password != '123456') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect password.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    String role = '';
    final usernameLower = username.toLowerCase();
    if (usernameLower == 'superadmin') {
      role = 'Administrator';
    } else if (usernameLower == 'admin') {
      role = 'Data Entry';
    } else if (usernameLower == 'user') {
      role = 'View-Only';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No role configured for user "$username".'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Set user session in singleton manager
    MockDataManager().login(usernameLower, role);
    widget.onLoginSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = true; // Force dark mode styling on Login screen

    // Theme-specific colors
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final topographicColor = isDark ? const Color(0xFF81C784).withOpacity(0.025) : const Color(0xFF0C5A32).withOpacity(0.06);
    final spotlightColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.35) : const Color(0xFF81C784).withOpacity(0.18);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtitleColor = isDark ? Colors.white.withOpacity(0.85) : const Color(0xFF0C5A32).withOpacity(0.8);
    final goldSeparator = isDark ? const Color(0xFFFFD700) : const Color(0xFFB58A1B);
    final footerColor = isDark ? Colors.white.withOpacity(0.4) : const Color(0xFF0C5A32).withOpacity(0.5);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // 1. Dynamic Topographic background
          CustomPaint(
            size: Size(size.width, size.height),
            painter: TopographicPainter(
              animationValue: 0.25,
            ),
          ),

          // 2. Spotlight gradient from top center
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.4,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.0,
                  colors: [
                    spotlightColor,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // 3. Theme Toggle Button in top-right
          Positioned(
            top: 10,
            right: 15,
            child: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                ),
                child: IconButton(
                  icon: Icon(
                    widget.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    color: widget.isDarkMode ? Colors.white : const Color(0xFF0C5A32),
                    size: 22,
                  ),
                  onPressed: widget.onToggleTheme,
                  tooltip: widget.isDarkMode ? 'Switch to Light Theme' : 'Switch to Dark Theme',
                ),
              ),
            ),
          ),

          // 4. Main Form
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30.0),
                child: Column(
                  children: [
                    const SizedBox(height: 25),
                    // "PAKISTAN ARMY" header
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: isDark
                            ? [
                                const Color(0xFFFFF2C2),
                                const Color(0xFFE9C54F),
                                const Color(0xFFFFFFFF),
                              ]
                            : [
                                const Color(0xFF04381C),
                                const Color(0xFF0C5A32),
                                const Color(0xFF04381C),
                              ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(bounds),
                      child: Text(
                        'PAKISTAN ARMY',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: textThemeColor,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Gold/Bronze separator line
                    Container(
                      width: double.infinity,
                      height: 1.2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            goldSeparator,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),
                            // Pakistan State Emblem with green glow
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: isDark
                                        ? const Color(0xFF00FF66).withOpacity(0.12)
                                        : const Color(0xFF0C5A32).withOpacity(0.08),
                                    blurRadius: 35,
                                    spreadRadius: 8,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/pakistan_state_emblem.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.shield,
                                      color: Color(0xFFD4AF37),
                                      size: 80,
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            // "CMMS" Gold Title
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  Color(0xFFFFF2C2),
                                  Color(0xFFD4AF37),
                                  Color(0xFF8A640F),
                                  Color(0xFFFFF2C2),
                                ],
                                stops: [0.0, 0.35, 0.75, 1.0],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ).createShader(bounds),
                              child: const Text(
                                'CMMS',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 3.0,
                                  height: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Subtitle
                            Text(
                              'College Manpower Management System',
                              style: TextStyle(
                                color: subtitleColor,
                                fontSize: 13,
                                letterSpacing: 0.5,
                                fontWeight: isDark ? FontWeight.normal : FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 25),

                            // Separator line
                            Container(
                              width: double.infinity,
                              height: 1.2,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    goldSeparator,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 35),

                            // Form Inputs
                            GlowingTextField(
                              hintText: 'Username/Email',
                              prefixIcon: Icons.person_outline,
                              isDarkMode: isDark,
                              controller: _usernameController,
                            ),
                            const SizedBox(height: 20),
                            GlowingTextField(
                              hintText: 'Password',
                              prefixIcon: Icons.lock_outline,
                              isObscure: _obscurePassword,
                              isDarkMode: isDark,
                              controller: _passwordController,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: isDark ? Colors.white.withOpacity(0.5) : const Color(0xFF0C5A32).withOpacity(0.6),
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 35),

                            // Login Button
                            Container(
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? [
                                          const Color(0xFF0A5832),
                                          const Color(0xFF053E21),
                                        ]
                                      : [
                                          const Color(0xFF0C5A32),
                                          const Color(0xFF084123),
                                        ],
                                ),
                                border: Border.all(
                                  color: (isDark ? const Color(0xFFD4AF37) : const Color(0xFFB58A1B)).withOpacity(0.8),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _handleLogin,
                                child: const Text(
                                  'LOGIN',
                                  style: TextStyle(
                                    color: Color(0xFFFFF0B3),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),

                    // Footer
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20.0),
                      child: Column(
                        children: [
                          Text(
                            'Version 1.0',
                            style: TextStyle(
                              color: footerColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Powered by Supabase',
                            style: TextStyle(
                              color: footerColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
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
}

/// Custom Glowing Input Field Widget
class GlowingTextField extends StatefulWidget {
  final String hintText;
  final IconData prefixIcon;
  final bool isObscure;
  final Widget? suffixIcon;
  final bool isDarkMode;
  final TextEditingController? controller;

  const GlowingTextField({
    super.key,
    required this.hintText,
    required this.prefixIcon,
    required this.isDarkMode,
    this.isObscure = false,
    this.suffixIcon,
    this.controller,
  });

  @override
  State<GlowingTextField> createState() => _GlowingTextFieldState();
}

class _GlowingTextFieldState extends State<GlowingTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    // Theme values
    final inputColor = isDark ? Colors.white : const Color(0xFF042011);
    final hintColor = isDark ? Colors.white.withOpacity(0.35) : const Color(0xFF0C5A32).withOpacity(0.45);
    final fillColor = isDark ? const Color(0xFF0A2214).withOpacity(0.7) : const Color(0xFFE2EFE9).withOpacity(0.75);
    final enabledBorderColor = isDark ? const Color(0xFF00FF66).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.22);
    final focusedBorderColor = isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32);
    final glowColor = isDark ? const Color(0xFF00FF66).withOpacity(0.18) : const Color(0xFF0C5A32).withOpacity(0.12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: glowColor,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.isObscure,
        style: TextStyle(color: inputColor, fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: Icon(widget.prefixIcon, color: isDark ? Colors.white.withOpacity(0.6) : const Color(0xFF0C5A32).withOpacity(0.65), size: 20),
          suffixIcon: widget.suffixIcon,
          hintText: widget.hintText,
          hintStyle: TextStyle(color: hintColor, fontSize: 15),
          filled: true,
          fillColor: fillColor,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: enabledBorderColor,
              width: 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: focusedBorderColor,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
