class User {
  final int id;
  final String fullname;
  final String username;
  final String email;
  final String? phone;
  final String role;
  final String status;

  User({
    required this.id,
    required this.fullname,
    required this.username,
    required this.email,
    this.phone,
    required this.role,
    required this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullname: json['fullname'],
      username: json['username'],
      email: json['email'],
      phone: json['phone'],
      role: json['role'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
      'username': username,
      'email': email,
      'phone': phone,
      'role': role,
      'status': status,
    };
  }
}
