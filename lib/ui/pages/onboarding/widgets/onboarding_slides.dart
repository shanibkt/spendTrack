import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../util/app_color.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_view.dart';
import '../../../widgets/offline_privacy_badge.dart';
import '../../../widgets/permission_explanation_card.dart';
import '../bloc/onboarding_bloc.dart';
import 'onboarding_illustrations.dart';

class OnboardingWelcomeSlide extends StatelessWidget {
  final VoidCallback onNext;

  const OnboardingWelcomeSlide({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 36.h).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: 8.h),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const WelcomeHeroIllustration(),
                    SizedBox(height: 24.h),
                    const OfflinePrivacyBadge(),
                    SizedBox(height: 16.h),
                    appTextView(
                      'Your money. Your control.',
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primaryText(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10.h),
                    appTextView(
                      'SpendTrack automatically detects expenses from your bank SMS alerts, organizes categories, and tracks budgets — privately on your phone.',
                      fontSize: 13.5.sp,
                      color: AppColor.secondaryText(context),
                      textAlign: TextAlign.center,
                      height: 1.55,
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                appButton(
                  onPressed: onNext,
                  label: 'Get Started',
                  trailingIcon: Icons.arrow_forward_rounded,
                  width: double.infinity,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OnboardingPrivacySlide extends StatelessWidget {
  final VoidCallback onNext;

  const OnboardingPrivacySlide({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    const pillars = [
      (
        Icons.cloud_off_rounded,
        'No cloud storage',
        'Zero remote servers or third-party sync',
      ),
      (
        Icons.person_off_rounded,
        'No account registration',
        'Start immediately without phone or email',
      ),
      (
        Icons.wifi_off_rounded,
        'Works without internet',
        'Works seamlessly in airplane mode',
      ),
      (
        Icons.lock_rounded,
        'Your financial data stays private',
        'Stored privately on this phone only',
      ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 8.h, 22.w, 24.h),
      child: Column(
        children: [
          const OfflinePrivacyIllustration(),
          SizedBox(height: 14.h),
          appTextView(
            'Private by design',
            fontSize: 21.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.primaryText(context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6.h),
          appTextView(
            'Every message checked and every chart you see is created on your phone.',
            fontSize: 13.sp,
            color: AppColor.secondaryText(context),
            textAlign: TextAlign.center,
            height: 1.45,
          ),
          SizedBox(height: 18.h),
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              itemCount: pillars.length,
              separatorBuilder: (_, _) => SizedBox(height: 10.h),
              itemBuilder: (_, i) {
                final item = pillars[i];
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 11.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.surface(context),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColor.divider(context)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: AppColor.mintTint(context),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          item.$1,
                          size: 18.sp,
                          color: AppColor.electricEmerald,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            appTextView(
                              item.$2,
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColor.primaryText(context),
                            ),
                            appTextView(
                              item.$3,
                              fontSize: 11.5.sp,
                              color: AppColor.secondaryText(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 12.h),
          appButton(
            onPressed: onNext,
            label: 'Continue',
            trailingIcon: Icons.arrow_forward_rounded,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}

class OnboardingAutoTrackingSlide extends StatelessWidget {
  final VoidCallback onNext;

  const OnboardingAutoTrackingSlide({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22.w, 12.h, 22.w, 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 36.h).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: 8.h),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SmsToExpenseIllustration(),
                    SizedBox(height: 26.h),
                    appTextView(
                      'Automatic transaction detection',
                      fontSize: 21.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primaryText(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 10.h),
                    appTextView(
                      'Only bank and UPI transaction messages are used. Personal chats, OTP codes and offers are ignored.',
                      fontSize: 13.sp,
                      color: AppColor.secondaryText(context),
                      textAlign: TextAlign.center,
                      height: 1.5,
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                appButton(
                  onPressed: onNext,
                  label: 'Continue',
                  trailingIcon: Icons.arrow_forward_rounded,
                  width: double.infinity,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OnboardingPermissionSlide extends StatelessWidget {
  final OnboardingState state;
  final VoidCallback onRequestAccess;
  final VoidCallback onSkipManual;
  final VoidCallback onOpenSettings;

  const OnboardingPermissionSlide({
    super.key,
    required this.state,
    required this.onRequestAccess,
    required this.onSkipManual,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isDenied = state is OnboardingPermissionDenied;
    final isPermanent =
        state is OnboardingPermissionDenied &&
        (state as OnboardingPermissionDenied).isPermanent;
    final isChecking = state is OnboardingPermissionChecking;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          appTextView(
            'Enable SMS Detection',
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.primaryText(context),
          ),
          SizedBox(height: 6.h),
          appTextView(
            'Allow SpendTrack to read bank messages on this phone and notice new ones as they arrive. Nothing leaves your device.',
            fontSize: 13.sp,
            color: AppColor.secondaryText(context),
            height: 1.45,
          ),
          SizedBox(height: 20.h),
          PermissionExplanationCard(
            title: 'Your Permission, Your Control',
            description: 'SpendTrack asks for SMS permission so it can find bank and UPI transactions from banks like HDFC, ICICI, SBI and Axis, including new messages as they arrive.',
            assurances: const [
              'Personal chats, OTP codes and offers are ignored automatically',
              'Your messages are never uploaded — internet is used only for app updates',
              'You can pause tracking or revoke permission anytime in Settings',
            ],
            primaryLabel: isPermanent
                ? 'Open Android Settings'
                : 'Continue & Allow SMS Access',
            isLoading: isChecking,
            onPrimaryTap: isPermanent ? onOpenSettings : onRequestAccess,
            secondaryLabel: 'Skip & Track Manually',
            onSecondaryTap: onSkipManual,
          ),
          if (isDenied) ...[
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: AppColor.warningTint(context),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColor.warningAmber.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColor.warningAmber,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        appTextView(
                          isPermanent
                              ? 'SMS permission disabled in system settings'
                              : 'SMS permission was declined',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColor.primaryText(context),
                        ),
                        SizedBox(height: 4.h),
                        appTextView(
                          isPermanent
                              ? 'Open Android App Settings > Permissions > SMS to allow automatic tracking, or continue manually.'
                              : 'Tap "Continue & Allow SMS Access" to retry, or use manual expense tracking.',
                          fontSize: 12.sp,
                          color: AppColor.secondaryText(context),
                          height: 1.4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class OnboardingScanSlide extends StatelessWidget {
  final OnboardingState state;
  final VoidCallback onRetryScan;
  final VoidCallback onFinish;

  const OnboardingScanSlide({
    super.key,
    required this.state,
    required this.onRetryScan,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = state is OnboardingScanCompleted;
    final isError = state is OnboardingError;
    final progress = state is OnboardingScanning
        ? (state as OnboardingScanning).progress
        : (isDone ? 1.0 : 0.35);
    final analyzed = state is OnboardingScanning
        ? (state as OnboardingScanning).processed
        : (state is OnboardingScanCompleted
              ? (state as OnboardingScanCompleted).result.analyzedCount
              : 0);
    final detected = state is OnboardingScanning
        ? (state as OnboardingScanning).detected
        : (state is OnboardingScanCompleted
              ? (state as OnboardingScanCompleted).result.detectedCount
              : 0);

    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
      child: Column(
        children: [
          const Spacer(),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            width: 120.w,
            height: 120.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isError
                  ? AppColor.expenseTint(context)
                  : AppColor.mintTint(context),
              border: Border.all(
                color: isError ? AppColor.expenseRed : AppColor.electricEmerald,
                width: 2.5,
              ),
            ),
            child: Center(
              child: isDone
                  ? Icon(
                      Icons.check_rounded,
                      size: 52.sp,
                      color: AppColor.electricEmerald,
                    )
                  : isError
                  ? Icon(
                      Icons.error_outline_rounded,
                      size: 46.sp,
                      color: AppColor.expenseRed,
                    )
                  : SizedBox(
                      width: 48.w,
                      height: 48.w,
                      child: CircularProgressIndicator(
                        value: progress > 0 ? progress : null,
                        strokeWidth: 4,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColor.electricEmerald,
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(height: 26.h),
          appTextView(
            isDone
                ? 'All set!'
                : isError
                ? 'Checking stopped'
                : 'Checking your bank messages...',
            fontSize: 21.sp,
            fontWeight: FontWeight.w700,
            color: AppColor.primaryText(context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          appTextView(
            isDone
                ? (detected == 0
                      ? 'No bank messages detected in the last 90 days — you can add expenses manually anytime.'
                      : 'Your transactions are ready and organised.')
                : isError
                ? (state as OnboardingError).errorMessage
                : 'Looking for bank and UPI transaction messages.',
            fontSize: 13.sp,
            color: AppColor.secondaryText(context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: AppColor.divider(context),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColor.electricEmerald,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _ScanCounterTile(
                  label: 'Messages Checked',
                  value: '$analyzed',
                  color: AppColor.premiumBlue,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _ScanCounterTile(
                  label: 'Transactions Found',
                  value: '$detected',
                  color: AppColor.electricEmerald,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (isError)
            appButton(
              onPressed: onRetryScan,
              label: 'Retry Scan',
              width: double.infinity,
            )
          else
            appButton(
              onPressed: isDone ? onFinish : null,
              isDisabled: !isDone,
              label: 'Open Dashboard',
              trailingIcon: Icons.arrow_forward_rounded,
              width: double.infinity,
            ),
        ],
      ),
    );
  }
}

class _ScanCounterTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScanCounterTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColor.surface(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColor.divider(context)),
      ),
      child: Column(
        children: [
          appTextView(
            value,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            color: color,
            tabularFigures: true,
          ),
          SizedBox(height: 4.h),
          appTextView(
            label,
            fontSize: 11.sp,
            color: AppColor.secondaryText(context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
