import 'package:json_annotation/json_annotation.dart';

part 'create_upload_request_body.g.dart';

enum MediaPurpose {
  @JsonValue(2)
  avatar,
  @JsonValue(5)
  teamLogo,
}

@JsonSerializable()
class CreateUploadRequestBody {
  const CreateUploadRequestBody({required this.purpose});

  final MediaPurpose purpose;

  factory CreateUploadRequestBody.fromJson(Map<String, dynamic> json) =>
      CreateUploadRequestBody(
        purpose: switch (json['purpose']) {
          2 => MediaPurpose.avatar,
          5 => MediaPurpose.teamLogo,
          _ => throw ArgumentError.value(
            json['purpose'],
            'purpose',
            'Unsupported media purpose',
          ),
        },
      );

  Map<String, dynamic> toJson() => {
    'purpose': switch (purpose) {
      MediaPurpose.avatar => 2,
      MediaPurpose.teamLogo => 5,
    },
  };
}
