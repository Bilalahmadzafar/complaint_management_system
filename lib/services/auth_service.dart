import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logging/logging.dart';
import '../models/user_model.dart';
import '../core/enums/user_role.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Logger for this class
  static final Logger _logger = Logger('AuthService');

  static const String _usersCollection = 'users';
  static const String _organizationsCollection = 'organizations';

  // ── Auth State Stream ─────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Current Firebase User ─────────────────────────────────────
  User? get currentFirebaseUser => _auth.currentUser;

  // ── Generate Org Code ─────────────────────────────────────────
  String _generateOrgCode(String orgName) {
    String prefix = orgName
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .substring(0, orgName.trim().length >= 3 ? 3 : orgName.trim().length);

    final now = DateTime.now();
    String digits = (now.millisecondsSinceEpoch % 9000 + 1000).toString();

    return '$prefix-$digits';
  }

  // ── Register Admin ────────────────────────────────────────────
  Future<UserModel?> registerAdmin({
    required String email,
    required String password,
    required String fullName,
    required String organizationName,
    String? phoneNumber,
  }) async {
    try {
      final UserCredential credential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user!.updateDisplayName(fullName);

      final String orgCode = _generateOrgCode(organizationName);

      final docRef = await _firestore.collection(_organizationsCollection).add({
        'name': organizationName,
        'slug': organizationName
            .toLowerCase()
            .replaceAll(' ', '-')
            .replaceAll(RegExp(r'[^a-z0-9-]'), ''),
        'orgCode': orgCode,
        'adminEmail': email,
        'phoneNumber': phoneNumber,
        'timezone': 'Asia/Karachi',
        'planType': 'free',
        'isActive': true,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      final UserModel newUser = UserModel(
        id: credential.user!.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        organizationCode: orgCode,
        role: UserRole.admin,
        organizationId: docRef.id,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(_usersCollection)
          .doc(credential.user!.uid)
          .set(newUser.toMap());

      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // ── Register Resident ─────────────────────────────────────────
  Future<UserModel?> registerResident({
    required String email,
    required String password,
    required String fullName,
    required String organizationCode,
    String? phoneNumber,
    String? houseNumber,
    String? streetNumber,
  }) async {
    try {
      final orgSnapshot = await _firestore
          .collection(_organizationsCollection)
          .where('orgCode', isEqualTo: organizationCode.toUpperCase())
          .get();

      if (orgSnapshot.docs.isEmpty) {
        throw Exception(
            'Invalid organization code. Please check and try again.');
      }

      final orgDoc = orgSnapshot.docs.first;
      final String organizationId = orgDoc.id;

      final UserCredential credential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user!.updateDisplayName(fullName);

      final UserModel newUser = UserModel(
        id: credential.user!.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        houseNumber: houseNumber,
        streetNumber: streetNumber,
        organizationCode: organizationCode.toUpperCase(),
        role: UserRole.customer,
        organizationId: organizationId,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(_usersCollection)
          .doc(credential.user!.uid)
          .set(newUser.toMap());

      return newUser;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    } catch (e) {
      throw Exception('$e');
    }
  }

  // ── Login ─────────────────────────────────────────────────────
  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final UserModel? user = await getUserById(credential.user!.uid);

      await _firestore
          .collection(_usersCollection)
          .doc(credential.user!.uid)
          .update({
        'lastLoginAt': DateTime.now().toIso8601String(),
      });

      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // ── Logout ────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  // ── Get User By ID ────────────────────────────────────────────
  Future<UserModel?> getUserById(String userId) async {
    try {
      final DocumentSnapshot doc =
      await _firestore.collection(_usersCollection).doc(userId).get();

      if (doc.exists) {
        return UserModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // ── Reset Password ────────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    }
  }

  // ── Update User Profile ───────────────────────────────────────
  Future<UserModel?> updateUserProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
    String? houseNumber,
    String? streetNumber,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updates['fullName'] = fullName;
      if (phoneNumber != null) updates['phoneNumber'] = phoneNumber;
      if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;
      if (houseNumber != null) updates['houseNumber'] = houseNumber;
      if (streetNumber != null) updates['streetNumber'] = streetNumber;

      await _firestore.collection(_usersCollection).doc(userId).update(updates);

      return await getUserById(userId);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // ── Get Users By Organization ─────────────────────────────────
  Future<List<UserModel>> getUsersByOrganization(String organizationId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_usersCollection)
          .where('organizationId', isEqualTo: organizationId)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get users: $e');
    }
  }

  // ── Get Organization By Code ──────────────────────────────────
  Future<Map<String, dynamic>?> getOrganizationByCode(String orgCode) async {
    try {
      final snapshot = await _firestore
          .collection(_organizationsCollection)
          .where('orgCode', isEqualTo: orgCode.toUpperCase())
          .get();

      if (snapshot.docs.isEmpty) return null;
      return {
        ...snapshot.docs.first.data(),
        'id': snapshot.docs.first.id,
      };
    } catch (e) {
      throw Exception('Failed to get organization: $e');
    }
  }

  // ── Get Organization By ID ────────────────────────────────────
  Future<Map<String, dynamic>?> getOrganizationById(String orgId) async {
    try {
      final doc = await _firestore
          .collection(_organizationsCollection)
          .doc(orgId)
          .get();

      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get organization: $e');
    }
  }

  // ── Invite Team Member ────────────────────────────────────────
  Future<UserModel?> inviteTeamMember({
    required String email,
    required String password,
    required String fullName,
    required String organizationId,
    required String organizationCode,
    required String role,
    String? phoneNumber,
    required String adminEmail,
    required String adminPassword,
  }) async {
    try {
      // Step 1: Create team member Firebase account
      final UserCredential credential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user!.updateDisplayName(fullName);

      // Step 2: Save to Firestore
      final UserModel newUser = UserModel(
        id: credential.user!.uid,
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
        organizationCode: organizationCode,
        role: UserRole.fromString(role),
        organizationId: organizationId,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection(_usersCollection)
          .doc(credential.user!.uid)
          .set(newUser.toMap());

      // Step 3: Send password setup email to invitee
      await _auth.sendPasswordResetEmail(email: email);
      _logger.info('Password setup email sent to $email');

      // Step 4: Re-login as admin immediately
      await _auth.signInWithEmailAndPassword(
        email: adminEmail,
        password: adminPassword,
      );

      _logger.info('Member created. Admin session restored.');
      return newUser;
    } on FirebaseAuthException catch (e) {
      try {
        await _auth.signInWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );
      } catch (_) {}
      _logger.warning('FirebaseAuthException during invite: ${e.code}');
      throw Exception(_handleAuthException(e));
    } catch (e) {
      try {
        await _auth.signInWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );
      } catch (_) {}
      _logger.severe('Failed to invite team member: $e');
      throw Exception('Failed to invite team member: $e');
    }
  }

  // ── Deactivate Team Member ────────────────────────────────
  Future<void> deactivateUser(String userId) async {
    try {
      await _firestore.collection(_usersCollection).doc(userId).update({
        'isActive': false,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to deactivate user: $e');
    }
  }

  // ── Reactivate Team Member ────────────────────────────────
  Future<void> reactivateUser(String userId) async {
    try {
      await _firestore.collection(_usersCollection).doc(userId).update({
        'isActive': true,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to reactivate user: $e');
    }
  }

  // ── Handle Firebase Auth Errors ───────────────────────────────
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}
