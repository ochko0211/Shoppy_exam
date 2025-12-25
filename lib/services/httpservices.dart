import 'dart:convert';

import 'package:http/http.dart' as http;

class HttpService {
  final String BASEURL = 'https://fakestoreapi.com';
  HttpService();

  Future<dynamic> getData(String endpoint, String? token) async {
    try {
      final response = await http.get(
        Uri.parse('$BASEURL/$endpoint'),
        headers: {
          'Content-type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(('Failed to load data'));
      }
    } catch (e) {
      Future.error(e.toString());
    }
  }
}
