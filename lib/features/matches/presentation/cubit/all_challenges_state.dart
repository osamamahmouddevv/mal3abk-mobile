import '../../data/models/global_challenge_model.dart';

sealed class AllChallengesState {
  const AllChallengesState();
}

class AllChallengesInitial extends AllChallengesState {
  const AllChallengesInitial();
}

class AllChallengesLoading extends AllChallengesState {
  const AllChallengesLoading();
}

class AllChallengesSuccess extends AllChallengesState {
  const AllChallengesSuccess({
    required this.items,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  final List<GlobalChallengeModel> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  AllChallengesSuccess copyWith({
    List<GlobalChallengeModel>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) => AllChallengesSuccess(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );
}

class AllChallengesError extends AllChallengesState {
  const AllChallengesError(this.message);

  final String message;
}
