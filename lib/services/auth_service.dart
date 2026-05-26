import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream for auth state changes - enables session persistence
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  // ── REGISTER ──────────────────────────────────────────────────────────────
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String studentId,
    required String course,
    required String section,
  }) async {
    // Validate email domain
    if (!email.toLowerCase().endsWith('@student.nu-clark.edu.ph')) {
      throw Exception('Only official NU Clark student emails are allowed.');
    }

    // Validate student ID format: YYYY-NNNNNN
    final idRegex = RegExp(r'^\d{4}-\d{6}$');
    if (!idRegex.hasMatch(studentId)) {
      throw Exception('Student ID must follow the format YYYY-NNNNNN (e.g. 2023-190866).');
    }

    // Check if student ID already taken
    final existing = await _db
        .collection('users')
        .where('studentId', isEqualTo: studentId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('Student ID is already registered.');
    }

    // Create Firebase Auth account
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = UserModel(
      uid: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
      studentId: studentId.trim(),
      role: 'student',
      course: course,
      section: section,
      isActive: true,
      createdAt: DateTime.now(),
    );

    // Save user profile to Firestore
    await _db.collection('users').doc(user.uid).set(user.toMap());

    // Send welcome notification
    await _sendWelcomeNotification(user.uid, user.name);

    return user;
  }

  // ── LOGIN ─────────────────────────────────────────────────────────────────
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final doc = await _db.collection('users').doc(credential.user!.uid).get();
    if (!doc.exists) throw Exception('User profile not found.');

    final user = UserModel.fromMap(doc.id, doc.data()!);
    if (!user.isActive) {
      await _auth.signOut();
      throw Exception('Your account has been deactivated. Contact the administrator.');
    }

    return user;
  }

  // ── LOGOUT ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ── GET CURRENT USER PROFILE ──────────────────────────────────────────────
  Future<UserModel?> getCurrentUserProfile() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (!doc.exists) return null;

    return UserModel.fromMap(doc.id, doc.data()!);
  }

  // ── UPDATE PROFILE ────────────────────────────────────────────────────────
  Future<UserModel> updateProfile({
    required String uid,
    required String name,
    required String course,
    required String section,
  }) async {
    if (name.trim().isEmpty) throw Exception('Name cannot be empty.');

    await _db.collection('users').doc(uid).update({
      'name': name.trim(),
      'course': course,
      'section': section,
    });

    final doc = await _db.collection('users').doc(uid).get();
    return UserModel.fromMap(doc.id, doc.data()!);
  }

  // ── CHANGE PASSWORD ───────────────────────────────────────────────────────
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Not authenticated.');

    // Re-authenticate first
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  Future<void> _sendWelcomeNotification(String userId, String name) async {
    await _db.collection('notifications').add({
      'userId': userId,
      'title': 'Welcome to NU Clark EMS!',
      'message': 'Hi $name, your account has been created. Start browsing upcoming events!',
      'type': 'welcome',
      'isRead': false,
      'createdAt': Timestamp.now(),
    });
  }
}
