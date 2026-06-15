import 'package:versomarket/features/Profile/domain/entities/ProfileEntity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.phone,
    super.avatarUrl,
    super.address,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      userId: (json['id'] ?? json['core_user_id'] ?? json['user_id'] ?? 0) as int,
      fullName: json['full_name']?.toString() ??
          json['name']?.toString() ??
          json['username']?.toString() ??
          '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      avatarUrl: json['avatar']?.toString() ?? json['photo']?.toString(),
      address: json['address']?.toString(),
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'full_name': fullName,
        'phone': phone,
      };
}
