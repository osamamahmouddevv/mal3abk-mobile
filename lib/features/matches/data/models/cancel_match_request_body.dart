class CancelMatchRequestBody {
  const CancelMatchRequestBody({this.reason});

  final String? reason;

  Map<String, dynamic> toJson() => {
    if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
  };
}
