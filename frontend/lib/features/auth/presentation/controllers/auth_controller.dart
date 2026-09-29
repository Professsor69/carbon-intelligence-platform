import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_api.dart';
import '../../models/user_model.dart';
import '../../../../core/api/api_exceptions.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi();
});

class AuthController extends StateNotifier<AuthState> {
  final AuthApi _authApi;

  AuthController(this._authApi) : super(const AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    try {
      final user = await _authApi.getCurrentUser();
      if (user != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          user: null,
        );
      }
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
      );
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required AccountType accountType,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _authApi.login(
        email: email,
        password: password,
        accountType: accountType,
        rememberMe: rememberMe,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'An unexpected authentication error occurred',
      );
      return false;
    }
  }

  Future<bool> registerPersonal({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    String? country,
    String? city,
    String? occupation,
    String? sustainabilityGoals,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _authApi.registerPersonal(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        country: country,
        city: city,
        occupation: occupation,
        sustainabilityGoals: sustainabilityGoals,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Registration failed. Please check inputs and try again.',
      );
      return false;
    }
  }

  Future<bool> registerEnterprise({
    required String fullName,
    required String workEmail,
    String? phone,
    required String password,
    required String confirmPassword,
    required String organizationName,
    String? website,
    String? industry,
    String? country,
    String? organizationSize,
    String? sustainabilityObjectives,
    String? carbonAccountingNeeds,
    String? reportingFrameworks,
    String? workspaceName,
    List<String>? inviteEmails,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _authApi.registerEnterprise(
        fullName: fullName,
        workEmail: workEmail,
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
        organizationName: organizationName,
        website: website,
        industry: industry,
        country: country,
        organizationSize: organizationSize,
        sustainabilityObjectives: sustainabilityObjectives,
        carbonAccountingNeeds: carbonAccountingNeeds,
        reportingFrameworks: reportingFrameworks,
        workspaceName: workspaceName,
        inviteEmails: inviteEmails,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Enterprise onboarding failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      await _authApi.forgotPassword(email);
      state = state.copyWith(status: AuthStatus.unauthenticated, errorMessage: null);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: 'Password reset request failed');
      return false;
    }
  }

  Future<void> logout() async {
    await _authApi.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final api = ref.watch(authApiProvider);
  return AuthController(api);
});
