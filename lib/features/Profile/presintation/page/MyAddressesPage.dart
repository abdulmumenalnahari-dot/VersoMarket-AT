import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/widgets/AppErrorWidget.dart';
import 'package:versomarket/core/widgets/AppLoading.dart';
import 'AddAddressPage.dart';

class MyAddressesPage extends StatelessWidget {
  const MyAddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('عناويني')),
        body: const Center(child: Text('الرجاء تسجيل الدخول أولاً')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('عناويني')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Users')
            .doc(user.uid)
            .collection('Addresses')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoading(message: 'جاري تحميل العناوين...');
          }

          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'حدث خطأ أثناء جلب العناوين',
              onRetry: () {},
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const AppEmptyWidget(
              title: 'لا توجد عناوين مسجلة',
              subtitle: 'قم بإضافة عنوان توصيل لتسهيل الطلب',
              svgPath: 'assets/svg/no_address.svg',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppTheme.spaceMD),
            itemBuilder: (context, index) {
              final address = docs[index].data() as Map<String, dynamic>;
              final isDefault = address['isDefault'] ?? false;
              
              return Container(
                padding: const EdgeInsets.all(AppTheme.spaceLG),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  border: isDefault ? Border.all(color: AppTheme.primary, width: 2) : null,
                  boxShadow: AppTheme.shadowSM,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: AppTheme.primarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on_rounded, color: AppTheme.primary),
                    ),
                    const SizedBox(width: AppTheme.spaceMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(address['title'] ?? 'عنوان', style: AppTheme.headingSmall),
                              if (isDefault) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                  ),
                                  child: Text('الافتراضي', style: AppTheme.caption.copyWith(color: AppTheme.white)),
                                ),
                              ]
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address['details'] ?? '',
                            style: AppTheme.bodyMedium,
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                    // Optional: Delete Button
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                      onPressed: () async {
                        await docs[index].reference.delete();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم الحذف', textAlign: TextAlign.right)),
                          );
                        }
                      },
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddAddressPage()));
        },
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: AppTheme.white),
      ),
    );
  }
}
