import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../models/activity_model.dart';
import '../models/carbon_models.dart';

class PersonalApi {
  final ApiClient _client;

  PersonalApi({ApiClient? client}) : _client = client ?? ApiClient();

  Future<TodayCarbonModel> getTodayCarbon() async {
    try {
      final response = await _client.dio.get('/personal/carbon/today');
      return TodayCarbonModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<HistoryCarbonModel> getCarbonHistory({int days = 7}) async {
    try {
      final response = await _client.dio.get(
        '/personal/carbon/history',
        queryParameters: {'days': days},
      );
      return HistoryCarbonModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<BreakdownCarbonModel> getCarbonBreakdown() async {
    try {
      final response = await _client.dio.get('/personal/carbon/breakdown');
      return BreakdownCarbonModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<PersonalActivityModel>> getActivities({int limit = 50, int offset = 0}) async {
    try {
      final response = await _client.dio.get(
        '/personal/activities',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      final list = (response.data as List<dynamic>)
          .map((e) => PersonalActivityModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PersonalActivityModel> createActivity({
    required DateTime activityDate,
    required String category,
    required String activityType,
    required double amount,
    required String unit,
    String? region,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(activityDate);
      final response = await _client.dio.post(
        '/personal/activities',
        data: {
          'activity_date': dateStr,
          'category': category.toLowerCase(),
          'activity_type': activityType.toLowerCase(),
          'amount': amount,
          'unit': unit,
          'region': region ?? 'GLOBAL',
          'activity_metadata': metadata,
        },
      );
      return PersonalActivityModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<PersonalActivityModel> updateActivity(
    String id, {
    DateTime? activityDate,
    String? activityType,
    double? amount,
    String? unit,
    String? region,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (activityDate != null) {
        data['activity_date'] = DateFormat('yyyy-MM-dd').format(activityDate);
      }
      if (activityType != null) data['activity_type'] = activityType.toLowerCase();
      if (amount != null) data['amount'] = amount;
      if (unit != null) data['unit'] = unit;
      if (region != null) data['region'] = region;
      if (metadata != null) data['activity_metadata'] = metadata;

      final response = await _client.dio.patch('/personal/activities/$id', data: data);
      return PersonalActivityModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> deleteActivity(String id) async {
    try {
      await _client.dio.delete('/personal/activities/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<EmissionFactorModel>> getEmissionFactors() async {
    try {
      final response = await _client.dio.get('/personal/emission-factors');
      final list = (response.data as List<dynamic>)
          .map((e) => EmissionFactorModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
