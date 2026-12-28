import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_notification.dart';
import '../models/todo_item.dart';
import '../models/transaction_item.dart';
import '../models/user_profile.dart';
import '../models/wallet_account.dart';
import '../utils/category_catalog.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.isFirebaseBacked = false,
    this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  final bool success;
  final String message;
  final bool isFirebaseBacked;
  final String? uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;
}

/// Hybrid Firebase layer:
/// - Automatically activates Firebase Auth (Google + Email/Password) & Cloud Firestore
///   as soon as `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) is added.
/// - Safely degrades to local-only mode if Firebase is not yet configured, so the app
///   remains 100% functional offline and during local development.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _isReady = false;
  bool get isReady => _isReady;

  Future<bool> initialize() async {
    if (_isReady) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isReady = Firebase.apps.isNotEmpty;
    } catch (e) {
      _isReady = false;
      debugPrint(
        'Firebase belum dikonfigurasi (jalan dalam mode Hybrid Lokal): $e',
      );
    }
    return _isReady;
  }

  User? get currentFirebaseUser =>
      _isReady ? FirebaseAuth.instance.currentUser : null;

  Future<AuthResult> signInWithGoogle() async {
    if (!_isReady) {
      return const AuthResult(
        success: true,
        isFirebaseBacked: false,
        message:
            'Masuk mode lokal (pasang google-services.json untuk mengaktifkan sinkronisasi Google Cloud)',
        displayName: 'Raka Pratama',
        email: 'raka.pratama@gmail.com',
      );
    }

    try {
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return const AuthResult(
          success: false,
          isFirebaseBacked: true,
          message: 'Login Google dibatalkan.',
        );
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCred.user;
      return AuthResult(
        success: true,
        isFirebaseBacked: true,
        message: 'Berhasil masuk dengan Google!',
        uid: user?.uid,
        displayName: user?.displayName ?? googleUser.displayName ?? 'Pengguna Ordina',
        email: user?.email ?? googleUser.email,
        photoUrl: user?.photoURL ?? googleUser.photoUrl,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        isFirebaseBacked: true,
        message: 'Gagal login Google: $e',
      );
    }
  }

  Future<AuthResult> signInWithEmail(String email, String password) async {
    if (!_isReady) {
      return AuthResult(
        success: true,
        isFirebaseBacked: false,
        message: 'Berhasil masuk (mode lokal)',
        email: email,
      );
    }

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult(
        success: true,
        isFirebaseBacked: true,
        message: 'Berhasil masuk ke akun Firebase!',
        uid: cred.user?.uid,
        displayName: cred.user?.displayName,
        email: cred.user?.email ?? email,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        isFirebaseBacked: true,
        message: _friendlyFirebaseError(e.code),
      );
    } catch (e) {
      return AuthResult(
        success: false,
        isFirebaseBacked: true,
        message: 'Terjadi kesalahan saat masuk: $e',
      );
    }
  }

  Future<AuthResult> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    if (!_isReady) {
      return AuthResult(
        success: true,
        isFirebaseBacked: false,
        message: 'Akun lokal berhasil dibuat',
        displayName: name,
        email: email,
      );
    }

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      return AuthResult(
        success: true,
        isFirebaseBacked: true,
        message: 'Akun berhasil didaftarkan!',
        uid: cred.user?.uid,
        displayName: name.trim(),
        email: cred.user?.email ?? email,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        isFirebaseBacked: true,
        message: _friendlyFirebaseError(e.code),
      );
    } catch (e) {
      return AuthResult(
        success: false,
        isFirebaseBacked: true,
        message: 'Gagal mendaftar: $e',
      );
    }
  }

  Future<String> sendPasswordReset(String email) async {
    if (!_isReady) {
      return 'Reset sandi akan aktif setelah Firebase terhubung.';
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return 'Tautan reset kata sandi dikirim ke $email';
    } on FirebaseAuthException catch (e) {
      return _friendlyFirebaseError(e.code);
    }
  }

  Future<void> signOut() async {
    if (!_isReady) return;
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  Future<bool> pushSnapshotToCloud({
    required String uid,
    required UserProfile profile,
    required List<WalletAccount> wallets,
    required List<TransactionItem> transactions,
    required List<TodoItem> todos,
    required List<CategoryItem> customCategories,
    required List<AppNotification> notifications,
  }) async {
    if (!_isReady) return false;
    try {
      final doc = FirebaseFirestore.instance.collection('users').doc(uid);
      await doc.set({
        'profile': profile.toJson(),
        'wallets': wallets.map((w) => w.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'todos': todos.map((t) => t.toJson()).toList(),
        'customCategories': customCategories.map((c) => c.toJson()).toList(),
        'notifications': notifications.map((n) => n.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Cloud push failed: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> pullSnapshotFromCloud(String uid) async {
    if (!_isReady) return null;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!snap.exists) return null;
      return snap.data();
    } catch (e) {
      debugPrint('Cloud pull failed: $e');
      return null;
    }
  }

  String _friendlyFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';
      case 'wrong-password':
        return 'Kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      default:
        return 'Gagal autentikasi ($code).';
    }
  }
}
