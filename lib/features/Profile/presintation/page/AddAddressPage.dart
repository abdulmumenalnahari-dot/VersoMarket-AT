import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/AppTheme.dart';
import '../../../../core/widgets/AppButton.dart';
import '../../../../core/widgets/AppTextField.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  bool _isDefault = false;
  bool _isLoading = false;

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final addressRef = FirebaseFirestore.instance
            .collection('Users')
            .doc(user.uid)
            .collection('Addresses')
            .doc();

        // If setting as default, we should ideally unset others, but for simplicity we just save it
        if (_isDefault) {
          final query = await FirebaseFirestore.instance
              .collection('Users')
              .doc(user.uid)
              .collection('Addresses')
              .where('isDefault', isEqualTo: true)
              .get();
          for (var doc in query.docs) {
            await doc.reference.update({'isDefault': false});
          }
        }

        await addressRef.set({
          'id': addressRef.id,
          'title': _titleController.text.trim(),
          'details': _detailsController.text.trim(),
          'isDefault': _isDefault,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تمت إضافة العنوان بنجاح', textAlign: TextAlign.right)),
          );
          Navigator.pop(context, true); // Return true to refresh list
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء حفظ العنوان', textAlign: TextAlign.right)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('إضافة عنوان جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _titleController,
                label: 'اسم العنوان (مثال: المنزل، العمل)',
                prefixIcon: Icons.title_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'مطلوب';
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),
              AppTextField(
                controller: _detailsController,
                label: 'التفاصيل (المدينة، الحي، الشارع)',
                prefixIcon: Icons.location_on_outlined,
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'الرجاء إدخال تفاصيل العنوان';
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spaceMD),
              CheckboxListTile(
                title: const Text('تعيين كعنوان افتراضي', textDirection: TextDirection.rtl),
                value: _isDefault,
                activeColor: AppTheme.primary,
                onChanged: (val) {
                  setState(() {
                    _isDefault = val ?? false;
                  });
                },
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: AppTheme.spaceXXL),
              AppButton(
                label: 'حفظ العنوان',
                onPressed: _isLoading ? null : _saveAddress,
                loading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
