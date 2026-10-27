import 'dart:convert';

class Movie {
  final String imdbId;
  final String title;
  final String year;
  final String poster;

  const Movie({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.poster,
  });

  Movie copyWith({
    String? imdbId,
    String? title,
    String? year,
    String? poster,
  }) {
    return Movie(
      imdbId: imdbId ?? this.imdbId,
      title: title ?? this.title,
      year: year ?? this.year,
      poster: poster ?? this.poster,
    );
  }

  Map<String, dynamic> toMap() {
    return {'imdbId': imdbId, 'title': title, 'year': year, 'poster': poster};
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      imdbId: map['imdbID'] as String,
      title: map['Title'] as String,
      year: map['Year'] as String,
      poster: map['Poster'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory Movie.fromJson(String source) =>
      Movie.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Movie(imdbId: $imdbId, title: $title, year: $year, poster: $poster)';
  }

  @override
  bool operator ==(covariant Movie other) {
    if (identical(this, other)) return true;

    return other.imdbId == imdbId &&
        other.title == title &&
        other.year == year &&
        other.poster == poster;
  }

  @override
  int get hashCode {
    return imdbId.hashCode ^ title.hashCode ^ year.hashCode ^ poster.hashCode;
  }
}
