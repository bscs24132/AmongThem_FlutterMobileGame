import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserManager {
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;
  UserManager._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _username = '';
  int _evidenceCollected = 0; // Per-session only, never saved
  bool _isGuest = true;
  int _wins = 0;
  int _losses = 0;

  String get username => _username;
  int get evidenceCollected => _evidenceCollected;
  bool get isGuest => _isGuest;
  User? get currentUser => _auth.currentUser;
  int get wins => _wins;
  int get losses => _losses;

  // Initialize and wait for Firebase Auth to restore session
  Future<void> initialize() async {
    // Wait for Firebase Auth state to be restored
    await _auth.authStateChanges().first;

    // Give it a bit more time to ensure everything is ready
    await Future.delayed(Duration(milliseconds: 500));
  }

  // Load user data (checks Firebase first, then local)
  Future<void> loadUserData() async {
    final User? firebaseUser = _auth.currentUser;

    if (firebaseUser != null) {
      // User is signed in with Firebase
      _isGuest = false;
      await _loadFromFirestore(firebaseUser.uid);
    } else {
      // No Firebase user, check local storage
      final prefs = await SharedPreferences.getInstance();
      final storedUsername = prefs.getString('username') ?? '';
      final wasGuest = prefs.getBool('guest_mode') ?? false;

      if (wasGuest) {
        _username = storedUsername.isNotEmpty ? storedUsername : 'Guest';
        _isGuest = true;
      } else if (storedUsername.isNotEmpty) {
        _username = storedUsername;
        _isGuest = false;
      } else {
        _username = '';
        _isGuest = true;
      }

      _wins = 0;
      _losses = 0;
    }

    // Evidence always starts at 0 for each session
    _evidenceCollected = 0;
  }

  // Load data from Firestore
  Future<void> _loadFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _username = data['username'] ?? '';
        _wins = _extractInt(data['wins']);
        _losses = _extractInt(data['losses']);

        // If username is still empty, use email prefix as fallback
        if (_username.isEmpty) {
          _username = _auth.currentUser?.email?.split('@')[0] ?? 'Player';
          // Save this fallback username to Firestore
          await _saveToFirestore();
        }
      } else {
        // Create new Firestore document for this user
        _username = _auth.currentUser?.email?.split('@')[0] ?? 'Player';
        _wins = 0;
        _losses = 0;
        await _saveToFirestore();
      }
    } catch (e) {
      print('Error loading from Firestore: $e');
      // Fallback to email prefix if Firestore fails
      _username = _auth.currentUser?.email?.split('@')[0] ?? 'Player';
      _wins = 0;
      _losses = 0;
    }
  }

  // Save data to Firestore (only username, no evidence)
  Future<void> _saveToFirestore() async {
    if (_isGuest || _auth.currentUser == null) return;

    try {
      await _firestore.collection('users').doc(_auth.currentUser!.uid).set({
        'username': _username,
        'email': _auth.currentUser!.email,
        'wins': _wins,
        'losses': _losses,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error saving to Firestore: $e');
    }
  }

  Future<void> recordGameResult({required bool didWin}) async {
    if (_isGuest || _auth.currentUser == null) {
      return;
    }

    try {
      if (didWin) {
        _wins++;
      } else {
        _losses++;
      }

      final Map<String, dynamic> payload = {
        'username': _username.isEmpty
            ? (_auth.currentUser!.email?.split('@')[0] ?? 'Player')
            : _username,
        'email': _auth.currentUser!.email,
        'lastResult': didWin ? 'win' : 'loss',
        'lastResultAt': FieldValue.serverTimestamp(),
      };

      if (didWin) {
        payload['wins'] = FieldValue.increment(1);
      } else {
        payload['losses'] = FieldValue.increment(1);
      }

      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .set(payload, SetOptions(merge: true));
    } catch (e) {
      print('Error recording game result: $e');
    }
  }

  // Sign up with email and password
  Future<String?> signUpWithEmail(String email, String password, String username) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _username = username;
      _isGuest = false;
      _evidenceCollected = 0;

      // Save to Firestore immediately after sign up
      await _saveToFirestore();

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed';
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  // Sign in with email and password
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isGuest = false;

      // Load user data from Firestore
      await loadUserData();

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign in failed';
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  // Login as a NON-guest user (local only - kept for backward compatibility)
  Future<void> saveUsername(String username) async {
    _username = username;
    _isGuest = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
  }

  // Start a guest session
  Future<void> startGuest() async {
    _username = "Guest";
    _isGuest = true;
    _evidenceCollected = 0;
    _wins = 0;
    _losses = 0;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', _username);
    await prefs.setBool('guest_mode', true);
  }

  // Add evidence - IN-MEMORY ONLY, NEVER SAVED
  void addEvidence() {
    _evidenceCollected++;
    // Evidence is per-session only, never persisted
  }

  // Reset evidence for new game session
  void resetEvidenceForNewGame() {
    _evidenceCollected = 0;
  }

  // Convert guest to Firebase user
  Future<String?> convertGuestToFirebaseUser(String email, String password, String username) async {
    if (!_isGuest) {
      return "You are not in guest mode";
    }

    try {
      // Create Firebase account
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _username = username;
      _isGuest = false;
      _evidenceCollected = 0;

      // Save to Firestore immediately
      await _saveToFirestore();

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Account creation failed';
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  // Convert guest to local user (kept for backward compatibility)
  Future<void> convertGuestToUser(String newUsername) async {
    if (!_isGuest) return;

    final prefs = await SharedPreferences.getInstance();

    _username = newUsername;
    _isGuest = false;
    _evidenceCollected = 0;

    await prefs.setString('username', newUsername);
  }

  // Logout
  Future<void> clearUserData() async {
    // Sign out from Firebase if signed in
    if (_auth.currentUser != null) {
      await _auth.signOut();
    }

    // Clear local data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');

    // Back to guest mode
    startGuest();
  }

  int _extractInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}