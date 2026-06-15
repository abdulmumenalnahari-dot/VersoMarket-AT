import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/util/common.dart';
import '../../../../core/services/StorageService.dart';
import '../../../Registration/presintation/page/LoginPage.dart';
import '../../../Wallet/presentation/page/WalletPage.dart';
import '../../../Notifications/presentation/page/NotificationsPage.dart';
import '../../../Wallet/presentation/manager/WalletBloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/injection_container.dart';
import 'MyOrdersPage.dart';
import 'MyAddressesPage.dart';
import 'PersonalInfoPage.dart';
import 'HelpCenterPage.dart';
import 'AboutAppPage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isUploadingImage = false;
  File? _localImageFile;
  final StorageService _storageService = StorageService();

  void _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        ),
        title: const Text('تسجيل الخروج', textAlign: TextAlign.right),
        content: const Text(
          'هل أنت متأكد من تسجيل الخروج؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
            ),
            child: const Text('خروج', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      // Clear token
      await cachedData(key: 'token', data: '');
      await FirebaseAuth.instance.signOut();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }
  }

  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (image == null) return;

      setState(() {
        _localImageFile = File(image.path);
        _isUploadingImage = true;
      });

      // Upload image
      final String? newUrl = await _storageService.uploadProfileImage(_localImageFile!);

      if (newUrl != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الصورة بنجاح', textAlign: TextAlign.right)),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل تحديث الصورة', textAlign: TextAlign.right)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء اختيار الصورة', textAlign: TextAlign.right)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String displayName = currentUser?.displayName ?? 'مستخدم VersoMarket';
    final String displayEmail = currentUser?.email ?? currentUser?.phoneNumber ?? 'لا يوجد بريد إلكتروني';
    final String? photoUrl = currentUser?.photoURL;

    ImageProvider? getAvatarImage() {
      if (_localImageFile != null) {
        return FileImage(_localImageFile!);
      } else if (photoUrl != null) {
        return NetworkImage(photoUrl);
      }
      return null;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('حسابي')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppTheme.spaceXL),
                  bottomRight: Radius.circular(AppTheme.spaceXL),
                ),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isUploadingImage ? null : _pickAndUploadImage,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.white, width: 3),
                          ),
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: AppTheme.white.withOpacity(0.2),
                            backgroundImage: getAvatarImage(),
                            child: _isUploadingImage
                                ? const CircularProgressIndicator(color: AppTheme.white)
                                : (getAvatarImage() == null
                                    ? const Icon(Icons.person_rounded, size: 50, color: AppTheme.white)
                                    : null),
                          ),
                        ),
                        if (!_isUploadingImage)
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.accent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, color: AppTheme.white, size: 20),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  Text(
                    displayName,
                    style: AppTheme.headingLarge.copyWith(color: AppTheme.white),
                  ),
                  const SizedBox(height: AppTheme.spaceXS),
                  Text(
                    displayEmail,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spaceLG),

            // Menu items
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMD),
              child: Column(
                children: [
                  _ProfileSection(
                    title: 'الحساب',
                    items: [
                      _ProfileTile(
                        icon: Icons.person_outline_rounded,
                        label: 'معلوماتي الشخصية',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonalInfoPage()));
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.shopping_bag_outlined,
                        label: 'طلباتي',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const MyOrdersPage()));
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.location_on_outlined,
                        label: 'عناويني',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAddressesPage()));
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'محفظتي',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                create: (_) => sl<WalletBloc>(),
                                child: const WalletPage(),
                              ),
                            ),
                          );
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.notifications_outlined,
                        label: 'الإشعارات',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  _ProfileSection(
                    title: 'الدعم',
                    items: [
                      _ProfileTile(
                        icon: Icons.help_outline_rounded,
                        label: 'مركز المساعدة',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpCenterPage()));
                        },
                      ),
                      _ProfileTile(
                        icon: Icons.info_outline_rounded,
                        label: 'عن التطبيق',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutAppPage()));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceMD),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                      boxShadow: AppTheme.shadowSM,
                    ),
                    child: ListTile(
                      onTap: () => _logout(context),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.errorLight,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSM),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppTheme.error,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        'تسجيل الخروج',
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      trailing: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppTheme.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXXL),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<_ProfileTile> items;

  const _ProfileSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
              right: AppTheme.spaceSM, bottom: AppTheme.spaceSM),
          child: Text(title,
              style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5),
              textDirection: TextDirection.rtl),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.shadowSM,
          ),
          child: Column(
            children: List.generate(items.length, (i) {
              return Column(
                children: [
                  items[i],
                  if (i < items.length - 1)
                    const Divider(
                        height: 1, indent: 56, endIndent: 16,
                        color: AppTheme.divider),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ProfileTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primarySurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        ),
        child: Icon(icon, color: AppTheme.primary, size: 20),
      ),
      title: Text(label,
          style: AppTheme.bodyLarge,
          textDirection: TextDirection.rtl),
      trailing: const Icon(Icons.chevron_left_rounded,
          color: AppTheme.textHint),
    );
  }
}
