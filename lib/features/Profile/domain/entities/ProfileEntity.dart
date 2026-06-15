class ProfileEntity {
  final int userId;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final String? address;

  const ProfileEntity({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.address,
  });
}
