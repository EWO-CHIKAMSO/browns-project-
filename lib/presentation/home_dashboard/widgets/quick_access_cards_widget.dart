import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './recent activity_widget.dart';

/// Widget displaying quick access cards for today's priorities
class QuickAccessCardsWidget extends StatefulWidget {
  const QuickAccessCardsWidget({super.key});

  @override
  State<QuickAccessCardsWidget> createState() => _QuickAccessCardsWidgetState();
}

class _QuickAccessCardsWidgetState extends State<QuickAccessCardsWidget> {
  late final PageController _pageController;
  double _currentPage = 0.0;

  @override
  void initState() {
    super.initState();
  _pageController = PageController(viewportFraction: 0.78);
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page ?? _pageController.initialPage.toDouble();
      });
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(() {});
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Text(
            'Today\'s Priorities',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ),
        SizedBox(height: 0.6.h),
        SizedBox(
          height: 13.5.h,
          child: Builder(builder: (context) {
            final List<Widget> slides = [];

            slides.add(_buildQuickAccessCard(
              context: context,
              title: 'Pending Tasks',
              value: '8',
              subtitle: '3 due today',
              icon: 'task_alt',
              color: AppTheme.lightTheme.colorScheme.primary,
              onTap: () => Navigator.pushNamed(context, '/tasks-screen'),
            ));

            slides.add(_buildQuickAccessCard(
              context: context,
              title: 'Energy Check-in',
              value: 'Not logged',
              subtitle: 'Tap to update',
              icon: 'bolt',
              color: AppTheme.lightTheme.colorScheme.tertiary,
              onTap: () => Navigator.pushNamed(context, '/energy-focus-dashboard'),
            ));

            slides.add(_buildQuickAccessCard(
              context: context,
              title: 'Active Jobs',
              value: '2',
              subtitle: '1 accountability',
              icon: 'groups',
              color: AppTheme.lightTheme.colorScheme.secondary,
              onTap: () => Navigator.pushNamed(context, '/peer-pods-screen'),
            ));

            // Recent card
            final recentCard = Container(
              width: 38.w,
              padding: EdgeInsets.symmetric(horizontal: 0.75.w, vertical: 0.625.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTheme.shadowColor.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 1.2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent',
                        style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/activity-log'),
                        child: CustomIconWidget(
                          iconName: 'arrow_forward_ios',
                          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: RecentActivityWidget(
                        isCompact: true,
                        maxItems: 2,
                      ),
                    ),
                  ),
                ],
              ),
            );

            slides.add(recentCard);

            return PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              padEnds: false,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final double diff = (_currentPage - index).abs();
                final double scale = (1 - (diff * 0.15)).clamp(0.85, 1.0);
                return Padding(
                  padding: EdgeInsets.only(left: 1.5.w, right: 1.5.w),
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.center,
                    child: SizedBox(width: 38.w, child: slides[index]),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuickAccessCard({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38.w,
        padding: EdgeInsets.symmetric(horizontal: 0.75.w, vertical: 0.625.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.shadowColor.withOpacity(0.14),
              blurRadius: 6,
              offset: const Offset(0, 1.2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(0.625.w),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: icon,
                    color: color,
                    size: 15,
                  ),
                ),
                CustomIconWidget(
                  iconName: 'arrow_forward_ios',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 12,
                ),
              ],
            ),
            SizedBox(height: 0.4.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: 0.175.h),
                  Text(
                    value,
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: 0.175.h),
                  Text(
                    subtitle,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideWrapper(BuildContext context, Widget child) {
    // kept for backward compatibility; now unused because PageView.builder is used
    return Padding(
      padding: EdgeInsets.only(left: 1.5.w, right: 1.5.w),
      child: SizedBox(width: 38.w, child: child),
    );
  }
}
