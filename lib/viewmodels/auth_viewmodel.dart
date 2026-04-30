import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../core/enums/user_role.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthState _state = AuthState.initial;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isInviting = false;

  AuthState get state => _state;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  AuthService get authService => _authService;

  bool get isAdmin =>
      _currentUser?.role == UserRole.admin ||
          _currentUser?.role == UserRole.superAdmin;
  bool get isManager =>
      _currentUser?.role == UserRole.manager;
  bool get isAgent => _currentUser?.role == UserRole.agent;
  bool get isCustomer =>
      _currentUser?.role == UserRole.customer;
  bool get isStaff =>
      _currentUser?.role == UserRole.admin ||
          _currentUser?.role == UserRole.superAdmin ||
          _currentUser?.role == UserRole.manager ||
          _currentUser?.role == UserRole.agent;

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    _state = AuthState.authenticated;
    notifyListeners();
  }

  void setInviting(bool value) {
    _isInviting = value;
  }

  Future<void> initializeAuth() async {
    _setState(AuthState.loading);
    _authService.authStateChanges.listen((firebaseUser) async {
      if (_isInviting) return;
      if (firebaseUser != null) {
        try {
          final user =
          await _authService.getUserById(firebaseUser.uid);
          if (user != null && user.isActive) {
            _currentUser = user;
            _setState(AuthState.authenticated);
          } else {
            await _authService.logout();
            _setState(AuthState.unauthenticated);
          }
        } catch (e) {
          _setState(AuthState.unauthenticated);
        }
      } else {
        if (!_isInviting) {
          _currentUser = null;
          _setState(AuthState.unauthenticated);
        }
      }
    });
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.loginUser(
        email: email,
        password: password,
      );
      if (user != null) {
        _currentUser = user;
        _setState(AuthState.authenticated);
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerAdmin({
    required String email,
    required String password,
    required String fullName,
    required String organizationName,
    String? phoneNumber,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.registerAdmin(
        email: email,
        password: password,
        fullName: fullName,
        organizationName: organizationName,
        phoneNumber: phoneNumber,
      );
      if (user != null) {
        _currentUser = user;
        _setState(AuthState.authenticated);
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerResident({
    required String email,
    required String password,
    required String fullName,
    required String organizationCode,
    String? phoneNumber,
    String? houseNumber,
    String? streetNumber,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.registerResident(
        email: email,
        password: password,
        fullName: fullName,
        organizationCode: organizationCode,
        phoneNumber: phoneNumber,
        houseNumber: houseNumber,
        streetNumber: streetNumber,
      );
      if (user != null) {
        _currentUser = user;
        _setState(AuthState.authenticated);
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentUser = null;
      _setState(AuthState.unauthenticated);
    } catch (e) {
      _setError(e.toString());
    }
    _setLoading(false);
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _state = AuthState.error;
    notifyListeners();
  }
}