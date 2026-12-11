import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/teams/data/models/tactics_board_model.dart';
import 'package:mal3abk/features/teams/domain/repos/tactics_repo.dart';
import 'package:mal3abk/features/teams/presentation/cubit/tactical_board_cubit.dart';
import 'package:mal3abk/features/teams/presentation/cubit/tactical_board_state.dart';

class _FakeTacticsRepo implements TacticsRepo {
  TacticsBoardModel? board;

  @override
  Future<TacticsBoardModel?> load(String teamId) async => board;

  @override
  Future<void> save(String teamId, TacticsBoardModel board) async {
    this.board = board;
  }
}

void main() {
  test('tactics payload round-trips nullable player slots', () {
    const board = TacticsBoardModel(
      playersPerSide: 5,
      formationName: '1-2-1',
      slots: ['player-1', null, 'player-2', null, 'player-3'],
    );

    final copy = TacticsBoardModel.fromJson(board.toJson());

    expect(copy.playersPerSide, 5);
    expect(copy.formationName, '1-2-1');
    expect(copy.slots, board.slots);
  });

  test('tapping two players swaps their shared slots', () async {
    final repo = _FakeTacticsRepo();
    final cubit = TacticalBoardCubit(tacticsRepo: repo);
    addTearDown(cubit.close);

    await cubit.load('team-1', ['player-1', 'player-2', 'player-3']);
    cubit.tapSlot(0);
    expect((cubit.state as TacticalBoardSuccess).selectedSlot, 0);

    cubit.tapSlot(1);
    final state = cubit.state as TacticalBoardSuccess;
    expect(state.selectedSlot, isNull);
    expect(state.board.slots.take(2), ['player-2', 'player-1']);

    await Future<void>.delayed(Duration.zero);
    expect(repo.board?.slots.take(2), ['player-2', 'player-1']);
  });
}
