import 'package:flutter/material.dart';
import 'mock_data.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  late MockDataManager _manager;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedUser = 'All';

  @override
  void initState() {
    super.initState();
    _manager = MockDataManager();
    _manager.addListener(_updateState);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _manager.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) setState(() {});
  }

  Color _getActionColor(String action) {
    final lower = action.toLowerCase();
    if (lower.contains('added') || lower.contains('created')) {
      return const Color(0xFF00FF66); // Green
    } else if (lower.contains('deleted') || lower.contains('disbanded') || lower.contains('remove')) {
      return Colors.redAccent; // Red
    } else if (lower.contains('status') || lower.contains('moved') || lower.contains('shifted')) {
      return const Color(0xFFFF9800); // Orange
    } else {
      return const Color(0xFF2196F3); // Blue
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    final allLogs = _manager.auditLogs;

    // Apply filter
    final filteredLogs = allLogs.where((log) {
      final act = (log['action'] ?? '').toString().toLowerCase();
      final usr = (log['user'] ?? '').toString().toLowerCase();
      
      final matchesSearch = act.contains(_searchQuery.toLowerCase()) || usr.contains(_searchQuery.toLowerCase());
      final matchesUser = _selectedUser == 'All' || log['user'] == _selectedUser;
      
      return matchesSearch && matchesUser;
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: const Text('Immutable Audit Trail', style: TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: Column(
        children: [
          // Filter inputs container
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            color: isDark ? const Color(0xFF042011).withOpacity(0.3) : const Color(0xFFE2EFE9).withOpacity(0.4),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: textThemeColor),
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: textThemeColor.withOpacity(0.4)),
                    hintText: 'Search logs by action details...',
                    hintStyle: TextStyle(color: textThemeColor.withOpacity(0.35), fontSize: 13),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF0A2214).withOpacity(0.7) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: cardBorder)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Admin', 'User-2', 'System'].map((user) {
                      final isSel = _selectedUser == user;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(user),
                          selected: isSel,
                          onSelected: (val) {
                            if (val) setState(() => _selectedUser = user);
                          },
                          backgroundColor: isDark ? const Color(0xFF0A2214) : Colors.white,
                          selectedColor: const Color(0xFF0C5A32),
                          labelStyle: TextStyle(
                            color: isSel ? const Color(0xFFFFF0B3) : (isDark ? Colors.white70 : const Color(0xFF0C5A32)),
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: isSel ? const Color(0xFFFFF0B3).withOpacity(0.5) : cardBorder),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Logs listing
          Expanded(
            child: filteredLogs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_toggle_off, size: 64, color: accentColor.withOpacity(0.4)),
                        const SizedBox(height: 16),
                        Text('No matching logs found', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, idx) {
                      final log = filteredLogs[idx];
                      final actionColor = _getActionColor(log['action'] ?? '');

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // User Tag
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0C5A32).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      log['user'] ?? 'Operator',
                                      style: const TextStyle(
                                        color: Color(0xFF0C5A32),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                  // Date & Time
                                  Text(
                                    '${log['date']} · ${log['time']}',
                                    style: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              
                              // Action detail and colored indicator bar
                              Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: actionColor,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      log['action'] ?? '',
                                      style: TextStyle(color: textThemeColor, fontSize: 13, height: 1.3, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
