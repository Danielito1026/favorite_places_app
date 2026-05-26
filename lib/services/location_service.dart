import 'dart:async';
import 'dart:convert' as convert;
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LocationService {
  final http.Client client;

  LocationService({http.Client? client})
    : client = client ?? http.Client();

  Future<String> getFormattedAddress(double latitude, double longitude) async {
    final apiKey = dotenv.get('GOOGLE_MAP_API_KEY');

    final url = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '$latitude,$longitude',
      'key': apiKey,
    });

    final response = await http.get(url);
    final jsonResponse =
        convert.json.decode(response.body) as Map<String, dynamic>;
    final results = jsonResponse['results'] as List<dynamic>;
    return results.first['formatted_address'] as String;
  }
}
