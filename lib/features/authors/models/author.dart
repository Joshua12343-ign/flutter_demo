class Author {
  final String id;
  final String name;
  final String bio;
  final String avatarUrl;
  final List<String> publications;
  final int followers;

  Author({
    required this.id,
    required this.name,
    required this.bio,
    required this.avatarUrl,
    required this.publications,
    required this.followers,
  });

  factory Author.fromFirestore(String id, Map<String, dynamic> data) {
    return Author(
      id: id,
      name: data['name'] ?? '',
      bio: data['bio'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      publications: List<String>.from(data['publications'] ?? []),
      followers: data['followers'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'publications': publications,
      'followers': followers,
    };
  }
}
