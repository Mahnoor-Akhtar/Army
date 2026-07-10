import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'add_edit_personnel_screen.dart';
import 'status_update_screen.dart';

class PersonnelDetailScreen extends StatefulWidget {
  final String armyNo;

  const PersonnelDetailScreen({super.key, required this.armyNo});

  @override
  State<PersonnelDetailScreen> createState() => _PersonnelDetailScreenState();
}

class _PersonnelDetailScreenState extends State<PersonnelDetailScreen> {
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
    if (mounted) setState(() {});
  }

  Color _getBatteryColor(String? bty) {
    switch (bty) {
      case 'P Bty':
        return const Color(0xFF90A4AE); // Light Gray
      case 'Q Bty':
        return const Color(0xFFFFB74D); // Light Orange
      case 'R Bty':
        return const Color(0xFF81C784); // Light Green
      case 'HQ Bty':
        return const Color(0xFFE57373); // Light Red / Crimson
      default:
        return const Color(0xFF7F8C8D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final personnelList = _manager.personnel;
    final index = personnelList.indexWhere((p) => p['armyNo'] == widget.armyNo);

    if (index == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Personnel profile not found.')),
      );
    }

    final p = personnelList[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final btyColor = _getBatteryColor(p['battery']);

    final statusHistory = List<Map<String, dynamic>>.from(p['statusHistory'] ?? []);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        elevation: 0,
        title: Text(
          'Personnel Profile',
          style: const TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          // Edit Button (shown to data entry / administrator roles)
          if (_manager.isDataEntry)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEditPersonnelScreen(personnel: p),
                  ),
                );
              },
              tooltip: 'Edit Profile',
            ),
          // Delete Button (shown to admins only)
          if (_manager.isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => _confirmDelete(context, p),
              tooltip: 'Delete Profile',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROFILE HEAD CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Battery Themed Initials Icon
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: btyColor.withOpacity(0.12),
                          border: Border.all(color: btyColor, width: 2.0),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p['initials'] ?? 'GP',
                          style: TextStyle(
                            color: btyColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Rank, Name, Army No
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0C5A32).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    p['rank'] ?? 'Sep',
                                    style: const TextStyle(
                                      color: Color(0xFF0C5A32),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: btyColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    p['battery'] ?? 'HQ Bty',
                                    style: TextStyle(
                                      color: btyColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p['name'] ?? '',
                              style: TextStyle(
                                color: textThemeColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Army No: ${p['armyNo']}',
                              style: TextStyle(
                                color: textThemeColor.withOpacity(0.55),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  // Primary Quick Status Action
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CURRENT STATUS',
                            style: TextStyle(
                              color: textThemeColor.withOpacity(0.45),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: p['status'] == 'Present'
                                  ? const Color(0xFF00FF66).withOpacity(0.12)
                                  : p['status'] == 'Leave'
                                      ? const Color(0xFFFF9800).withOpacity(0.12)
                                      : const Color(0xFF2196F3).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p['status'] ?? 'Present',
                              style: TextStyle(
                                color: p['status'] == 'Present'
                                    ? const Color(0xFF0E7A43)
                                    : p['status'] == 'Leave'
                                        ? const Color(0xFFB36200)
                                        : const Color(0xFF0D6FB8),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_manager.isDataEntry)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.swap_horiz, size: 16),
                          label: const Text('UPDATE STATUS'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0C5A32),
                            foregroundColor: const Color(0xFFFFF0B3),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StatusUpdateScreen(armyNo: p['armyNo']),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // REGIMENT CLASSIFICATION DETAILS
            _buildSectionTitle('REGIMENTAL CLASSIFICATION', accentColor),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
              ),
              child: Column(
                children: [
                  _buildDetailRow('Trade Qualification', p['trade'] ?? 'Gnr', textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Ethnic Class Division', p['class'] ?? 'Pb', textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Medical Standard', p['medical'] ?? 'AYE', textThemeColor),
                  const Divider(height: 20),
                  _buildDetailRow('Contact Registry', p['phone'] ?? '+92 300 0000000', textThemeColor),
                  if (p['remarks'] != null && p['remarks'].toString().isNotEmpty) ...[
                    const Divider(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Remarks',
                              style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p['remarks'],
                          style: TextStyle(color: textThemeColor, fontSize: 13, height: 1.3),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 25),

            // STATUS HISTORY TIMELINE
            _buildSectionTitle('STATUS TIMELINE HISTORY', accentColor),
            const SizedBox(height: 10),
            if (statusHistory.isEmpty)
              Text('No status movement history logged yet.', style: TextStyle(color: textThemeColor.withOpacity(0.5)))
            else
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: statusHistory.length,
                  itemBuilder: (context, idx) {
                    final item = statusHistory[idx];
                    final isFirst = idx == 0;
                    final isLast = idx == statusHistory.length - 1;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Timeline line & circle indicators
                          Column(
                            children: [
                              Container(
                                width: 2,
                                height: 8,
                                color: isFirst ? Colors.transparent : accentColor.withOpacity(0.3),
                              ),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: isFirst ? const Color(0xFF00FF66) : accentColor.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                  boxShadow: isFirst
                                      ? [
                                          const BoxShadow(
                                            color: Color(0xFF00FF66),
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                          )
                                        ]
                                      : null,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: isLast ? Colors.transparent : accentColor.withOpacity(0.3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          // Content details
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item['status'] ?? 'Present',
                                        style: TextStyle(
                                          color: isFirst ? textThemeColor : textThemeColor.withOpacity(0.8),
                                          fontWeight: isFirst ? FontWeight.w900 : FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        item['date'] ?? '2026-07-09',
                                        style: TextStyle(
                                          color: textThemeColor.withOpacity(0.45),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['remarks'] ?? 'Status updated.',
                                    style: TextStyle(
                                      color: textThemeColor.withOpacity(0.65),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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

  Widget _buildDetailRow(String label, String val, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 13)),
        Text(val, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> p) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF042011) : Colors.white,
          title: const Text('DELETE PROFILE?', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
          content: Text(
            'Are you sure you want to permanently delete the personnel records of ${p['rank']} ${p['name']} (${p['armyNo']})? This action is irreversible.',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          actions: [
            TextButton(
              child: Text('CANCEL', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('DELETE RECORD', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.pop(ctx); // Close dialog
                _manager.deletePersonnel(p['armyNo']);
                Navigator.pop(context); // Close detail page
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Personnel ${p['rank']} ${p['name']} deleted from database.'),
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
