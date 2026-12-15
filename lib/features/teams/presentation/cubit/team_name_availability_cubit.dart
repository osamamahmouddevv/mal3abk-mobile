import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/team_name_availability_model.dart';
import '../../domain/repos/teams_repo.dart';

sealed class TeamNameAvailabilityState {
  const TeamNameAvailabilityState();
}

class TeamNameAvailabilityInitial extends TeamNameAvailabilityState {
  const TeamNameAvailabilityInitial();
}

class TeamNameAvailabilityChecking extends TeamNameAvailabilityState {
  const TeamNameAvailabilityChecking();
}

class TeamNameAvailabilitySuccess extends TeamNameAvailabilityState {
  const TeamNameAvailabilitySuccess(this.value);

  final TeamNameAvailabilityModel value;
}

class TeamNameAvailabilityError extends TeamNameAvailabilityState {
  const TeamNameAvailabilityError();
}

class TeamNameAvailabilityCubit extends Cubit<TeamNameAvailabilityState> {
  TeamNameAvailabilityCubit({required this.teamsRepo})
    : super(const TeamNameAvailabilityInitial());

  final TeamsRepo teamsRepo;
  Timer? _debounce;

  void check({required String name, required String city}) {
    _debounce?.cancel();
    if (name.trim().length < 2 || city.trim().isEmpty) {
      emit(const TeamNameAvailabilityInitial());
      return;
    }
    emit(const TeamNameAvailabilityChecking());
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      final result = await teamsRepo.checkTeamNameAvailability(
        name: name,
        city: city,
      );
      if (isClosed) return;
      result.when(
        success: (value) => emit(TeamNameAvailabilitySuccess(value)),
        failure: (_) => emit(const TeamNameAvailabilityError()),
      );
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
