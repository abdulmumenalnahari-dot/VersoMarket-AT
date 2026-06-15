import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/AppTheme.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  static const _email = 'tow774047284@gamil.com';
  static const _whatsappUrl = 'https://wa.me/967778016636?text=مرحبا%20احتاج%20الى%20دعم%20بشان%20مشكله%20في%20توصيل%20طلبي';
  static const _phone = '+967778016636';

  Future<void> _launchEmail(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: _email,
      queryParameters: {
        'subject': 'استفسار من تطبيق VersoMarket',
        'body': 'مرحباً فريق الدعم،\n\nأكتب إليكم بخصوص: ',
      },
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await Clipboard.setData(const ClipboardData(text: _email));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم نسخ البريد الإلكتروني'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    final uri = Uri.parse(_whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تعذر فتح WhatsApp'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _launchPhone(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: _phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      await Clipboard.setData(const ClipboardData(text: _phone));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم نسخ رقم الهاتف'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> faqs = [
      {
        'question': 'كيف يمكنني تتبع طلبي؟',
        'answer':
            'يمكنك تتبع طلبك من خلال الذهاب إلى صفحة "حسابي" ثم اختيار "طلباتي" لمعرفة حالة الطلب بالتفصيل مع رقم التتبع.',
      },
      {
        'question': 'هل يمكنني إرجاع المنتجات؟',
        'answer':
            'نعم، يمكنك إرجاع المنتجات خلال 14 يوماً من تاريخ الاستلام بشرط أن تكون في حالتها الأصلية وعبوتها المغلقة.',
      },
      {
        'question': 'ما هي طرق الدفع المتاحة؟',
        'answer':
            'نوفر الدفع عند الاستلام (Cash)، الدفع بالبطاقات الائتمانية (Visa / MasterCard)، والدفع عبر المحفظة الإلكترونية.',
      },
      {
        'question': 'كيف يمكنني تغيير عنوان التوصيل؟',
        'answer':
            'يمكنك ذلك من خلال صفحة "عناويني" في قسم "حسابي" حيث يمكنك إضافة عناوين جديدة أو تعديل العناوين الحالية.',
      },
      {
        'question': 'كم تستغرق عملية التوصيل؟',
        'answer':
            'تستغرق عملية التوصيل عادةً من 2 إلى 5 أيام عمل داخل المدينة، ومن 5 إلى 10 أيام للمحافظات.',
      },
      {
        'question': 'هل يوجد حد أدنى للطلب؟',
        'answer':
            'لا يوجد حد أدنى للطلب، يمكنك الطلب بأي قيمة. الشحن مجاني على الطلبات التي تتجاوز 500 \$.',
      },
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('مركز المساعدة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Contact Support Card ───
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceXL),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: AppTheme.shadowMD,
              ),
              child: Column(
                children: [
                  const Icon(Icons.support_agent_rounded,
                      size: 52, color: AppTheme.white),
                  const SizedBox(height: AppTheme.spaceMD),
                  Text(
                    'كيف يمكننا مساعدتك؟',
                    style: AppTheme.headingMedium
                        .copyWith(color: AppTheme.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'فريقنا متاح 24/7 لمساعدتك',
                    style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.white.withOpacity(0.8)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceLG),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ContactButton(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'واتساب',
                        onTap: () => _launchWhatsApp(context),
                        color: const Color(0xFF25D366),
                      ),
                      _ContactButton(
                        icon: Icons.email_outlined,
                        label: 'بريد',
                        onTap: () => _launchEmail(context),
                        color: const Color(0xFF4285F4),
                      ),
                      _ContactButton(
                        icon: Icons.phone_outlined,
                        label: 'اتصال',
                        onTap: () => _launchPhone(context),
                        color: const Color(0xFF34A853),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppTheme.spaceLG),

            // ─── Quick Info Cards ───
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.access_time_rounded,
                    title: 'ساعات العمل',
                    subtitle: '24/7 طوال الأسبوع',
                    color: AppTheme.info,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMD),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'التوصيل',
                    subtitle: '2-5 أيام عمل',
                    color: AppTheme.warning,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppTheme.spaceXXL),

            // ─── FAQ ───
            Text(
              'الأسئلة الشائعة',
              style: AppTheme.headingMedium,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: AppTheme.spaceMD),
            ...faqs.asMap().entries.map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spaceMD),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  boxShadow: AppTheme.shadowSM,
                ),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    iconColor: AppTheme.primary,
                    collapsedIconColor: AppTheme.textHint,
                    leading: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.primarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${entry.key + 1}',
                        style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    title: Text(
                      entry.value['question']!,
                      style: AppTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600),
                      textDirection: TextDirection.rtl,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppTheme.spaceLG,
                            0,
                            AppTheme.spaceLG,
                            AppTheme.spaceLG),
                        child: Text(
                          entry.value['answer']!,
                          style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textSecondary, height: 1.6),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: AppTheme.spaceXL),

            // ─── Report issue ───
            OutlinedButton.icon(
              onPressed: () => _launchEmail(context),
              icon: const Icon(Icons.bug_report_outlined),
              label: const Text('الإبلاغ عن مشكلة'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
              ),
            ),

            const SizedBox(height: AppTheme.spaceXXL),
          ],
        ),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMD),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: AppTheme.white, size: 22),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(color: AppTheme.white),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLG),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(title,
              style: AppTheme.bodyMedium
                  .copyWith(fontWeight: FontWeight.w600),
              textDirection: TextDirection.rtl),
          Text(subtitle,
              style: AppTheme.caption
                  .copyWith(color: AppTheme.textSecondary),
              textDirection: TextDirection.rtl),
        ],
      ),
    );
  }
}
