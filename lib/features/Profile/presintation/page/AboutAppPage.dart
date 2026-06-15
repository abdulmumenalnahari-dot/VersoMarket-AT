import 'package:flutter/material.dart';
import '../../../../core/AppTheme.dart';

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: AppTheme.spaceXL),
            // App Logo Placeholder (or icon)
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              decoration: BoxDecoration(
                color: AppTheme.primarySurface,
                shape: BoxShape.circle,
                boxShadow: AppTheme.shadowSM,
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                size: 80,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLG),
            
            Text(
              'VersoMarket',
              style: AppTheme.headingLarge.copyWith(color: AppTheme.primary),
            ),
            const SizedBox(height: AppTheme.spaceXS),
            const Text(
              'الإصدار 1.0.0',
              style: AppTheme.bodySmall,
            ),
            const SizedBox(height: AppTheme.spaceXXL),

            const _InfoCard(
              title: 'من نحن',
              content: 'تطبيق VersoMarket هو وجهتك الأولى للتسوق الإلكتروني، يوفر لك تجربة تسوق فريدة ومريحة مع مجموعة واسعة من المنتجات الرائعة بجودة عالية وأسعار منافسة.',
            ),
            const SizedBox(height: AppTheme.spaceMD),
            const _InfoCard(
              title: 'رؤيتنا',
              content: 'نسعى لأن نكون المنصة الرائدة في مجال التجارة الإلكترونية، وتوفير أفضل تجربة عملاء تلبي احتياجاتكم وتتجاوز توقعاتكم.',
            ),

            const SizedBox(height: AppTheme.spaceXXL),
            
            // Social Links (Visual Only)
            Text(
              'تابعنا على',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SocialIcon(icon: Icons.facebook_rounded, color: Colors.blue[700]!),
                const SizedBox(width: AppTheme.spaceMD),
                _SocialIcon(icon: Icons.camera_alt_rounded, color: Colors.pink[500]!),
                const SizedBox(width: AppTheme.spaceMD),
                _SocialIcon(icon: Icons.alternate_email_rounded, color: Colors.lightBlue[400]!),
              ],
            ),
            
            const SizedBox(height: AppTheme.spaceXXL),
            Text(
              'جميع الحقوق محفوظة © ${DateTime.now().year}',
              style: AppTheme.caption,
            ),
            const SizedBox(height: AppTheme.spaceLG),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String content;

  const _InfoCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: AppTheme.headingMedium,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            content,
            style: AppTheme.bodyMedium,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _SocialIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceSM),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        shape: BoxShape.circle,
        boxShadow: AppTheme.shadowSM,
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }
}
