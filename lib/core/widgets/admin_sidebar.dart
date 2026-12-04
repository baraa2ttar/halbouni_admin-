import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../constant/app_constants.dart';
import '../constant/app_text_styles.dart';
import '../routing/app_router.dart';

class AdminNavItem {
  final String label;
  final IconData icon;
  final String route;

  const AdminNavItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}

const List<AdminNavItem> adminNavItems = [
  AdminNavItem(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    route: '/dashboard',
  ),
  AdminNavItem(
    label: 'Books',
    icon: Icons.menu_book_outlined,
    route: '/books',
  ),
  AdminNavItem(
    label: 'Categories',
    icon: Icons.category_outlined,
    route: '/categories',
  ),
  AdminNavItem(
    label: 'Orders',
    icon: Icons.receipt_long_outlined,
    route: '/orders',
  ),
  AdminNavItem(
    label: 'Settings',
    icon: Icons.settings_outlined,
    route: '/settings',
  ),
];

class AdminSidebar extends StatelessWidget {
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final bool isCollapsed;

  const AdminSidebar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
    this.isCollapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isCollapsed
          ? AppConstants.sidebarWidthCollapsed
          : AppConstants.sidebarWidthExpanded,
      color: AppColors.sidebar,
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 1, color: Colors.white12),
          const SizedBox(height: 8),
          Expanded(child: _buildNavItems(context)),
          const Divider(height: 1, color: Colors.white12),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(
        horizontal: isCollapsed ? 12 : 20,
      ),
      alignment: isCollapsed ? Alignment.center : Alignment.centerLeft,
      child: isCollapsed
          ? const Icon(Icons.storefront, color: AppColors.primary, size: 28)
          : Row(
              children: [
                const Icon(Icons.storefront, color: AppColors.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Halbouni',
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.textOnDark,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNavItems(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      children: [
        if (!isCollapsed)
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Text(
              'MENU',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.textMuted,
              ),
            ),
          ),
        for (final item in adminNavItems) _buildNavItem(item),
      ],
    );
  }

  Widget _buildNavItem(AdminNavItem item) {
    final isActive = _isRouteActive(currentRoute, item.route);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isActive ? AppColors.sidebarActive : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => onNavigate(item.route),
          borderRadius: BorderRadius.circular(10),
          hoverColor: AppColors.sidebarHover,
          child: Stack(
            children: [
              if (isActive && !isCollapsed)
                Positioned(
                  left: 0,
                  top: 10,
                  bottom: 10,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              Container(
                height: 48,
                padding: EdgeInsets.symmetric(
                  horizontal: isCollapsed ? 0 : 16,
                ),
                alignment: isCollapsed ? Alignment.center : null,
                child: isCollapsed
                    ? Tooltip(
                        message: item.label,
                        child: Icon(
                          item.icon,
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textMuted,
                          size: 22,
                        ),
                      )
                    : Row(
                        children: [
                          Icon(
                            item.icon,
                            color: isActive
                                ? AppColors.primary
                                : AppColors.textMuted,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.label,
                              style: AppTextStyles.sidebarItem.copyWith(
                                color: isActive
                                    ? AppColors.textOnDark
                                    : AppColors.textMuted,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isCollapsed ? 8 : 16),
      child: isCollapsed
          ? IconButton(
              onPressed: () => onNavigate(AppRouter.kLogin),
              icon: const Icon(Icons.logout, color: AppColors.textMuted),
              tooltip: 'Logout',
            )
          : ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              leading: const Icon(Icons.logout, color: AppColors.textMuted),
              title: Text(
                'Logout',
                style: AppTextStyles.sidebarItem.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              onTap: () => onNavigate(AppRouter.kLogin),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              hoverColor: AppColors.sidebarHover,
            ),
    );
  }

  bool _isRouteActive(String current, String itemRoute) {
    if (current == itemRoute) return true;
    if (itemRoute == '/books' && current.startsWith('/books')) return true;
    return false;
  }
}
