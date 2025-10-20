import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  // Stream للاستماع لتغييرات حالة المصادقة
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // تسجيل الدخول بالبريد الإلكتروني وكلمة المرور
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // تحديث آخر نشاط للمستخدم
      await _updateLastActive(userCredential.user!.uid);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // التسجيل بالبريد الإلكتروني وكلمة المرور
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // تحديث اسم المستخدم إذا تم تقديمه
      if (displayName != null && displayName.isNotEmpty) {
        await userCredential.user?.updateDisplayName(displayName);
      }

      // إنشاء ملف المستخدم في Firestore
      await _createUserProfile(userCredential.user!);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // تسجيل الدخول باستخدام Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // بدء عملية تسجيل الدخول
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // المستخدم ألغى تسجيل الدخول
        return null;
      }

      // الحصول على بيانات الاعتماد
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // تسجيل الدخول إلى Firebase
      final userCredential = await _auth.signInWithCredential(credential);

      // إنشاء أو تحديث ملف المستخدم
      await _createOrUpdateUserProfile(userCredential.user!);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'حدث خطأ أثناء تسجيل الدخول بـ Google: ${e.toString()}';
    }
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
    } catch (e) {
      throw 'حدث خطأ أثناء تسجيل الخروج: ${e.toString()}';
    }
  }

  // إرسال رابط إعادة تعيين كلمة المرور
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // حذف الحساب
  Future<void> deleteAccount() async {
    try {
      final user = currentUser;
      if (user != null) {
        // حذف بيانات المستخدم من Firestore
        await _firestore.collection('users').doc(user.uid).delete();

        // حذف الحساب من Firebase Auth
        await user.delete();
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // إنشاء ملف مستخدم في Firestore
  Future<void> _createUserProfile(User user) async {
    final userProfile = UserProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      createdAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );

    await _firestore.collection('users').doc(user.uid).set(userProfile.toMap());
  }

  // إنشاء أو تحديث ملف المستخدم
  Future<void> _createOrUpdateUserProfile(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (doc.exists) {
      // تحديث آخر نشاط
      await docRef.update({'lastActiveAt': DateTime.now().toIso8601String()});
    } else {
      // إنشاء ملف جديد
      await _createUserProfile(user);
    }
  }

  // تحديث آخر نشاط للمستخدم
  Future<void> _updateLastActive(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'lastActiveAt': DateTime.now().toIso8601String(),
    });
  }

  // معالجة أخطاء Firebase Auth
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'لا يوجد مستخدم بهذا البريد الإلكتروني';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'user-disabled':
        return 'هذا الحساب معطل';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'operation-not-allowed':
        return 'هذه العملية غير مسموحة';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'invalid-credential':
        return 'بيانات الاعتماد غير صالحة';
      case 'account-exists-with-different-credential':
        return 'يوجد حساب بنفس البريد الإلكتروني بطريقة تسجيل دخول مختلفة';
      case 'requires-recent-login':
        return 'يجب تسجيل الدخول مرة أخرى لإتمام هذه العملية';
      default:
        return 'حدث خطأ: ${e.message}';
    }
  }

  // التحقق من حالة البريد الإلكتروني
  Future<void> verifyEmail() async {
    try {
      await currentUser?.sendEmailVerification();
    } catch (e) {
      throw 'حدث خطأ أثناء إرسال رسالة التحقق';
    }
  }

  // التحقق من تأكيد البريد الإلكتروني
  bool get isEmailVerified => currentUser?.emailVerified ?? false;
}
