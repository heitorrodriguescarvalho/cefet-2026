import 'package:netflix/src/data/services/omdb_api_client.dart';
import 'package:netflix/src/models/movie_details.dart';
import 'package:netflix/src/models/movies.dart';

class MoviesRepository {
  final OmdbApiClient apiClient;

  MoviesRepository({required this.apiClient});

  Future<List<Movie>> searchMovies(String query) async {
    try {
      final data = await apiClient.searchMovies(query);

      if (data["Response"] == "True") {
        final List results = data["Search"];

        return results.map((json) => Movie.fromMap(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception("Failed to query api: $e");
    }
  }

  Future<MovieDetails> getMovieDetails(String imdbId) async {
    try {
      final data = await apiClient.getMovieDetails(imdbId);

      if (data["Response"] == "True") {
        return MovieDetails.fromMap(data);
      } else {
        throw Exception(
          data["Error"] ?? "Unknown error on query movie details",
        );
      }
    } catch (e) {
      throw Exception("Failed to query api: $e");
    }
  }
}
