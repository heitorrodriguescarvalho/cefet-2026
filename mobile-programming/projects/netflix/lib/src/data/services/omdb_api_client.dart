import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:netflix/src/core/constants.dart';

class OmdbApiClient {
  final http.Client client;

  OmdbApiClient({required this.client});

  Future<Map<String, dynamic>> searchMovies(String query) async {
    String uri =
        "${AppConstants.omdbBaseUrl}?apikey=${AppConstants.omdbApiKey}&s=$query";
    final url = Uri.parse(uri);
    final response = await client.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        "Failed to fetch movies from OMDB API. Status code: ${response.statusCode}",
      );
    }
  }

  Future<Map<String, dynamic>> getMovieDetails(String imdbId) async {
    String uri =
        "${AppConstants.omdbBaseUrl}?apikey=${AppConstants.omdbApiKey}&i=$imdbId";
    final url = Uri.parse(uri);
    final response = await client.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        "Failed to fetch movies from OMDB API. Status code: ${response.statusCode}",
      );
    }
  }
}
