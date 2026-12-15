class RespondCaptaincyOfferRequestBody {
  const RespondCaptaincyOfferRequestBody({required this.accept});

  final bool accept;

  Map<String, dynamic> toJson() => {'accept': accept};
}
