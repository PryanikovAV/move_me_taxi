class User {
  final String id;
  final String role;
  final String name;
  final String phone;
  final String email;
  final double rating;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    required this.email,
    this.rating = 5.0,
  });
}
