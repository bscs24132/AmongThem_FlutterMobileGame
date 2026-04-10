// Modified Home_Screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/Screens/game_manager.dart';
import 'music_manager.dart';
import 'UserManager.dart';
import 'LoadingScreen.dart';
import 'SettingScreen.dart';
import 'LeaderboardScreen.dart';
import 'player_killing_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final MusicManager _musicManager = MusicManager();
  final UserManager _userManager = UserManager();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Add lifecycle observer
    WidgetsBinding.instance.addObserver(this);

    // Stop killing and play home music
    PlayerKillingManager().stopKilling();
    _musicManager.playHomeMusic();

    // Ensure landscape orientation asynchronously after frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });

    // Initialize and load user - with proper async handling
    _initializeUser();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle app lifecycle to pause/resume music
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _musicManager.pauseMusic();
    } else if (state == AppLifecycleState.resumed) {
      _musicManager.resumeMusic();
    }
  }

  Future<void> _initializeUser() async {
    // First initialize UserManager to wait for Firebase Auth
    await _userManager.initialize();

    // Then load user data
    await _loadUser();
  }

  Future<void> _loadUser() async {
    await _userManager.loadUserData();

    // Only show auth dialog if there's no Firebase user AND no local username
    if (_userManager.currentUser == null &&
      (_userManager.username.isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showAuthDialog();
        }
      });
    } else {
      setState(() {});
    }
  }

  void _showAuthDialog() {
    bool isSignUp = true;
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                  maxWidth: 500,
                ),
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    padding: EdgeInsets.only(
                      left: 24,
                      right: 24,
                      top: 24,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isSignUp ? "CREATE ACCOUNT" : "SIGN IN",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            fontFamily: '1942report',
                          ),
                        ),
                        SizedBox(height: 20),

                        // Username field (only for sign up)
                        if (isSignUp)
                          TextField(
                            controller: _usernameController,
                            enabled: !isLoading,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontFamily: '1942report',
                            ),
                            decoration: InputDecoration(
                              hintText: "Username",
                              hintStyle: TextStyle(
                                color: Colors.white54,
                                fontFamily: '1942report',
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.white, width: 2),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.white, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.white, width: 2.5),
                              ),
                              counterText: "",
                            ),
                            maxLength: 15,
                          ),

                        if (isSignUp) SizedBox(height: 10),

                        // Email field
                        TextField(
                          controller: _emailController,
                          enabled: !isLoading,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: '1942report',
                          ),
                          decoration: InputDecoration(
                            hintText: "Email",
                            hintStyle: TextStyle(
                              color: Colors.white54,
                              fontFamily: '1942report',
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2.5),
                            ),
                          ),
                        ),

                        SizedBox(height: 10),

                        // Password field
                        TextField(
                          controller: _passwordController,
                          enabled: !isLoading,
                          obscureText: true,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: '1942report',
                          ),
                          decoration: InputDecoration(
                            hintText: "Password",
                            hintStyle: TextStyle(
                              color: Colors.white54,
                              fontFamily: '1942report',
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.white, width: 2.5),
                            ),
                          ),
                        ),

                        SizedBox(height: 20),

                        // Show loading indicator when processing
                        if (isLoading)
                          Column(
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                              SizedBox(height: 12),
                              Text(
                                isSignUp ? "Creating account..." : "Signing in...",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontFamily: '1942report',
                                ),
                              ),
                            ],
                          )
                        else
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              // ---------- GUEST MODE ----------
                              GestureDetector(
                                onTap: () async {
                                  await _userManager.startGuest();
                                  if (!mounted) return;
                                  Navigator.of(context).pop();
                                  setState(() {});
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey, width: 2),
                                  ),
                                  child: Text(
                                    "GUEST",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                      fontFamily: '1942report',
                                    ),
                                  ),
                                ),
                              ),

                              // ---------- SIGN UP / SIGN IN ----------
                              GestureDetector(
                                onTap: () async {
                                  final email = _emailController.text.trim();
                                  final password = _passwordController.text.trim();

                                  if (email.isEmpty || password.isEmpty) {
                                    _showErrorDialog("Please fill all fields");
                                    return;
                                  }

                                  // Show loading
                                  setDialogState(() {
                                    isLoading = true;
                                  });

                                  String? error;
                                  if (isSignUp) {
                                    final username = _usernameController.text.trim();
                                    if (username.isEmpty) {
                                      setDialogState(() {
                                        isLoading = false;
                                      });
                                      _showErrorDialog("Please enter a username");
                                      return;
                                    }
                                    error = await _userManager.signUpWithEmail(
                                      email,
                                      password,
                                      username,
                                    );
                                  } else {
                                    error = await _userManager.signInWithEmail(
                                      email,
                                      password,
                                    );
                                  }

                                  // Hide loading
                                  setDialogState(() {
                                    isLoading = false;
                                  });

                                  if (error == null) {
                                    // SUCCESS - Close dialog and update UI
                                    _emailController.clear();
                                    _passwordController.clear();
                                    _usernameController.clear();

                                    if (mounted) {
                                      Navigator.of(context).pop(); // Close the auth dialog
                                      setState(() {}); // Update the home screen UI

                                      // Show success message
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isSignUp ? 'Account created successfully!' : 'Welcome back!',
                                            style: TextStyle(fontFamily: '1942report'),
                                          ),
                                          backgroundColor: Colors.green,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  } else {
                                    // ERROR - Show error dialog
                                    _showErrorDialog(error);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: Text(
                                    isSignUp ? "SIGN UP" : "SIGN IN",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                      fontFamily: '1942report',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                        SizedBox(height: 16),

                        // Toggle between Sign Up and Sign In (disabled while loading)
                        if (!isLoading)
                          GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                isSignUp = !isSignUp;
                              });
                            },
                            child: Text(
                              isSignUp
                                  ? "Already have an account? Sign In"
                                  : "Don't have an account? Sign Up",
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                                fontFamily: '1942report',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            "Error",
            style: TextStyle(
              color: Colors.red,
              fontFamily: '1942report',
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              color: Colors.white70,
              fontFamily: '1942report',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "OK",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: '1942report',
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND GIF
          SizedBox.expand(
            child: Image.asset(
              'assets/homescreen.gif',
              fit: BoxFit.cover,
            ),
          ),

          // Dark overlay
          Container(color: Colors.black.withOpacity(0.4)),

          // ---------- TOP RIGHT USERNAME + SETTINGS ----------
          Positioned(
            top: 20,
            right: 30,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _userManager.isGuest
                          ? "Guest Mode"
                          : "Welcome, ${_userManager.username}",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: '1942report',
                      ),
                    ),
                    if (_userManager.currentUser != null)
                      Text(
                        "☁ Cloud Synced",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontFamily: '1942report',
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 12),
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SettingsScreen()),
                    );

                    if (result == true) {
                      await _userManager.loadUserData();
                      setState(() {});

                      if (_userManager.username.isEmpty ||
                          _userManager.isGuest) {
                        _showAuthDialog();
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.settings,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),

          // ---------- LEFT SIDE MENU ----------
          Positioned(
            top: 20,
            left: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AMONG THEM",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    fontFamily: '1942report',
                  ),
                ),
                SizedBox(height: 20),

                GestureDetector(
                  onTap: () {
                    // RESET killing when starting new game
                    PlayerKillingManager().reset();
                    _musicManager.stopMusic(); // Ensures clean state
                    _musicManager.playGameMusic();
                   GameManager().resetGame();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoadingScreen()),
                    );
                  },
                  child: Text(
                    "PLAY",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontFamily: '1942report',
                    ),
                  ),
                ),

                SizedBox(height: 16),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LeaderboardScreen()),
                    );
                  },
                  child: Text(
                    "LEADERBOARD",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontFamily: '1942report',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}