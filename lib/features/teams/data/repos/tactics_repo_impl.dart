import 'dart:convert';

import '../../../../core/local_storage/secure_storage.dart';
import '../apis/teams_api_service.dart';
import '../../domain/repos/tactics_repo.dart';
import '../models/tactics_board_model.dart';

class TacticsRepoImpl implements TacticsRepo {
  const TacticsRepoImpl({required this.teamsApiService});

  final TeamsApiService teamsApiService;

  static String keyFor(String teamId) => 'tactics_board_$teamId';

  @override
  Future<TacticsBoardModel?> load(String teamId) async {
    final raw = await SharedPrefHelper.getString(keyFor(teamId));
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic>
          ? TacticsBoardModel.fromJson(decoded)
          : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(String teamId, TacticsBoardModel board) async {
    await teamsApiService.saveTactics(teamId, board);
    await SharedPrefHelper.setData(keyFor(teamId), jsonEncode(board.toJson()));
  }
}
