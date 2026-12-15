import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../models/team_availability_model.dart';

class TeamAvailabilityApiService {
  TeamAvailabilityApiService(this._dio);

  final Dio _dio;

  Future<TeamAvailabilityModel> getAvailability({
    required String teamId,
    required String callerTeamId,
    required DateTime fromUtc,
    required DateTime toUtc,
    required int durationMinutes,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.teamAvailability.replaceFirst('{id}', teamId),
      queryParameters: {
        'callerTeamId': callerTeamId,
        'fromUtc': fromUtc.toUtc().toIso8601String(),
        'toUtc': toUtc.toUtc().toIso8601String(),
        'durationMinutes': durationMinutes,
      },
    );
    return TeamAvailabilityModel.fromJson(response.data!);
  }
}
