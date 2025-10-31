class PcSpecs {
  final String cpu;
  final String gpu;
  final int ram;
  final String storage;

  PcSpecs({
    required this.cpu,
    required this.gpu,
    required this.ram,
    required this.storage,
  });

  factory PcSpecs.fromJson(Map<String, dynamic> json) {
    return PcSpecs(
      cpu: json['cpu'] ?? '',
      gpu: json['gpu'] ?? '',
      ram: json['ram'] ?? 8,
      storage: json['storage'] ?? '256GB SSD',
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

class UserPreferences {
  final String theme;
  final List<String> favoriteGenres;
  final List<String> likedGames;
  final List<String> dislikedGames;

  UserPreferences({
    required this.theme,
    this.favoriteGenres = const [],
    this.likedGames = const [],
    this.dislikedGames = const [],
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      theme: json['theme'] ?? 'light',
      favoriteGenres: json['favoriteGenres'] != null
          ? List<String>.from(json['favoriteGenres'])
          : [],
      likedGames: json['likedGames'] != null
          ? List<String>.from(json['likedGames'].map((g) => g.toString()))
          : [],
      dislikedGames: json['dislikedGames'] != null
          ? List<String>.from(json['dislikedGames'].map((g) => g.toString()))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'theme': theme,
      'favoriteGenres': favoriteGenres,
      'likedGames': likedGames,
      'dislikedGames': dislikedGames,
    };
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String avatar;
  final PcSpecs? pcSpecs;
  final List<String> favorites;
  final UserPreferences preferences;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.avatar,
    this.pcSpecs,
    this.favorites = const [],
    required this.preferences,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'] ?? 'https://ui-avatars.com/api/?name=User',
      pcSpecs: json['pcSpecs'] != null ? PcSpecs.fromJson(json['pcSpecs']) : null,
      favorites: json['favorites'] != null
          ? List<String>.from(json['favorites'].map((f) {
              if (f is String) return f;
              if (f is Map) return f['_id'] ?? '';
              return '';
            }))
          : [],
      preferences: json['preferences'] != null
          ? UserPreferences.fromJson(json['preferences'])
          : UserPreferences(theme: 'light'),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'pcSpecs': pcSpecs?.toJson(),
      'favorites': favorites,
      'preferences': preferences.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? avatar,
    PcSpecs? pcSpecs,
    List<String>? favorites,
    UserPreferences? preferences,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      pcSpecs: pcSpecs ?? this.pcSpecs,
      favorites: favorites ?? this.favorites,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
