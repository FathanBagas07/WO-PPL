
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import 'dart:async';

class AuthDataException implements Exception {
  final String message;

  const AuthDataException(this.message);

  @override
  String toString() => message;
}

class FirebaseAuthDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseAuthDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  
  /// Mendengarkan perubahan sesi Firebase Authentication
  /// sekaligus perubahan dokumen profil pengguna di Firestore.
  Stream<AppUser?> authStateChanges() {
    return Stream<AppUser?>.multi((controller) {
      StreamSubscription<User?>? authSubscription;
      StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
          profileSubscription;

      var generation = 0;

      authSubscription = _firebaseAuth.authStateChanges().listen(
        (firebaseUser) async {
          final currentGeneration = ++generation;

          // Hentikan listener profil dari sesi sebelumnya.
          final previousSubscription = profileSubscription;
          profileSubscription = null;

          await previousSubscription?.cancel();

          // Abaikan event lama jika ada perubahan sesi baru.
          if (currentGeneration != generation) return;

          // Tidak ada pengguna yang login.
          if (firebaseUser == null) {
            controller.add(null);
            return;
          }

          // Pantau profil pengguna yang sedang login.
          profileSubscription = _firestore
              .collection('users')
              .doc(firebaseUser.uid)
              .snapshots()
              .listen(
            (snapshot) {
              if (currentGeneration != generation) return;

              controller.add(
                _mapUserDocument(snapshot, firebaseUser),
              );
            },
            onError: (Object error, StackTrace stackTrace) {
              if (currentGeneration != generation) return;

              controller.addError(error, stackTrace);
            },
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          controller.addError(error, stackTrace);
        },
      );

      // Bersihkan seluruh listener ketika stream dihentikan.
      controller.onCancel = () async {
        generation++;

        await profileSubscription?.cancel();
        await authSubscription?.cancel();
      };
    });
  }

  /// Mengambil profil pengguna yang sedang login.
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      return null;
    }

    final snapshot = await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();

    return _mapUserDocument(snapshot, firebaseUser);
  }

  /// Login menggunakan email dan password.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Logout dari Firebase Authentication.
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Mengonversi dokumen Firestore menjadi AppUser.
  AppUser _mapUserDocument(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    User firebaseUser,
  ) {
    if (!snapshot.exists) {
      throw const AuthDataException(
        'Profil pengguna tidak ditemukan.',
      );
    }

    final data = snapshot.data();

    if (data == null) {
      throw const AuthDataException(
        'Data profil pengguna kosong.',
      );
    }

    final email = data['email'];
    final role = data['role'];
    final status = data['status'];
    final createdAt = data['created_at'];

    if (email is! String ||
        role is! String ||
        status is! String) {
      throw const AuthDataException(
        'Format data profil pengguna tidak valid.',
      );
    }

    if (firebaseUser.email == null ||
        email.trim().toLowerCase() !=
            firebaseUser.email!.trim().toLowerCase()) {
      throw const AuthDataException(
        'Email akun tidak sesuai dengan profil pengguna.',
      );
    }

    DateTime createdAtDate;

    if (createdAt is Timestamp) {
      createdAtDate = createdAt.toDate();
    } else if (createdAt is DateTime) {
      createdAtDate = createdAt;
    } else {
      throw const AuthDataException(
        'Format created_at tidak valid.',
      );
    }

    return AppUser.fromMap(
      firebaseUser.uid,
      {
        ...data,
        'created_at': createdAtDate,
      },
    );
  }
}