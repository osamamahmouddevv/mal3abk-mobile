import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/apis/chat_api_service.dart';

class ChatUnreadState {
  const ChatUnreadState({this.summary, this.isLoading = false});

  final ChatUnreadSummaryModel? summary;
  final bool isLoading;
}

class ChatUnreadCubit extends Cubit<ChatUnreadState> {
  ChatUnreadCubit({required this.api}) : super(const ChatUnreadState());

  final ChatApiService api;

  Future<void> load() async {
    emit(ChatUnreadState(summary: state.summary, isLoading: true));
    try {
      emit(ChatUnreadState(summary: await api.getUnreadSummary()));
    } catch (_) {
      emit(ChatUnreadState(summary: state.summary));
    }
  }
}
