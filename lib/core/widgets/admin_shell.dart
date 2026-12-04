import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constant/app_colors.dart';
import '../constant/app_text_styles.dart';
import '../routing/app_router.dart';
import '../services/setup_service_locator.dart';
import '../utils/responsive_utils.dart';
import '../../features/auth/domain/repos/auth_repo.dart';
import 'admin_sidebar.dart';

class AdminShell extends StatefulWidget {
  final Widget child;
  final String currentRoute;
  final String? title;

  const AdminShell({
    super.key,
    required this.child,
    required this.currentRoute,
    this.title,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _navigate(String route) async {
    if (route == AppRouter.kLogin) {
      await getIt<AuthRepo>().signOut();
      if (!mounted) return;
      context.go(AppRouter.kLogin);
      if (ResponsiveUtils.isMobile(context)) {
        _scaffoldKey.currentState?.closeDrawer();
      }
      return;
    }

    if (route == widget.currentRoute) {
      if (ResponsiveUtils.isMobile(context)) {
        _scaffoldKey.currentState?.closeDrawer();
      }
      return;
    }
    context.go(route);
    if (ResponsiveUtils.isMobile(context)) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  String get _pageTitle {
    if (widget.title != null) return widget.title!;
    for (final item in adminNavItems) {
      if (widget.currentRoute == item.route ||
          (item.route == '/books' &&
              widget.currentRoute.startsWith('/books'))) {
        return item.label;
      }
    }
    return 'Admin';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    if (isMobile) {
      return _buildMobileLayout();
    }

    if (isTablet) {
      return _buildTabletLayout();
    }

    return _buildDesktopLayout(isDesktop);
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Drawer(
        child: AdminSidebar(
          currentRoute: widget.currentRoute,
          onNavigate: _navigate,
        ),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(_pageTitle, style: AppTextStyles.heading3),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
      ),
      body: widget.child,
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AdminSidebar(
            currentRoute: widget.currentRoute,
            onNavigate: _navigate,
            isCollapsed: true,
          ),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(compact: true),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(bool isDesktop) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AdminSidebar(
            currentRoute: widget.currentRoute,
            onNavigate: _navigate,
          ),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(compact: false),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar({required bool compact}) {
    return Container(
      height: compact ? 64 : 72,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.contentPadding(context),
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _pageTitle,
              style: compact ? AppTextStyles.heading3 : AppTextStyles.heading2,
            ),
          ),
          const _AdminChip(),
        ],
      ),
    );
  }
}

class _AdminChip extends StatelessWidget {
  const _AdminChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Text(
            'Admin',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminPageContent extends StatelessWidget {
  final Widget child;
  final Widget? headerAction;

  /// When provided, phones/tablets get a pull-to-refresh gesture. Desktop
  /// screens add their own visible Refresh button instead.
  final Future<void> Function()? onRefresh;

  const AdminPageContent({
    super.key,
    required this.child,
    this.headerAction,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: onRefresh == null
          ? null
          : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(ResponsiveUtils.contentPadding(context)),
      child: child,
    );

    if (onRefresh != null && !ResponsiveUtils.isDesktop(context)) {
      return RefreshIndicator(onRefresh: onRefresh!, child: scrollView);
    }

    return scrollView;
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  /// Caps the column count below the device default.
  ///
  /// The dashboard KPI row wants the full 1/2/4 breakpoint split, but a form
  /// wants at most two fields per row before stacking: pass `2` to keep the
  /// single-column mobile behaviour while avoiding a four-column form on a
  /// wide desktop. The effective count never exceeds
  /// [ResponsiveUtils.gridColumns], so a phone always stacks.
  final int? maxColumns;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.maxColumns,
  });

  @override
  Widget build(BuildContext context) {
    final deviceColumns = ResponsiveUtils.gridColumns(context);
    final columns = maxColumns == null || maxColumns! >= deviceColumns
        ? deviceColumns
        : maxColumns!;

    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => Padding(
                  padding: EdgeInsets.only(bottom: spacing),
                  child: child,
                ))
            .toList(),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children
              .map((child) => SizedBox(width: itemWidth, child: child))
              .toList(),
        );
      },
    );
  }
}

/// Lays [cards] out as a single column on a phone and a two-column grid on a
/// tablet.
///
/// Desktop list screens render a `DataTable` instead and never call this. The
/// cards are built eagerly on purpose: the previous `ListView`s they replace
/// already used `shrinkWrap` + `NeverScrollableScrollPhysics` inside a scroll
/// view, so every item was built anyway.
class ResponsiveCardList extends StatelessWidget {
  final List<Widget> cards;
  final double spacing;
  final EdgeInsets padding;

  const ResponsiveCardList({
    super.key,
    required this.cards,
    this.spacing = 12,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();

    final columns = ResponsiveUtils.isMobile(context) ? 1 : 2;

    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final end = i + columns > cards.length ? cards.length : i + columns;
      final rowCards = cards.sublist(i, end);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: spacing),
              Expanded(
                child: j < rowCards.length
                    ? rowCards[j]
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            rows[i],
          ],
        ],
      ),
    );
  }
}
