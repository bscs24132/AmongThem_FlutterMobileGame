import 'package:flutter/material.dart';
import 'UserManager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserManager _userManager = UserManager();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/info_difficulty screen.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Dark overlay
          Container(color: Colors.black.withOpacity(0.5)),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header with back button
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Text(
                        "SETTINGS",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: '1942report',
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40),

                // Settings Options
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    children: [
                      // Username Display
                      _settingsItem(
                        icon: Icons.person,
                        title: "Username",
                        value: _userManager.isGuest ? "Guest" : _userManager.username,
                        onTap: () {},
                      ),

                      SizedBox(height: 20),

                      // Account Status
                      _settingsItem(
                        icon: Icons.verified_user,
                        title: "Account Type",
                        value: _userManager.currentUser != null ? "Cloud Synced" : (_userManager.isGuest ? "Guest" : "Local"),
                        onTap: () {},
                      ),

                      SizedBox(height: 20),

                      // // Show "Create Account" button only for guests
                      // if (_userManager.isGuest) ...[
                      //   _settingsButton(
                      //     icon: Icons.person_add,
                      //     title: "Create Account (Cloud Save)",
                      //     onTap: () {
                      //       _showCreateFirebaseAccountDialog();
                      //     },
                      //   ),
                      //   SizedBox(height: 20),
                      // ],

                      // // Show "Sign In" if not signed in with Firebase
                      // if (_userManager.currentUser == null && !_userManager.isGuest) ...[
                      //   _settingsButton(
                      //     icon: Icons.login,
                      //     title: "Sign In (Enable Cloud Save)",
                      //     onTap: () {
                      //       _showSignInDialog();
                      //     },
                      //   ),
                      //   SizedBox(height: 20),
                      // ],

                      // Logout
                      _settingsButton(
                        icon: Icons.logout,
                        title: _userManager.isGuest ? "Exit Guest Mode" : "Logout",
                        onTap: () {
                          _showLogoutDialog();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsItem({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: '1942report',
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Colors.amber,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: '1942report',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: '1942report',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFirebaseAccountDialog() {
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: SingleChildScrollView(
                  child: AlertDialog(
                    backgroundColor: Colors.black.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.zero,
                    titlePadding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                    actionsPadding: EdgeInsets.fromLTRB(24, 0, 24, 16),
                    title: Text(
                      "Create Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: '1942report',
                      ),
                    ),
                    content: Padding(
                      padding: EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 20,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Create an account to save your progress to the cloud!",
                            style: TextStyle(
                              color: Colors.white70,
                              fontFamily: '1942report',
                            ),
                          ),
                          SizedBox(height: 20),

                          if (isLoading)
                            Column(
                              children: [
                                CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  "Creating account...",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontFamily: '1942report',
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            TextField(
                              controller: _usernameController,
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
                              ),
                              maxLength: 15,
                            ),
                            SizedBox(height: 10),
                            TextField(
                              controller: _emailController,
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
                            TextField(
                              controller: _passwordController,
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
                            SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                    actions: [
                      if (!isLoading) ...[
                        TextButton(
                          onPressed: () {
                            _emailController.clear();
                            _passwordController.clear();
                            _usernameController.clear();
                            Navigator.pop(context);
                          },
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: '1942report',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            if (_emailController.text.trim().isNotEmpty &&
                                _passwordController.text.trim().isNotEmpty &&
                                _usernameController.text.trim().isNotEmpty) {

                              setDialogState(() {
                                isLoading = true;
                              });

                              String? error = await _userManager.convertGuestToFirebaseUser(
                                _emailController.text.trim(),
                                _passwordController.text.trim(),
                                _usernameController.text.trim(),
                              );

                              setDialogState(() {
                                isLoading = false;
                              });

                              if (error == null) {
                                setState(() {});
                                _emailController.clear();
                                _passwordController.clear();
                                _usernameController.clear();
                                Navigator.pop(context);
                                _showAccountCreatedDialog();
                              } else {
                                Navigator.pop(context);
                                _showErrorDialog(error);
                              }
                            }
                          },
                          child: Text(
                            "CREATE",
                            style: TextStyle(
                              color: Colors.green,
                              fontFamily: '1942report',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSignInDialog() {
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: SingleChildScrollView(
                  child: AlertDialog(
                    backgroundColor: Colors.black.withOpacity(0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: EdgeInsets.zero,
                    titlePadding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                    actionsPadding: EdgeInsets.fromLTRB(24, 0, 24, 16),
                    title: Text(
                      "Sign In",
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: '1942report',
                      ),
                    ),
                    content: Padding(
                      padding: EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 20,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Sign in to sync your progress across devices!",
                            style: TextStyle(
                              color: Colors.white70,
                              fontFamily: '1942report',
                            ),
                          ),
                          SizedBox(height: 20),

                          if (isLoading)
                            Column(
                              children: [
                                CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  "Signing in...",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontFamily: '1942report',
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            TextField(
                              controller: _emailController,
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
                            TextField(
                              controller: _passwordController,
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
                            SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                    actions: [
                      if (!isLoading) ...[
                        TextButton(
                          onPressed: () {
                            _emailController.clear();
                            _passwordController.clear();
                            Navigator.pop(context);
                          },
                          child: Text(
                            "CANCEL",
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: '1942report',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            if (_emailController.text.trim().isNotEmpty &&
                                _passwordController.text.trim().isNotEmpty) {

                              setDialogState(() {
                                isLoading = true;
                              });

                              String? error = await _userManager.signInWithEmail(
                                _emailController.text.trim(),
                                _passwordController.text.trim(),
                              );

                              setDialogState(() {
                                isLoading = false;
                              });

                              if (error == null) {
                                setState(() {});
                                _emailController.clear();
                                _passwordController.clear();
                                Navigator.pop(context);
                                _showSignInSuccessDialog();
                              } else {
                                Navigator.pop(context);
                                _showErrorDialog(error);
                              }
                            }
                          },
                          child: Text(
                            "SIGN IN",
                            style: TextStyle(
                              color: Colors.green,
                              fontFamily: '1942report',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAccountCreatedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            "Account Created!",
            style: TextStyle(
              color: Colors.green,
              fontFamily: '1942report',
            ),
          ),
          content: Text(
            "Your progress will now sync to the cloud!",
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

  void _showSignInSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            "Welcome Back!",
            style: TextStyle(
              color: Colors.green,
              fontFamily: '1942report',
            ),
          ),
          content: Text(
            "Your progress has been synced from the cloud!",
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

  void _showLogoutDialog() {
    // Determine if user has cloud-synced data
    bool isCloudSynced = _userManager.currentUser != null;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            _userManager.isGuest ? "Exit Guest Mode?" : "Logout?",
            style: TextStyle(
              color: Colors.white,
              fontFamily: '1942report',
            ),
          ),
          content: Text(
            isCloudSynced
                ? "You'll be signed out, but your progress is safely stored in the cloud. You can sign back in anytime to restore it."
                : (_userManager.isGuest
                ? "Guest progress is not saved. Exiting will clear all data."
                : "This will clear your local username and progress. Continue?"),
            style: TextStyle(
              color: Colors.white70,
              fontFamily: '1942report',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "CANCEL",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: '1942report',
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                await _userManager.clearUserData();
                Navigator.pop(context); // Close dialog
                Navigator.pop(context, true); // Return to home with logout signal
              },
              child: Text(
                _userManager.isGuest ? "EXIT" : "LOGOUT",
                style: TextStyle(
                  color: isCloudSynced ? Colors.orange : Colors.red,
                  fontFamily: '1942report',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}