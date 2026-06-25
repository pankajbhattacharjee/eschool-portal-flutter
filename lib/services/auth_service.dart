import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Unable to sign in. Please try again.',
      );
    }

    final appUser = await getOrCreateUser(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: user.displayName ?? '',
      defaultRole: 'student',
    );

    return appUser;
  }

  Future<AppUser> register({
    required String email,
    required String password,
    required String role,
    String displayName = '',
    String teacherCode = '',
  }) async {
    if (role == 'teacher') {
      await _validateTeacherCode(teacherCode);
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Unable to create account. Please try again.',
      );
    }

    if (displayName.trim().isNotEmpty) {
      await user.updateDisplayName(displayName.trim());
    }

    final appUser = AppUser(
      id: user.uid,
      email: user.email ?? email.trim(),
      role: role,
      displayName: displayName.trim(),
    );

    await _firestore.collection('users').doc(user.uid).set(appUser.toMap());

    return appUser;
  }

  Future<AppUser> signInWithGoogle({
    required String role,
    String teacherCode = '',
  }) async {
    if (role == 'teacher') {
      await _validateTeacherCode(teacherCode);
    }

    final credential = kIsWeb
        ? await _signInWithGoogleProvider()
        : await _signInWithGoogleAccount();
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Unable to sign in with Google. Please try again.',
      );
    }

    final doc = _firestore.collection('users').doc(user.uid);
    final snapshot = await doc.get();

    if (snapshot.exists) {
      return AppUser.fromSnapshot(snapshot);
    }

    return getOrCreateUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      defaultRole: role,
    );
  }

  Future<AppUser> getOrCreateUser({
    required String uid,
    required String email,
    required String defaultRole,
    String displayName = '',
  }) async {
    final doc = _firestore.collection('users').doc(uid);
    final snapshot = await doc.get();

    if (snapshot.exists) {
      return AppUser.fromSnapshot(snapshot);
    }

    final appUser = AppUser(
      id: uid,
      email: email,
      role: defaultRole,
      displayName: displayName.trim(),
    );

    await doc.set(appUser.toMap());

    return appUser;
  }

  Future<AppUser?> currentAppUser() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    return getOrCreateUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      defaultRole: 'student',
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() {
    return _signOut();
  }

  Future<UserCredential> _signInWithGoogleProvider() {
    final provider = GoogleAuthProvider()
      ..addScope('email')
      ..addScope('profile');

    return _auth.signInWithPopup(provider);
  }

  Future<UserCredential> _signInWithGoogleAccount() async {
    final googleUser = await GoogleSignIn().signIn();

    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-cancelled',
        message: 'Google sign in was cancelled.',
      );
    }

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> _signOut() async {
    await _auth.signOut();

    if (kIsWeb) return;

    try {
      await GoogleSignIn().signOut();
    } catch (_) {
      // Firebase sign-out above is the important part for app access.
    }
  }

  Future<void> _validateTeacherCode(String teacherCode) async {
    final codeDoc = await _firestore.collection('settings').doc('app').get();
    final correctCode = (codeDoc.data()?['teacherCode'] ?? '').toString().trim();

    if (correctCode.isEmpty) {
      throw FirebaseAuthException(
        code: 'teacher-code-not-set',
        message: 'Teacher code is not set by admin.',
      );
    }

    if (teacherCode.trim() != correctCode) {
      throw FirebaseAuthException(
        code: 'invalid-teacher-code',
        message: 'Invalid teacher code.',
      );
    }
  }
}
