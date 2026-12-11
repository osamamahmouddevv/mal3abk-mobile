sealed class CancelMatchState {
  const CancelMatchState();
}

class CancelMatchInitial extends CancelMatchState {
  const CancelMatchInitial();
}

class CancelMatchLoading extends CancelMatchState {
  const CancelMatchLoading();
}

class CancelMatchSuccess extends CancelMatchState {
  const CancelMatchSuccess();
}

class CancelMatchError extends CancelMatchState {
  const CancelMatchError(this.message);

  final String message;
}
