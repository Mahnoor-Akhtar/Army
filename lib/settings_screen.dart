import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _syncEnabled = true;
  bool _fcmNotifications = true;
  String _serverRegion = 'ap-southeast-1 (Singapore)';
  String _expiryRule = 'Auto-Return instantly';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: const Text('System Settings', style: TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('SUPABASE SYNC ENGINE', accentColor),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: const Color(0xFF00FF66),
                    title: Text('Supabase Live Synchronization', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('Instantly broadcast status movements across all connected tablets', style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 10)),
                    value: _syncEnabled,
                    onChanged: (val) => setState(() => _syncEnabled = val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    activeColor: const Color(0xFF00FF66),
                    title: Text('FCM Alert Push Notifications', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('Receive real-time banners when personnel statuses change', style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 10)),
                    value: _fcmNotifications,
                    onChanged: (val) => setState(() => _fcmNotifications = val),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text('Database Server Host', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(_serverRegion, style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 11)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: _showServerRegionSelector,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('AUTOMATED LOGISTICS RULES', accentColor),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: Column(
                children: [
                  ListTile(
                    title: Text('Movement Group Expiration Rule', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(_expiryRule, style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 11)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: _showExpiryRuleSelector,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle('SYSTEM TOOLS', accentColor),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                title: const Text('Purge System Cache', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: const Text('Reset mock database entries back to standard defaults', style: TextStyle(fontSize: 10)),
                onTap: _confirmPurge,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w900,
        fontSize: 11,
        letterSpacing: 1.5,
      ),
    );
  }

  void _showServerRegionSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF042011) : Colors.white,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final regions = ['ap-southeast-1 (Singapore)', 'us-east-1 (N. Virginia)', 'eu-central-1 (Frankfurt)', 'local-docker-engine (Localhost)'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: regions.map((r) {
              return ListTile(
                title: Text(r, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                onTap: () {
                  setState(() => _serverRegion = r);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showExpiryRuleSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF042011) : Colors.white,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final rules = ['Auto-Return instantly', 'Fire warning alert notification', 'Wait for manual operator clearance'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: rules.map((rule) {
              return ListTile(
                title: Text(rule, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                onTap: () {
                  setState(() => _expiryRule = rule);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _confirmPurge() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF042011) : Colors.white,
          title: const Text('PURGE CACHE?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          content: Text(
            'This action resets all in-memory mock data to the default states. Added profiles and custom groups will be wiped out.',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          actions: [
            TextButton(
              child: Text('CANCEL', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('RESET CACHE', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mock database cache reset. Please restart or hot reload the app.'), backgroundColor: Colors.redAccent),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
