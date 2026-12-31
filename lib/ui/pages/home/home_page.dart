import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/category/category_model.dart';
import '../../../data/models/dashboard/dashboard_summary_model.dart';
import '../../../util/app_color.dart';
import '../../../util/app_route.dart';
import '../../../util/app_sp.dart';
import '../../../util/common_methods.dart';
import '../../widgets/animated_amount_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_view.dart';
import '../../widgets/chart_container.dart';
import '../../widgets/custom_charts.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/financial_summary_card.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../widgets/transaction_card.dart';
import '../categories/categories_page.dart';
import '../settings/bloc/settings_bloc.dart';
import '../sms_tracking/sms_tracking_page.dart';
import '../transaction_detail/transaction_detail_page.dart';
import 'bloc/home_bloc.dart';
import 'widgets/home_hero_card.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onAddExpenseTap;

  const HomePage({
    super.key,
    required this.onSwitchTab,
    required this.onAddExpenseTap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedMonthKey = CommonMethods.currentMonthKey();

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  void _loadDashboard() {
    context.read<HomeBloc>().add(
      FetchHomeDashboard(monthKey: _selectedMonthKey),
    );
  }

  void _changeMonth(String nextKey) {
    setState(() => _selectedMonthKey = nextKey);
    _loadDashboard();
  }

  Future<void> _editNameDialog(String currentName) async {
    final saved = await CommonMethods.showEditDisplayNameDialog(
      context,
      currentName: currentName,
    );
    if (saved != null && mounted) {
      context.read<SettingsBloc>().add(UpdateUserProfileName(saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = CommonMethods.currentMonthKey();

    return Scaffold(
      backgroundColor: AppColor.background(context),
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading || state is HomeInitial) {
              return const LoadingSkeletonWidget(cardCount: 5);
            }
            if (state is HomeError) {
              return ErrorStateWidget(
                message: state.errorMessage,
                onRetry: _loadDashboard,
              );
            }
            if (state is! HomeLoaded) {
              return const SizedBox.shrink();
            }

            final userName = AppSp.userName;
            final initials = CommonMethods.getInitials(userName);
            final summary = state.summary;
            final catByName = {for (final c in state.categories) c.name: c};
            final isLoading = state.isLoading;

            return RefreshIndicator(
              color: AppColor.electricEmerald,
              onRefresh: () async => _loadDashboard(),
              child: Stack(
                children: [
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 104.h),
                    children: [
                      // Clean Profile & Actions Header
                      _HomeHeader(
                        initials: initials,
                        userName: userName,
                        onProfileTap: () => _editNameDialog(userName),
                        onTrackingTap: () async {
                          await AppRoute.push(context, const SmsTrackingPage());
                          if (mounted) _loadDashboard();
                        },
                        onSettingsTap: () => widget.onSwitchTab(4),
                      ),
                      SizedBox(height: 16.h),

                      // Hero Monthly Expense Card
                      HomeHeroExpenseCard(
                        summary: summary,
                        canGoNext: _selectedMonthKey != currentMonth,
                        onPreviousMonth: () => _changeMonth(
                          CommonMethods.previousMonthKey(_selectedMonthKey),
                        ),
                        onNextMonth: () => _changeMonth(
                          CommonMethods.nextMonthKey(_selectedMonthKey),
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // Income, Expenses & Compact Net Savings Strip
                      _buildSummarySection(context, summary),
                      SizedBox(height: 18.h),

                      // Income vs Expense Comparison
                      ChartContainer(
                        title: 'Income vs Expenses',
                        subtitle: '7-day cashflow summary',
                        child: IncomeExpenseBarChart(
                          points: summary.weeklySeries,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Category-wise Spending Donut Chart
                      ChartContainer(
                        title: 'Category Breakdown',
                        subtitle: CommonMethods.formatMonthYear(
                          summary.monthKey,
                        ),
                        trailing: appButton(
                          onPressed: () async {
                            await AppRoute.push(
                              context,
                              const CategoriesPage(),
                            );
                            if (mounted) _loadDashboard();
                          },
                          label: 'Manage',
                          variant: AppButtonVariant.ghost,
                          height: 32.h,
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          fontSize: 12.sp,
                          foregroundColor: AppColor.premiumBlue,
                        ),
                        child: CategoryDonutChart(
                          categories: summary.categoryBreakdown,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Recent Transactions Section Header
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: appTextView(
                                    'Recent Transactions',
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.primaryText(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (summary.recentTransactions.isNotEmpty) ...[
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.elevatedSurface(context),
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: appTextView(
                                      '${summary.recentTransactions.length}',
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.secondaryText(context),
                                      tabularFigures: true,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          appButton(
                            onPressed: () => widget.onSwitchTab(1),
                            label: 'View All',
                            trailingIcon: Icons.chevron_right_rounded,
                            variant: AppButtonVariant.ghost,
                            height: 32.h,
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            fontSize: 12.5.sp,
                            iconSize: 16.sp,
                            foregroundColor: AppColor.premiumBlue,
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),

                      if (summary.recentTransactions.isEmpty)
                        EmptyStateWidget(
                          icon: Icons.receipt_long_outlined,
                          title: 'No transactions yet',
                          message:
                              'Add a manual expense or scan your bank SMS inbox to populate your offline ledger.',
                          actionLabel: 'Add Expense',
                          onAction: widget.onAddExpenseTap,
                        )
                      else
                        ...summary.recentTransactions.map((tx) {
                          final CategoryModel? cat = catByName[tx.categoryName];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: TransactionCard(
                              transaction: tx,
                              categoryIconKey: cat?.iconKey ?? 'other',
                              categoryColorHex: cat?.colorHex ?? '#8791A3',
                              onTap: () async {
                                if (tx.id == null) return;
                                await AppRoute.push(
                                  context,
                                  TransactionDetailPage(transactionId: tx.id!),
                                );
                                if (mounted) _loadDashboard();
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                  if (isLoading)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.transparent,
                        color: AppColor.electricEmerald,
                        minHeight: 2.h,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummarySection(
    BuildContext context,
    DashboardSummaryModel summary,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FinancialSummaryCard(
                label: 'Monthly Income',
                amount: summary.monthlyIncome,
                icon: Icons.south_west_rounded,
                accentColor: AppColor.incomeGreen,
                iconBgColor: AppColor.mintTint(context),
                compact: summary.monthlyIncome >= 100000,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: FinancialSummaryCard(
                label: 'Monthly Expenses',
                amount: summary.monthlyExpense,
                icon: Icons.north_east_rounded,
                accentColor: AppColor.expenseRed,
                iconBgColor: AppColor.expenseTint(context),
                compact: summary.monthlyExpense >= 100000,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _NetSavingsStrip(summary: summary),
      ],
    );
  }
}

class _NetSavingsStrip extends StatelessWidget {
  final DashboardSummaryModel summary;

  const _NetSavingsStrip({required this.summary});

  @override
  Widget build(BuildContext context) {
    final savings = summary.monthlySavings;
    final savingsPositive = savings >= 0;
    final accentColor = savingsPositive
        ? AppColor.electricEmerald
        : AppColor.expenseRed;
    final iconBg = savingsPositive
        ? AppColor.mintTint(context)
        : AppColor.expenseTint(context);
    final hasIncome = summary.monthlyIncome > 0;
    final savingsRate = hasIncome
        ? (savings / summary.monthlyIncome * 100)
        : 0.0;
    final subtitle = hasIncome
        ? (savingsPositive
              ? '${savingsRate.toStringAsFixed(0)}% of income saved'
              : 'Expenses exceed income by ${savingsRate.abs().toStringAsFixed(0)}%')
        : 'Add income to track savings rate';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: AppColor.surface(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColor.divider(context)),
        boxShadow: [
          BoxShadow(
            color: AppColor.cardShadow(context),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(Icons.savings_rounded, size: 19.sp, color: accentColor),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appTextView(
                  'Net Savings',
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.primaryText(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                appTextView(
                  subtitle,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: hasIncome
                      ? accentColor
                      : AppColor.secondaryText(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 120.w),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: AnimatedAmountText(
                amount: savings,
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: savingsPositive
                    ? AppColor.primaryText(context)
                    : AppColor.expenseRed,
                showPlusSign: savingsPositive && savings > 0,
                compact: savings.abs() >= 1000000,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning!';
  if (hour < 17) return 'Good afternoon!';
  return 'Good evening!';
}

class _HomeHeader extends StatelessWidget {
  final String initials;
  final String userName;
  final VoidCallback onTrackingTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onProfileTap;

  const _HomeHeader({
    required this.initials,
    required this.userName,
    required this.onTrackingTap,
    required this.onSettingsTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: appButton(
            onPressed: onProfileTap,
            variant: AppButtonVariant.ghost,
            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
            borderRadius: 14.r,
            child: Row(
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColor.midnightNavy, AppColor.premiumBlue],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.premiumBlue.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: appTextView(
                      initials,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      appTextView(
                        _greeting(),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColor.secondaryText(context),
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          Flexible(
                            child: appTextView(
                              userName,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColor.primaryText(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Icon(
                            Icons.edit_rounded,
                            size: 13.sp,
                            color: AppColor.secondaryText(
                              context,
                            ).withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.w),
        appButton(
          onPressed: onTrackingTap,
          variant: AppButtonVariant.container,
          width: 40.w,
          height: 40.w,
          padding: EdgeInsets.zero,
          borderRadius: 12.r,
          tooltip: 'SMS Tracking & Alerts',
          child: Icon(
            Icons.notifications_none_rounded,
            size: 20.sp,
            color: AppColor.primaryText(context),
          ),
        ),
        SizedBox(width: 8.w),
        appButton(
          onPressed: onSettingsTap,
          variant: AppButtonVariant.container,
          width: 40.w,
          height: 40.w,
          padding: EdgeInsets.zero,
          borderRadius: 12.r,
          tooltip: 'Settings',
          child: Icon(
            Icons.tune_rounded,
            size: 19.sp,
            color: AppColor.primaryText(context),
          ),
        ),
      ],
    );
  }
}
