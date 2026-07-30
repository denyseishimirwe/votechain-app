class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String role;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      if (role.isNotEmpty) 'role': role,
    };
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'voter',
    );
  }
}
