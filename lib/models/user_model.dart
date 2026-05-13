class UserModel {
  final String email;
  final String displayName;
  final DateTime createdAt;

  UserModel({
    required this.email,
    required this.displayName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserModel.mock() {
    return UserModel(
      email: 'admin@smartgrow.io',
      displayName: 'SmartGrow Admin',
    );
  }
}
