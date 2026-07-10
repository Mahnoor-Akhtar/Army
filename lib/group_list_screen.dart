import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'group_detail_screen.dart';
import 'create_edit_group_screen.dart';

class GroupListScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const GroupListScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  late MockDataManager _manager;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'All';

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

  IconData _getTypeIcon(String? type) {
    switch (type) {
      case 'Travel':
        return Icons.local_shipping_outlined;
      case 'Training':
        return Icons.model_training;
      case 'Sports':
        return Icons.sports_soccer;
      case 'Working Party':
        return Icons.construction_outlined;
      default:
        return Icons.groups;
    }
  }

  Color _getTypeColor(String? type) {
    switch (type) {
      case 'Travel':
        return const Color(0xFF2196F3); // Blue
      case 'Training':
        return const Color(0xFF00FF66); // Green
      case 'Sports':
        return const Color(0xFFFF9800); // Orange
      case 'Working Party':
        return const Color(0xFFE57373); // Red
      default:
        return const Color(0xFF7F8C8D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final appBarBg = isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32);

    // Apply filter and search
    final filteredGroups = _manager.groups.where((g) {
      final name = (g['name'] ?? '').toString().toLowerCase();
      final loc = (g['location'] ?? '').toString().toLowerCase();
      final matchesSearch = name.contains(_searchQuery.toLowerCase()) || loc.contains(_searchQuery.toLowerCase());
      final matchesType = _selectedType == 'All' || g['type'] == _selectedType;
      return matchesSearch && matchesType;
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        title: const Text(
          'Group Management',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter header box
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            color: isDark ? const Color(0xFF042011).withOpacity(0.3) : const Color(0xFFE2EFE9).withOpacity(0.4),
            child: Column(
              children: [
                // Search Input
                TextField(
                  controller: _searchController,
                  style: TextStyle(color: textThemeColor),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.trim();
                    });
                  },
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: textThemeColor.withOpacity(0.4)),
                    hintText: 'Search groups by name or destination...',
                    hintStyle: TextStyle(color: textThemeColor.withOpacity(0.35), fontSize: 13),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF0A2214).withOpacity(0.7) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: accentColor.withOpacity(0.6)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Horizontal category chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Travel', 'Training', 'Sports', 'Working Party'].map((type) {
                      final isSel = _selectedType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(type),
                          selected: isSel,
                          onSelected: (val) {
                            if (val) setState(() => _selectedType = type);
                          },
                          backgroundColor: isDark ? const Color(0xFF0A2214) : Colors.white,
                          selectedColor: const Color(0xFF0C5A32),
                          labelStyle: TextStyle(
                            color: isSel
                                ? const Color(0xFFFFF0B3)
                                : isDark
                                    ? Colors.white70
                                    : const Color(0xFF0C5A32),
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSel
                                  ? const Color(0xFFFFF0B3).withOpacity(0.5)
                                  : cardBorder,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          
          // Groups list builder
          Expanded(
            child: filteredGroups.isEmpty
                ? _buildEmptyState(textThemeColor, accentColor)
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredGroups.length,
                    itemBuilder: (context, index) {
                      final group = filteredGroups[index];
                      final typeColor = _getTypeColor(group['type']);
                      final typeIcon = _getTypeIcon(group['type']);
                      final membersList = List<String>.from(group['members'] ?? []);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GroupDetailScreen(groupId: group['id']),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: cardBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.01),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title and Type Badge
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        group['name'] ?? '',
                                        style: TextStyle(
                                          color: textThemeColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: typeColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: typeColor.withOpacity(0.3), width: 0.8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(typeIcon, color: typeColor, size: 10),
                                          const SizedBox(width: 4),
                                          Text(
                                            group['type'] ?? '',
                                            style: TextStyle(
                                              color: typeColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                
                                // Group Head and Location
                                Row(
                                  children: [
                                    Icon(Icons.person, color: textThemeColor.withOpacity(0.4), size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Leader: ',
                                      style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 12),
                                    ),
                                    Text(
                                      group['headName'] ?? 'Not assigned',
                                      style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(Icons.place_outlined, color: textThemeColor.withOpacity(0.4), size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Location: ',
                                      style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 12),
                                    ),
                                    Text(
                                      group['location'] ?? 'HQ Base',
                                      style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                
                                // Members Count and Departure info
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.people_outline, color: accentColor, size: 18),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${membersList.length} Personnel Assigned',
                                          style: TextStyle(
                                            color: textThemeColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Until: ${group['endDate']}',
                                      style: TextStyle(
                                        color: textThemeColor.withOpacity(0.55),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _manager.isDataEntry
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF0C5A32),
              foregroundColor: const Color(0xFFFFF0B3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateEditGroupScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildEmptyState(Color textThemeColor, Color accentColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_work_outlined, size: 64, color: accentColor.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(
            'No active movement groups',
            style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            'Try filtering with other types or add a new group.',
            style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
