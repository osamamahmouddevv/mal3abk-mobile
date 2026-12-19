import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/apis/chat_api_service.dart';

class ChatUnreadState {
  const ChatUnreadState({this.summary, this.isLoading = false});

  final ChatUnreadSummaryModel? summary;
  final bool isLoading;
}

class ChatUnreadCubit extends Cubit<ChatUnreadState>
    with SafeEmitCubitMixin<ChatUnreadState> {
  ChatUnreadCubit({required this.api}) : super(const ChatUnreadState());

  final ChatApiService api;

  Future<void> load() async {
    emitIfOpen(ChatUnreadState(summary: state.summary, isLoading: true));
    try {
      emitIfOpen(ChatUnreadState(summary: await api.getUnreadSummary()));
    } catch (_) {
      emitIfOpen(ChatUnreadState(summary: state.summary));
    }
  }
}
