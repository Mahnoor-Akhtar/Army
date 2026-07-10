import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'personnel_list_screen.dart';
import 'group_list_screen.dart';
import 'reports_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import 'audit_log_screen.dart';
import 'user_management_screen.dart';
import 'mock_data.dart';

class HomeNavigationShell extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  const HomeNavigationShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
  });

  @override
  State<HomeNavigationShell> createState() => _HomeNavigationShellState();
}

class _HomeNavigationShellState extends State<HomeNavigationShell> {
  int _currentTab = 0;
  late MockDataManager _manager;

  @override
  void initState() {
    super.initState();
    _manager = MockDataManager();
    _manager.addListener(_updateState);
  }

  @override
  void dispose() {
    _manager.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    // Theme-specific colors
    final navBg = isDark ? const Color(0xFF042011) : Colors.white;
    final navBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.35) : const Color(0xFF0C5A32).withOpacity(0.18);
    final activeTabColor = isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32);
    final inactiveTabColor = isDark ? Colors.white.withOpacity(0.4) : Colors.black.withOpacity(0.4);

    final List<Widget> tabs = [
      DashboardScreen(isDarkMode: isDark, onToggleTheme: widget.onToggleTheme),
      PersonnelListScreen(isDarkMode: isDark, onToggleTheme: widget.onToggleTheme),
      GroupListScreen(isDarkMode: isDark, onToggleTheme: widget.onToggleTheme),
      ReportsScreen(isDarkMode: isDark, onToggleTheme: widget.onToggleTheme),
      MoreMenuScreen(
        isDarkMode: isDark,
        onToggleTheme: widget.onToggleTheme,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: tabs,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: navBg.withOpacity(isDark ? 0.92 : 0.95),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: navBorder,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32)).withOpacity(isDark ? 0.08 : 0.04),
                  blurRadius: 12,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Home'),
                _buildNavItem(1, Icons.people_outline, Icons.people, 'Personnel'),
                _buildNavItem(2, Icons.groups_outlined, Icons.groups, 'Groups'),
                _buildNavItem(3, Icons.analytics_outlined, Icons.analytics, 'Reports'),
                _buildNavItem(4, Icons.more_horiz_outlined, Icons.more_horiz, 'More'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData solidIcon, String label) {
    final isSelected = _currentTab == index;
    final isDark = widget.isDarkMode;
    
    final activeColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final inactiveColor = isDark ? Colors.white.withOpacity(0.5) : const Color(0xFF0C5A32).withOpacity(0.5);

    return InkWell(
      onTap: () {
        setState(() {
          _currentTab = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: isDark ? const Color(0xFF0C5A32).withOpacity(0.3) : const Color(0xFF0C5A32).withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? solidIcon : outlineIcon,
              color: isSelected ? activeColor : inactiveColor,
              size: isSelected ? 24 : 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Quick Dashboard-style hub for extra/optional screens
class MoreMenuScreen extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  const MoreMenuScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    final manager = MockDataManager();
    final username = manager.currentUser.toUpperCase();
    final role = manager.currentUserRole;
    final initials = username.length >= 2 ? username.substring(0, 2) : (username.isNotEmpty ? username : 'US');

    String displayName = '';
    String roleDesc = '';
    if (role == 'Administrator') {
      displayName = 'Super Admin (${manager.currentUser})';
      roleDesc = 'System Owner · Full Access';
    } else if (role == 'Data Entry') {
      displayName = 'Data Entry (${manager.currentUser})';
      roleDesc = 'Editor · Limited Access';
    } else {
      displayName = 'Guest (${manager.currentUser.isEmpty ? 'user' : manager.currentUser})';
      roleDesc = 'Auditor · Read-Only Access';
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        elevation: 0,
        title: const Text(
          'More Options',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 20,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current User Quick Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF0C5A32),
                    child: Text(
                      initials,
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          roleDesc,
                          style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            Text(
              'MANAGEMENT MODULES',
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),

            if (manager.isAdmin) ...[
              _buildMenuItem(
                context,
                Icons.manage_accounts,
                'User Management',
                'Configure app operators, update credentials & roles',
                const UserManagementScreen(),
              ),
            ],
            _buildMenuItem(
              context,
              Icons.notifications_active_outlined,
              'Notifications Panel',
              'View logs of active alerts and updates',
              const NotificationsScreen(),
            ),
            if (manager.isAdmin) ...[
              _buildMenuItem(
                context,
                Icons.history_toggle_off,
                'Audit Logs',
                'Chronological records of all system edits',
                const AuditLogScreen(),
              ),
            ],

            const SizedBox(height: 25),
            Text(
              'ACCOUNT & SYSTEM',
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),

            _buildMenuItem(
              context,
              Icons.person_pin,
              'My Profile',
              'Check account credentials and permissions',
              const ProfileScreen(),
            ),
            if (manager.isAdmin) ...[
              _buildMenuItem(
                context,
                Icons.settings_outlined,
                'Settings',
                'Theme mode, database config, and general parameters',
                const SettingsScreen(),
              ),
            ],

            const SizedBox(height: 35),
            
            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text('LOGOUT FROM SYSTEM', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF2A0808) : const Color(0xFFFDE8E8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.redAccent, width: 0.8),
                  ),
                ),
                onPressed: onLogout,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget targetScreen,
  ) {
    final isDark = isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final border = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => targetScreen),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(icon, color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32), size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.3), size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
