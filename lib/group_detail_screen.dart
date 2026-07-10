import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'create_edit_group_screen.dart';
import 'status_update_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late MockDataManager _manager;
  bool _autoReturnEnabled = true;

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
    if (mounted) setState(() {});
  }

  Color _getTypeColor(String? type) {
    switch (type) {
      case 'Travel':
        return const Color(0xFF2196F3);
      case 'Training':
        return const Color(0xFF00FF66);
      case 'Sports':
        return const Color(0xFFFF9800);
      case 'Working Party':
        return const Color(0xFFE57373);
      default:
        return const Color(0xFF7F8C8D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupList = _manager.groups;
    final index = groupList.indexWhere((g) => g['id'] == widget.groupId);

    if (index == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Group not found.')),
      );
    }

    final group = groupList[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final typeColor = _getTypeColor(group['type']);

    final memberNos = List<String>.from(group['members'] ?? []);
    final personnelList = _manager.personnel;

    // Resolve details of group leader
    final headIndex = personnelList.indexWhere((p) => p['armyNo'] == group['headArmyNo']);
    final Map<String, dynamic>? groupHead = headIndex != -1 ? personnelList[headIndex] : null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        elevation: 0,
        title: const Text(
          'Group Details',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          // Edit Group Action (Data Entry or Admin)
          if (_manager.isDataEntry)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateEditGroupScreen(group: group),
                  ),
                );
              },
              tooltip: 'Edit Group',
            ),
          // Delete Group Action (Admin only)
          if (_manager.isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _confirmDelete(context, group),
              tooltip: 'Delete Group',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER BOX
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: typeColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          (group['type'] ?? 'Travel').toUpperCase(),
                          style: TextStyle(color: typeColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5),
                        ),
                      ),
                      Text(
                        'Status: ${group['status'] ?? 'Active'}',
                        style: const TextStyle(color: Color(0xFF0E7A43), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    group['name'] ?? '',
                    style: TextStyle(color: textThemeColor, fontWeight: FontWeight.w900, fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Transit Location: ${group['location'] ?? 'N/A'}',
                    style: TextStyle(color: textThemeColor.withOpacity(0.6), fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),
                  
                  // Transit Dates
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('DEPARTURE DATE', style: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(group['startDate'] ?? '', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      Icon(Icons.arrow_forward, color: accentColor.withOpacity(0.6), size: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('EXPECTED RETURN', style: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(group['endDate'] ?? '', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // GROUP HEAD LEADER DETAILS
            _buildSectionTitle('GROUP COMMANDING HEAD', accentColor),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF0C5A32),
                    child: Text(
                      groupHead != null ? (groupHead['initials'] ?? 'L') : 'L',
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group['headName'] ?? 'No Head Assigned',
                          style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Army Reg: ${group['headArmyNo']} · Status: ${groupHead != null ? groupHead['status'] : "Unknown"}',
                          style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (_manager.isDataEntry)
                    IconButton(
                      icon: Icon(Icons.swap_horiz, color: accentColor),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StatusUpdateScreen(armyNo: group['headArmyNo']),
                          ),
                        );
                      },
                      tooltip: 'Update Leader Status (Cascades to all members)',
                    ),
                ],
              ),
            ),
            
            // Cascaded warning text
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 4.0),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFFFF9800), size: 12),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Changing Group Head status cascades to all group members automatically.',
                      style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // AUTO-RETURN CONFIG CARD
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cardBorder),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFF00FF66),
                title: Text(
                  'Auto-Return on End Date',
                  style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  'Instantly move all personnel back to "Present" once return date arrives.',
                  style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 10),
                ),
                value: _autoReturnEnabled,
                onChanged: _manager.isDataEntry
                    ? (val) {
                        setState(() {
                          _autoReturnEnabled = val;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Auto-return configured to: ${val ? "ON" : "OFF"}'),
                            backgroundColor: const Color(0xFF0C5A32),
                          ),
                        );
                      }
                    : null,
              ),
            ),
            const SizedBox(height: 25),

            // ASSIGNED MEMBERS LIST
            _buildSectionTitle('ASSIGNED GROUP MEMBERS (${memberNos.length})', accentColor),
            const SizedBox(height: 10),
            if (memberNos.isEmpty)
              Text('No members registered in this group.', style: TextStyle(color: textThemeColor.withOpacity(0.5)))
            else
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: memberNos.length,
                  itemBuilder: (context, idx) {
                    final memberNo = memberNos[idx];
                    final pIdx = personnelList.indexWhere((p) => p['armyNo'] == memberNo);
                    
                    if (pIdx == -1) return const SizedBox();
                    final person = personnelList[pIdx];
                    final isLeader = person['armyNo'] == group['headArmyNo'];

                    return Column(
                      children: [
                        ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: const Color(0xFF0C5A32).withOpacity(0.1),
                            child: Text(
                              person['initials'] ?? 'P',
                              style: const TextStyle(color: Color(0xFF0C5A32), fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                '${person['rank']} ${person['name']}',
                                style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              if (isLeader) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: accentColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'LEADER',
                                    style: TextStyle(color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFFB58A1B), fontWeight: FontWeight.bold, fontSize: 8),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            'Reg No: ${person['armyNo']} · Bty: ${person['battery']}',
                            style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: person['status'] == 'Present'
                                  ? const Color(0xFF00FF66).withOpacity(0.1)
                                  : const Color(0xFFFF9800).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              person['status'] ?? 'Present',
                              style: TextStyle(
                                color: person['status'] == 'Present' ? const Color(0xFF0E7A43) : const Color(0xFFB36200),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        if (idx != memberNos.length - 1)
                          Divider(height: 1, color: textThemeColor.withOpacity(0.06)),
                      ],
                    );
                  },
                ),
              ),
            
            if (group['remarks'] != null && group['remarks'].toString().isNotEmpty) ...[
              const SizedBox(height: 25),
              _buildSectionTitle('TRANSIT REMARKS & INSTRUCTIONS', accentColor),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                ),
                child: Text(
                  group['remarks'],
                  style: TextStyle(color: textThemeColor, fontSize: 13, height: 1.4),
                ),
              ),
            ],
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

  void _confirmDelete(BuildContext context, Map<String, dynamic> g) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF042011) : Colors.white,
          title: const Text('DISBAND GROUP?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          content: Text(
            'Are you sure you want to disband the movement group "${g['name']}"? Members will remain registered but group assignment metadata will be lost.',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          actions: [
            TextButton(
              child: Text('CANCEL', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('DISBAND GROUP', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.pop(ctx);
                _manager.deleteGroup(g['id']);
                Navigator.pop(context); // Close detail page
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Group "${g['name']}" disbanded successfully.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
