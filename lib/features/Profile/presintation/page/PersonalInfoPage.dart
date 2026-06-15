import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/widgets/AppButton.dart';
import '../../../../core/widgets/AppTextField.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName ?? '';
      _emailController.text = user.email ?? '';
      _phoneController.text = user.phoneNumber ?? '';

      // Try fetching more details from Firestore if they exist
      FirebaseFirestore.instance.collection('Users').doc(user.uid).get().then((doc) {
        if (doc.exists && mounted) {
          final data = doc.data()!;
          setState(() {
            if (data.containsKey('name') && _nameController.text.isEmpty) {
              _nameController.text = data['name'] ?? '';
            }
            if (data.containsKey('phone') && _phoneController.text.isEmpty) {
              _phoneController.text = data['phone'] ?? '';
            }
          });
        }
      });
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update Auth Profile
        await user.updateDisplayName(_nameController.text.trim());

        // Update Firestore Document
        final userRef = FirebaseFirestore.instance.collection('Users').doc(user.uid);
        await userRef.set({
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'email': user.email, // Email usually doesn't change directly here
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تحديث البيانات بنجاح', textAlign: TextAlign.right)),
          );
          Navigator.pop(context); // Go back
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل تحديث البيانات، يرجى المحاولة مرة أخرى', textAlign: TextAlign.right)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('معلوماتي الشخصية')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'يمكنك تعديل بياناتك الشخصية من هنا ليتم تحديثها في ملفك التعريفي.',
                style: AppTheme.bodyMedium,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppTheme.spaceXL),
              
              AppTextField(
                controller: _nameController,
                label: 'الاسم الكامل',
                prefixIcon: Icons.person_outline_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال اسمك';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),

              AppTextField(
                controller: _emailController,
                label: 'البريد الإلكتروني',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
                hint: 'لا يمكن تغيير البريد الإلكتروني الأساسي',
              ),
              const SizedBox(height: AppTheme.spaceMD),

              AppTextField(
                controller: _phoneController,
                label: 'رقم الهاتف',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                hint: 'مثال: +96677xxxxxxx',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null; // Optional field
                  }
                  // Accept formats: +967xxxxxxx, 09xxxxxxx, 07xxxxxxx, etc.
                  final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
                  if (!phoneRegex.hasMatch(value.trim().replaceAll(' ', ''))) {
                    return 'صيغة رقم الهاتف غير صحيحة';
                  }
                  return null;
                },
              ),

              
              const SizedBox(height: AppTheme.spaceXXL),
              
              AppButton(
                label: 'حفظ التغييرات',
                onPressed: _isLoading ? null : _updateProfile,
                loading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
