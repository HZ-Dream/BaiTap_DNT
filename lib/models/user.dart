class User {
  final String id;
  final String username;
  final String email;
  final String avatarUrl;
  List<String> likedSongIds;
  List<String> playlistIds;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.avatarUrl = '',
    this.likedSongIds = const [],
    this.playlistIds = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      likedSongIds: List<String>.from(json['likedSongIds'] ?? []),
      playlistIds: List<String>.from(json['playlistIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'likedSongIds': likedSongIds,
      'playlistIds': playlistIds,
    };
  }
}
