class CreateEventRequest {
  CreateEventRequest({
    this.eventName,
    this.zipCode,
    this.location,
    this.eventStartDate,
    this.eventEndDate,
    this.eventStartTime,
    this.eventEndTime,
  });

  String? eventName;
  String? zipCode;
  String? location;
  String? eventStartDate;
  String? eventEndDate;
  String? eventStartTime;
  String? eventEndTime;

  Map<String, dynamic> toMap() {
    return {
      'eventName': eventName,
      'zipCode': zipCode,
      'location': location,
      'eventStartDate': eventStartDate,
      'eventEndDate': eventEndDate,
      'eventStartTime': eventStartTime,
      'eventEndTime': eventEndTime,
    };
  }

  CreateEventRequest copyWith({
    final String? eventName,
    final String? zipCode,
    final String? location,
    final String? eventStartDate,
    final String? eventEndDate,
    final String? eventStartTime,
    final String? eventEndTime,
  }) {
    return CreateEventRequest(
      eventName: eventName ?? this.eventName,
      zipCode: zipCode ?? this.zipCode,
      location: location ?? this.location,
      eventStartDate: eventStartDate ?? this.eventStartDate,
      eventEndDate: eventEndDate ?? this.eventEndDate,
      eventStartTime: eventStartTime ?? this.eventStartTime,
      eventEndTime: eventEndTime ?? this.eventEndTime,
    );
  }
}
