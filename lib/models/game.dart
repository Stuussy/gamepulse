class GameRequirements {
  final String cpu;
  final String gpu;
  final int ram;
  final String storage;

  GameRequirements({
    required this.cpu,
    required this.gpu,
    required this.ram,
    required this.storage,
  });

  factory GameRequirements.fromJson(Map<String, dynamic> json) {
    return GameRequirements(
      cpu: json['cpu'] ?? '',
      gpu: json['gpu'] ?? '',
      ram: json['ram'] ?? 8,
      storage: json['storage'] ?? '50GB',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cpu': cpu,
      'gpu': gpu,
      'ram': ram,
      'storage': storage,
    };
  }
}

class GameRequirementsFull {
  final GameRequirements min;
  final GameRequirements rec;

  GameRequirementsFull({
    required this.min,
    required this.rec,
  });

  factory GameRequirementsFull.fromJson(Map<String, dynamic> json) {
    return GameRequirementsFull(
      min: GameRequirements.fromJson(json['min'] ?? {}),
      rec: GameRequirements.fromJson(json['rec'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min.toJson(),
      'rec': rec.toJson(),
    };
  }
}

class AvgFps {
  final int low;
  final int medium;
  final int high;

  AvgFps({
    required this.low,
    required this.medium,
    required this.high,
  });

  factory AvgFps.fromJson(Map<String, dynamic> json) {
    return AvgFps(
      low: json['low'] ?? 30,
      medium: json['medium'] ?? 60,
      high: json['high'] ?? 120,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'low': low,
      'medium': medium,
      'high': high,
    };
  }
}

class GameCompatibility {
  final String status; // not_compatible, minimum, recommended
  final String message;
  final int estimatedFps;
  final String quality;

  GameCompatibility({
    required this.status,
    required this.message,
    required this.estimatedFps,
    required this.quality,
  });

  factory GameCompatibility.fromJson(Map<String, dynamic> json) {
    return GameCompatibility(
      status: json['status'] ?? 'not_compatible',
      message: json['message'] ?? '',
      estimatedFps: json['estimatedFps'] ?? 0,
      quality: json['quality'] ?? 'unplayable',
    );
  }

  bool get canRun => status != 'not_compatible';
}

class Game {
  final String id;
  final String title;
  final List<String> genre;
  final String publisher;
  final int releaseYear;
  final String description;
  final String image;
  final String trailerUrl;
  final GameRequirementsFull requirements;
  final AvgFps avgFps;
  final double rating;
  final List<String> tags;
  final DateTime createdAt;
  final GameCompatibility? compatibility;

  Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.publisher,
    required this.releaseYear,
    required this.description,
    required this.image,
    required this.trailerUrl,
    required this.requirements,
    required this.avgFps,
    required this.rating,
    this.tags = const [],
    required this.createdAt,
    this.compatibility,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      genre: json['genre'] != null ? List<String>.from(json['genre']) : [],
      publisher: json['publisher'] ?? '',
      releaseYear: json['releaseYear'] ?? 2024,
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      trailerUrl: json['trailerUrl'] ?? '',
      requirements: GameRequirementsFull.fromJson(json['requirements'] ?? {}),
      avgFps: AvgFps.fromJson(json['avgFps'] ?? {}),
      rating: (json['rating'] ?? 7.5).toDouble(),
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      compatibility: json['compatibility'] != null
          ? GameCompatibility.fromJson(json['compatibility'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'genre': genre,
      'publisher': publisher,
      'releaseYear': releaseYear,
      'description': description,
      'image': image,
      'trailerUrl': trailerUrl,
      'requirements': requirements.toJson(),
      'avgFps': avgFps.toJson(),
      'rating': rating,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Game copyWith({
    GameCompatibility? compatibility,
  }) {
    return Game(
      id: id,
      title: title,
      genre: genre,
      publisher: publisher,
      releaseYear: releaseYear,
      description: description,
      image: image,
      trailerUrl: trailerUrl,
      requirements: requirements,
      avgFps: avgFps,
      rating: rating,
      tags: tags,
      createdAt: createdAt,
      compatibility: compatibility ?? this.compatibility,
    );
  }
}
