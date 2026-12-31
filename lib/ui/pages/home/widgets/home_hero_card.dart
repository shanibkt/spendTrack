import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/models/dashboard/dashboard_summary_model.dart';
import '../../../../util/app_color.dart';
import '../../../../util/common_methods.dart';
import '../../../widgets/animated_amount_text.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_view.dart';

class HomeHeroExpenseCard extends StatelessWidget {
  final DashboardSummaryModel summary;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final bool canGoNext;

  const HomeHeroExpenseCard({
    super.key,
    required this.summary,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.canGoNext,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final isDecrease = summary.expenseChangePercent <= 0;
    final pctAbs = summary.expenseChangePercent.abs().toStringAsFixed(1);
    final ratio = summary.spendingBudgetRatio;
    final hasBudget = summary.totalBudgetLimit > 0;
    final trendColor = isDecrease
        ? AppColor.electricEmerald
        : AppColor.expenseRed;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E1729), Color(0xFF15223C), Color(0xFF1A2B4D)],
        ),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.midnightNavy.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Stack(
          children: [
            // Subtle ambient glow accents for visual depth
            Positioned(
              top: -42.h,
              right: -32.w,
              child: IgnorePointer(
                child: Container(
                  width: 150.w,
                  height: 150.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColor.premiumBlue.withValues(alpha: 0.24),
                        AppColor.premiumBlue.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -54.h,
              left: -36.w,
              child: IgnorePointer(
                child: Container(
                  width: 140.w,
                  height: 140.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColor.electricEmerald.withValues(alpha: 0.16),
                        AppColor.electricEmerald.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balanced top row: label + frosted month switcher pill
                  Row(
                    children: [
                      Expanded(
                        child: appTextView(
                          'Monthly Expenses',
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            appButton(
                              onPressed: onPreviousMonth,
                              variant: AppButtonVariant.ghost,
                              width: 26.w,
                              height: 26.w,
                              borderRadius: 13.r,
                              padding: EdgeInsets.zero,
                              tooltip: 'Previous month',
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 17.sp,
                                color: Colors.white,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 5.w),
                              child: AnimatedSwitcher(
                                duration: disableAnim
                                    ? Duration.zero
                                    : const Duration(milliseconds: 220),
                                child: appTextView(
                                  CommonMethods.formatMonthYear(
                                    summary.monthKey,
                                  ),
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                            appButton(
                              onPressed: canGoNext ? onNextMonth : null,
                              isDisabled: !canGoNext,
                              variant: AppButtonVariant.ghost,
                              width: 26.w,
                              height: 26.w,
                              borderRadius: 13.r,
                              padding: EdgeInsets.zero,
                              tooltip: 'Next month',
                              child: Icon(
                                Icons.chevron_right_rounded,
                                size: 17.sp,
                                color: canGoNext
                                    ? Colors.white
                                    : Colors.white38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  // Hero amount + MoM trend pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: AnimatedAmountText(
                            amount: summary.monthlyExpense,
                            fontSize: 34.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (summary.previousMonthExpense > 0) ...[
                        SizedBox(width: 10.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: trendColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: trendColor.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDecrease
                                    ? Icons.trending_down_rounded
                                    : Icons.trending_up_rounded,
                                size: 13.sp,
                                color: trendColor,
                              ),
                              SizedBox(width: 4.w),
                              appTextView(
                                '${isDecrease ? '-' : '+'}$pctAbs%',
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: trendColor,
                                tabularFigures: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Thin animated spending progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Container(
                      height: 7.h,
                      width: double.infinity,
                      color: Colors.white.withValues(alpha: 0.12),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: ratio),
                        duration: disableAnim
                            ? Duration.zero
                            : const Duration(milliseconds: 680),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: ratio > 0.9
                                      ? const [
                                          AppColor.warningAmber,
                                          AppColor.expenseRed,
                                        ]
                                      : const [
                                          AppColor.electricEmerald,
                                          AppColor.premiumBlue,
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Footer metadata row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: appTextView(
                          hasBudget
                              ? '${(ratio * 100).toStringAsFixed(0)}% of ${CommonMethods.formatCurrency(summary.totalBudgetLimit, compact: true)} budget'
                              : '${(ratio * 100).toStringAsFixed(0)}% of monthly income',
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.72),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Flexible(
                        child: appTextView(
                          summary.previousMonthExpense > 0
                              ? 'vs ${CommonMethods.formatCurrency(summary.previousMonthExpense, compact: true)} last mo'
                              : 'Offline ledger',
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.62),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
