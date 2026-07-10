import 'package:flutter/material.dart';
import 'mock_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    final manager = MockDataManager();
    final username = manager.currentUser;
    final role = manager.currentUserRole;
    final initials = username.length >= 2 ? username.substring(0, 2).toUpperCase() : (username.isNotEmpty ? username.toUpperCase() : 'US');
    final email = '${username.isEmpty ? 'guest' : username}@pakistanarmy.gov.pk';

    String terminalAuth = '';
    if (role == 'Administrator') {
      terminalAuth = 'Level-5 (Highest)';
    } else if (role == 'Data Entry') {
      terminalAuth = 'Level-3 (Medium)';
    } else {
      terminalAuth = 'Level-1 (View-Only)';
    }

    final p1 = manager.isDataEntry; // Manage Personnel Profiles (Add, Edit, Delete)
    final p2 = manager.isDataEntry; // Configure Movement Groups & Auto-Returns
    final p3 = manager.isAdmin; // Configure Database Sync & Connections
    final p4 = manager.isAdmin; // Manage Operating User Access Permissions
    final p5 = manager.isAdmin; // Audit Immutable Session History Logs

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: const Text('My Profile', style: TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Centered User avatar
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF0C5A32),
                    child: Text(
                      initials,
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 26),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    role,
                    style: TextStyle(color: textThemeColor, fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Profile info details
            _buildSectionTitle('ACCOUNT SECURITY PROFILE', accentColor),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: Column(
                children: [
                  _buildDetailRow('Security Division', 'GHQ Signal Wing', textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Assigned Role', role, textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Terminal Authorization', terminalAuth, textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Last Login Session', DateTime.now().toString().substring(0, 16), textThemeColor),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Privileges list
            _buildSectionTitle('SYSTEM PRIVILEGES LIST', accentColor),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: Column(
                children: [
                  _buildPrivilegeTile('Manage Personnel Profiles (Add, Edit, Delete)', p1, textThemeColor),
                  _buildPrivilegeTile('Configure Movement Groups & Auto-Returns', p2, textThemeColor),
                  _buildPrivilegeTile('Configure Database Sync & Connections', p3, textThemeColor),
                  _buildPrivilegeTile('Manage Operating User Access Permissions', p4, textThemeColor),
                  _buildPrivilegeTile('Audit Immutable Session History Logs', p5, textThemeColor),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 11,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String val, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 13)),
        Text(val, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildPrivilegeTile(String desc, bool allowed, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(
            allowed ? Icons.check_circle_outline : Icons.cancel_outlined,
            color: allowed ? const Color(0xFF00FF66) : Colors.redAccent,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              desc,
              style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
