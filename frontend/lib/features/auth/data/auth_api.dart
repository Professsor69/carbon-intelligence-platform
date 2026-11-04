import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exceptions.dart';
import '../../../core/storage/secure_storage.dart';
import '../models/user_model.dart';

class AuthApi {
  final ApiClient _client;

  AuthApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<UserModel> login({
    required String email,
    required String password,
    required AccountType accountType,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.login,
        data: {
          'email': email.trim(),
          'password': password,
          'account_type': accountType == AccountType.personal ? 'personal' : 'enterprise',
          'remember_me': rememberMe,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;

      await CISecureStorage.instance.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await CISecureStorage.instance.saveAccountType(
        accountType == AccountType.enterprise ? 'enterprise' : 'personal',
      );

      final userJson = data['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> registerPersonal({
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
    try {
      final response = await _client.dio.post(
        ApiEndpoints.registerPersonal,
        data: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'email': email.trim(),
          'password': password,
          'confirm_password': confirmPassword,
          'country': country,
          'city': city,
          'occupation': occupation,
          'sustainability_goals': sustainabilityGoals,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;

      await CISecureStorage.instance.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await CISecureStorage.instance.saveAccountType('personal');

      final userJson = data['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel> registerEnterprise({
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
    try {
      final response = await _client.dio.post(
        ApiEndpoints.registerEnterprise,
        data: {
          'full_name': fullName.trim(),
          'work_email': workEmail.trim(),
          'phone': phone,
          'password': password,
          'confirm_password': confirmPassword,
          'organization_name': organizationName.trim(),
          'website': website,
          'industry': industry,
          'country': country,
          'organization_size': organizationSize,
          'sustainability_objectives': sustainabilityObjectives,
          'carbon_accounting_needs': carbonAccountingNeeds,
          'reporting_frameworks': reportingFrameworks,
          'workspace_name': workspaceName,
          'invite_emails': inviteEmails ?? [],
        },
      );

      final data = response.data as Map<String, dynamic>;
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'] as String;

      await CISecureStorage.instance.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await CISecureStorage.instance.saveAccountType('enterprise');

      final userJson = data['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final token = await CISecureStorage.instance.getAccessToken();
    if (token == null || token.isEmpty) return null;

    try {
      final response = await _client.dio.get(ApiEndpoints.authMe);
      final userJson = response.data as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException catch (_) {
      return null;
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _client.dio.post(
        ApiEndpoints.forgotPassword,
        data: {'email': email.trim()},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Best-effort backend notification
    }
    await CISecureStorage.instance.clearAll();
  }
}
