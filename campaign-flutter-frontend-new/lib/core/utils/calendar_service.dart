import 'package:dio/dio.dart';

class MicrosoftCalendarService {
  MicrosoftCalendarService(this.accessToken) {
    _dioClient.options.headers = {
      Headers.contentTypeHeader: 'application/json',
    };
    _dioClient.options.headers['Authorization'] = 'Bearer $accessToken';
  }

  final String accessToken;
  final _dioClient = Dio();

  Future<List<dynamic>> getCalendarEvents() async {
    const url = "https://graph.microsoft.com/v1.0/me/calendar/events";
    final response = await _dioClient.get(
      url,
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return data?["value"]; // List of calendar events
    } else {
      throw Exception("Failed to fetch calendar events");
    }
  }
}
