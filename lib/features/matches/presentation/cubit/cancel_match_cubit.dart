import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/use_cases/cancel_match_use_case.dart';
import 'cancel_match_state.dart';

class CancelMatchCubit extends Cubit<CancelMatchState>
    with SafeEmitCubitMixin<CancelMatchState> {
  CancelMatchCubit({required this.cancelMatchUseCase})
    : super(const CancelMatchInitial());

  final CancelMatchUseCase cancelMatchUseCase;

  Future<void> cancel(
    String matchId, {
    required String teamId,
    required String reason,
  }) async {
    if (state is CancelMatchLoading) return;
    emitIfOpen(const CancelMatchLoading());
    final result = await cancelMatchUseCase(
      matchId,
      teamId: teamId,
      reason: reason,
    );
    result.when(
      success: (_) => emitIfOpen(const CancelMatchSuccess()),
      failure: (failure) => emitIfOpen(CancelMatchError(failure.message)),
    );
  }
}
