import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:versomarket/core/AppTheme.dart';
import '../../../Registration/presintation/page/LoginPage.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      icon: Icons.storefront_rounded,
      title: 'تسوّق بكل سهولة',
      subtitle:
          'اكتشف آلاف المنتجات من أفضل المتاجر في مكان واحد. تسوّق بسهولة وأمان.',
      color: Color(0xFFFF7043),
    ),
    _OnboardingData(
      icon: Icons.local_shipping_outlined,
      title: 'توصيل سريع لبابك',
      subtitle:
          'استمتع بتجربة توصيل سريعة وموثوقة. نضمن وصول طلبك في أقصر وقت ممكن.',
      color: Color(0xFF6366F1),
    ),
    _OnboardingData(
      icon: Icons.security_rounded,
      title: 'دفع آمن ومضمون',
      subtitle:
          'تسوّق بثقة تامة مع بروتوكولات الأمان المتقدمة وتشفير بيانات الدفع.',
      color: Color(0xFF10B981),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Pages
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Column(
                children: [
                  // Illustration area
                  Container(
                    width: double.infinity,
                    height: size.height * 0.55,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          page.color.withOpacity(0.15),
                          page.color.withOpacity(0.05),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                page.color,
                                page.color.withOpacity(0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: page.color.withOpacity(0.4),
                                blurRadius: 40,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Icon(
                            page.icon,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Text area
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceXL),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            page.title,
                            style: AppTheme.displayMedium,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                          ),
                          const SizedBox(height: AppTheme.spaceMD),
                          Text(
                            page.subtitle,
                            style: AppTheme.bodyLarge.copyWith(
                                color: AppTheme.textSecondary),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppTheme.spaceXL,
                AppTheme.spaceLG,
                AppTheme.spaceXL,
                AppTheme.spaceXL +
                    MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (i) {
                      final isSelected = _currentPage == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin:
                            const EdgeInsets.symmetric(horizontal: 4),
                        width: isSelected ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.divider,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusFull),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: AppTheme.spaceLG),

                  // Buttons
                  Row(
                    children: [
                      // Skip
                      if (_currentPage < _pages.length - 1)
                        Expanded(
                          child: TextButton(
                            onPressed: _onDone,
                            child: Text(
                              'تخطي',
                              style: AppTheme.labelLarge.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        flex: _currentPage < _pages.length - 1 ? 2 : 3,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage < _pages.length - 1) {
                              _pageController.nextPage(
                                duration:
                                    const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                              );
                            } else {
                              _onDone();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppTheme.radiusFull),
                            ),
                            textStyle: AppTheme.labelLarge,
                          ),
                          child: Text(
                            _currentPage < _pages.length - 1
                                ? 'التالي'
                                : 'ابدأ الآن',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}
