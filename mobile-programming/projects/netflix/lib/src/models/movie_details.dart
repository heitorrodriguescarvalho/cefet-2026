import 'dart:convert';

class MovieDetails {
  final String imdbId;
  final String title;
  final String year;
  final String poster;
  final String plot;
  final String genre;
  final String actors;
  final String diorector;
  final String runtime;
  final String imdbRating;

  const MovieDetails({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.poster,
    required this.plot,
    required this.genre,
    required this.actors,
    required this.diorector,
    required this.runtime,
    required this.imdbRating,
  });

  MovieDetails copyWith({
    String? imdbId,
    String? title,
    String? year,
    String? poster,
    String? plot,
    String? genre,
    String? actors,
    String? diorector,
    String? runtime,
    String? imdbRating,
  }) {
    return MovieDetails(
      imdbId: imdbId ?? this.imdbId,
      title: title ?? this.title,
      year: year ?? this.year,
      poster: poster ?? this.poster,
      plot: plot ?? this.plot,
      genre: genre ?? this.genre,
      actors: actors ?? this.actors,
      diorector: diorector ?? this.diorector,
      runtime: runtime ?? this.runtime,
      imdbRating: imdbRating ?? this.imdbRating,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'imdbId': imdbId,
      'title': title,
      'year': year,
      'poster': poster,
      'plot': plot,
      'genre': genre,
      'actors': actors,
      'diorector': diorector,
      'runtime': runtime,
      'imdbRating': imdbRating,
    };
  }

  factory MovieDetails.fromMap(Map<String, dynamic> map) {
    return MovieDetails(
      imdbId: map['imdbID'] as String,
      title: map['Title'] as String,
      year: map['Year'] as String,
      poster: map['Poster'] as String,
      plot: map['Plot'] as String,
      genre: map['Genre'] as String,
      actors: map['Actors'] as String,
      diorector: map['Diorector'] as String,
      runtime: map['Runtime'] as String,
      imdbRating: map['imdbRating'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory MovieDetails.fromJson(String source) =>
      MovieDetails.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'MovieDetails(imdbId: $imdbId, title: $title, year: $year, poster: $poster, plot: $plot, genre: $genre, actors: $actors, diorector: $diorector, runtime: $runtime, imdbRating: $imdbRating)';
  }

  @override
  bool operator ==(covariant MovieDetails other) {
    if (identical(this, other)) return true;

    return other.imdbId == imdbId &&
        other.title == title &&
        other.year == year &&
        other.poster == poster &&
        other.plot == plot &&
        other.genre == genre &&
        other.actors == actors &&
        other.diorector == diorector &&
        other.runtime == runtime &&
        other.imdbRating == imdbRating;
  }

  @override
  int get hashCode {
    return imdbId.hashCode ^
        title.hashCode ^
        year.hashCode ^
        poster.hashCode ^
        plot.hashCode ^
        genre.hashCode ^
        actors.hashCode ^
        diorector.hashCode ^
        runtime.hashCode ^
        imdbRating.hashCode;
  }
}
