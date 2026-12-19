import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/apis/team_availability_api_service.dart';
import '../../data/models/team_availability_model.dart';

sealed class TeamAvailabilityState {
  const TeamAvailabilityState();
}

class TeamAvailabilityInitial extends TeamAvailabilityState {
  const TeamAvailabilityInitial();
}

class TeamAvailabilityLoading extends TeamAvailabilityState {
  const TeamAvailabilityLoading();
}

class TeamAvailabilitySuccess extends TeamAvailabilityState {
  const TeamAvailabilitySuccess(this.value);
  final TeamAvailabilityModel value;
}

class TeamAvailabilityError extends TeamAvailabilityState {
  const TeamAvailabilityError(this.message);
  final String message;
}

class TeamAvailabilityCubit extends Cubit<TeamAvailabilityState> {
  TeamAvailabilityCubit({required this.api})
    : super(const TeamAvailabilityInitial());

  final TeamAvailabilityApiService api;

  Future<void> load({
    required String teamId,
    required String callerTeamId,
    required DateTime fromUtc,
    required DateTime toUtc,
    required int durationMinutes,
  }) async {
    emit(const TeamAvailabilityLoading());
    try {
      final value = await api.getAvailability(
        teamId: teamId,
        callerTeamId: callerTeamId,
        fromUtc: fromUtc,
        toUtc: toUtc,
        durationMinutes: durationMinutes,
      );
      if (!isClosed) emit(TeamAvailabilitySuccess(value));
    } catch (_) {
      if (!isClosed) {
        emit(const TeamAvailabilityError('matches.availability.load_failed'));
      }
    }
  }
}
