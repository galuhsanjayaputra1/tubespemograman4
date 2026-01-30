class User {
  final int id;
  final String username;
  final String name;
  final String? npm;
  final String? university;
  final String? photo;
  final String category;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.name,
    this.npm,
    this.university,
    this.photo,
    required this.category,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      name: json['name'],
      npm: json['npm'],
      university: json['university'],
      photo: json['photo'],
      category: json['category'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'npm': npm,
      'university': university,
      'photo': photo,
      'category': category,
      'role': role,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';
}
