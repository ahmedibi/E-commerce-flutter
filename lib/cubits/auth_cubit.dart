// auth_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? user;

  AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      user: user ?? this.user,
    );
  }
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState()) {

    _initializeAuth();
  }

  FirebaseAuth get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      throw Exception("Firebase not initialized: $e");
    }
  }

  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception("Firebase not initialized: $e");
    }
  }

  Future<void> _initializeAuth() async {
    await Future.delayed(const Duration(milliseconds: 200));
    await _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    try {
      try {
        final apps = Firebase.apps;
        if (apps.isEmpty) {
          print("Firebase not initialized yet");
          return;
        }
      } catch (e) {
        print("Error checking Firebase apps: $e");
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString("uid");

      if (uid != null) {
        final doc = await _firestore.collection("users").doc(uid).get();

        if (doc.exists && doc.data() != null) {
          final userData = doc.data()!;
          emit(state.copyWith(
            isAuthenticated: true,
            user: {
              "id": uid,
              "email": userData["email"] ?? "",
              "firstName": userData["firstName"] ?? "",
              "lastName": userData["lastName"] ?? "",
              "username": userData["username"] ?? "",
              "createdAt": userData["createdAt"],
            },
          ));
        } else {
          await prefs.remove("uid");
        }
      }
    } catch (e) {
      print("Error loading auth state: $e");
    }
  }

  Future<void> _saveAuthState(String uid, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("uid", uid);
    await prefs.setString("email", email);
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      if (Firebase.apps.isEmpty) {
        emit(state.copyWith(
          isLoading: false,
          error: "Firebase not initialized. Please restart the app.",
        ));
        return;
      }

      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user!;
      await _saveAuthState(user.uid, user.email ?? "");

      final doc = await _firestore.collection("users").doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        final userData = doc.data()!;
        emit(state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: {
            "id": user.uid,
            "email": userData["email"] ?? user.email ?? "",
            "firstName": userData["firstName"] ?? "",
            "lastName": userData["lastName"] ?? "",
            "username": userData["username"] ?? "",
            "createdAt": userData["createdAt"],
          },
          error: null,
        ));
      } else {
        await _firestore.collection("users").doc(user.uid).set({
          "id": user.uid,
          "email": user.email ?? "",
          "firstName": "",
          "lastName": "",
          "username": "",
          "createdAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        emit(state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: {
            "id": user.uid,
            "email": user.email ?? "",
            "firstName": "",
            "lastName": "",
            "username": "",
            "createdAt": DateTime.now().toIso8601String(),
          },
          error: null,
        ));
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Login failed";
      switch (e.code) {
        case 'user-not-found':
          errorMessage = "No user found with this email";
          break;
        case 'wrong-password':
          errorMessage = "Wrong password provided";
          break;
        case 'invalid-email':
          errorMessage = "Invalid email address";
          break;
        case 'user-disabled':
          errorMessage = "This user account has been disabled";
          break;
        default:
          errorMessage = e.message ?? "Login failed";
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: "An error occurred: ${e.toString()}",
      ));
    }
  }

  Future<void> register(String username, String email, String password,
      String firstName, String lastName) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      if (Firebase.apps.isEmpty) {
        emit(state.copyWith(
          isLoading: false,
          error: "Firebase not initialized. Please restart the app.",
        ));
        return;
      }

      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user!;
      await _saveAuthState(user.uid, user.email ?? "");

      final userData = {
        "id": user.uid,
        "email": email.trim(),
        "firstName": firstName.trim(),
        "lastName": lastName.trim(),
        "username": username.trim(),
        "createdAt": FieldValue.serverTimestamp(),
      };

      await _firestore.collection("users").doc(user.uid).set(userData);

      emit(state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: {
          "id": user.uid,
          "email": email.trim(),
          "firstName": firstName.trim(),
          "lastName": lastName.trim(),
          "username": username.trim(),
          "createdAt": DateTime.now().toIso8601String(),
        },
        error: null,
      ));
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Registration failed";
      switch (e.code) {
        case 'weak-password':
          errorMessage = "The password provided is too weak";
          break;
        case 'email-already-in-use':
          errorMessage = "An account already exists with this email";
          break;
        case 'invalid-email':
          errorMessage = "Invalid email address";
          break;
        default:
          errorMessage = e.message ?? "Registration failed";
      }
      emit(state.copyWith(isLoading: false, error: errorMessage));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: "An error occurred: ${e.toString()}",
      ));
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("uid");
      await prefs.remove("email");
      emit(AuthState());
    } catch (e) {
      emit(state.copyWith(error: "Logout failed: ${e.toString()}"));
    }
  }
}

