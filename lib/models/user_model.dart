class UserModel {
  final String uid;
  final String email;
  final String role; // 'patient' or 'doctor'
  final String? name;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.name,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      role: data['role'] ?? 'patient',
      name: data['name'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'name': name,
    };
  }
}
