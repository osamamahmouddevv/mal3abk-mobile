class UpdateMatchAttendanceRequestBody {
  const UpdateMatchAttendanceRequestBody(this.status);

  final int status;

  Map<String, dynamic> toJson() => <String, dynamic>{'status': status};
}
