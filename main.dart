import 'package:flutter/material.dart';
import 'dashboard.dart'; // Links straight to your updated dashboard

void main() {
  runApp(AssistiveOneApp());
}

class AssistiveOneApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AssistiveOne',
      theme: ThemeData(
        fontFamily: 'Roboto',
        primaryColor: Color(0xFF008080),
      ),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Input tracking controllers
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // State variables for validation and security lockout
  int _attemptsLeft = 2;
  bool _isLockedOut = false;
  String _errorMessage = '';
  bool _obscurePassword = true;

  // Rigid validation function checking logic rules
  bool _isValidPassword(String password) {
    if (password.length < 8) return false;
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    final hasDigits = password.contains(RegExp(r'[0-9]'));
    final hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_]'));
    return hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters;
  }

  void _handleLogin() {
    if (_isLockedOut) return;

    String username = _usernameController.text.trim();
    String password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill in all layout fields.';
      });
      return;
    }

    // Direct match check using validation framework criteria
    if (_isValidPassword(password)) {
      setState(() {
        _errorMessage = '';
      });
      // Route smoothly into our newly crafted layout hub
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Dashboard()),
      );
    } else {
      setState(() {
        _attemptsLeft--;
        if (_attemptsLeft <= 0) {
          _isLockedOut = true;
          _errorMessage = 'Access Disabled! Maximum validation actions met.';
        } else {
          _errorMessage = 'Invalid validation structure. $_attemptsLeft attempt remaining.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Shared color design language to match dashboard theme palette
    const Color primaryTeal = Color(0xFF008080);
    const Color primaryBlue = Color(0xFF007BFF);

    return Scaffold(
      body: Container(
        // Step 1: Eye-Catching Full-Screen Flow Gradient background
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryTeal, primaryBlue.withOpacity(0.9)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Top Visual Indicator / Brand Header Icon
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.security_rounded, size: 45, color: Colors.white),
                ),
                SizedBox(height: 15),
                Text(
                  "AssistiveOne",
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
                ),
                Text(
                  "Secure Entry Portal",
                  style: TextStyle(fontSize: 16, color: Colors.white70, fontStyle: FontStyle.italic),
                ),
                SizedBox(height: 30),

                // Step 2: Main Input Interactive Floating Panel Container
                Card(
                  elevation: 15,
                  shadowColor: Colors.black38,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Username Field Component
                        TextField(
                          controller: _usernameController,
                          enabled: !_isLockedOut,
                          decoration: InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person_outline, color: primaryTeal),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide(color: primaryTeal, width: 2),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Password Field Component with dynamic visibility toggle
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          enabled: !_isLockedOut,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline, color: primaryTeal),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide(color: primaryTeal, width: 2),
                            ),
                          ),
                        ),
                        
                        // Error output display layer
                        if (_errorMessage.isNotEmpty) ...[
                          SizedBox(height: 15),
                          Text(
                            _errorMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                        
                        SizedBox(height: 30),

                        // Step 3: High-Contrast Modern Elevated Form Action Button
                        Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                            gradient: _isLockedOut 
                                ? null 
                                : LinearGradient(colors: [primaryTeal, Color(0xFF006666)]),
                            color: _isLockedOut ? Colors.grey.shade300 : null,
                            boxShadow: _isLockedOut ? [] : [
                              BoxShadow(color: primaryTeal.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _isLockedOut ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isLockedOut ? "LOCKED OUT" : "SIGN IN",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _isLockedOut ? Colors.grey.shade600 : Colors.white, letterSpacing: 1),
                                ),
                                if (!_isLockedOut) ...[
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                                ]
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
          ),
        ),
      ),
    );
  }
}