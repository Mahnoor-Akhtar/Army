import 'dart:async';
import 'package:flutter/material.dart';
import 'mock_data.dart';

class ReportsScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const ReportsScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final List<Map<String, dynamic>> _reportTypes = [
    {'title': 'Daily State Report', 'desc': 'Overall strength state snapshot and active duties count', 'icon': Icons.assignment},
    {'title': 'Leave Report', 'desc': 'Register of personnel on Privilege, Casual or Weekend leaves', 'icon': Icons.time_to_leave},
    {'title': 'Personnel Returning Today', 'desc': 'Tracker of groups or individuals whose return date is today', 'icon': Icons.today},
    {'title': 'CMH Report', 'desc': 'Listing of hospitalized individuals with active facility tags', 'icon': Icons.local_hospital},
    {'title': 'Attachment Report', 'desc': 'Personnel attached to PMA, MCJ, GHQ, or Corps HQ', 'icon': Icons.attach_file},
    {'title': 'Group Report', 'desc': 'Movement summary profiles for all active groups', 'icon': Icons.group_work},
    {'title': 'House Distribution Report', 'desc': 'Manpower breakdown by P, Q, R, HQ battery houses', 'icon': Icons.home},
    {'title': 'Employment Distribution Report', 'desc': 'Strength spread across Fixed and Temp regimental trades', 'icon': Icons.work_outline},
    {'title': 'OSL / AWOL Report', 'desc': 'Absence tracking and disciplinary registry records', 'icon': Icons.warning_amber_rounded},
    {'title': 'Strength Report', 'desc': 'Stat analysis showing overall unit manpower capacities', 'icon': Icons.trending_up},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        elevation: 0,
        title: const Text(
          'Reports & Analytics',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _reportTypes.length,
        itemBuilder: (context, idx) {
          final report = _reportTypes[idx];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportDetailScreen(reportTitle: report['title']),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF0C5A32).withOpacity(0.12),
                      child: Icon(report['icon'] as IconData, color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32), size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report['title'] ?? '',
                            style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            report['desc'] ?? '',
                            style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: textThemeColor.withOpacity(0.3), size: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReportDetailScreen extends StatefulWidget {
  final String reportTitle;

  const ReportDetailScreen({super.key, required this.reportTitle});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  late MockDataManager _manager;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _manager = MockDataManager();
  }

  void _exportReport(String format) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        double progress = 0.0;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            // Emulate compiling progression
            Timer.periodic(const Duration(milliseconds: 250), (timer) {
              if (!mounted) {
                timer.cancel();
                return;
              }
              setStateDialog(() {
                progress += 0.12;
                if (progress >= 1.0) {
                  progress = 1.0;
                  timer.cancel();
                  Navigator.pop(context); // Close dialog
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Color(0xFF00FF66)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Successfully exported ${widget.reportTitle} as $format format.',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: const Color(0xFF042011),
                    ),
                  );
                }
              });
            });

            final isDark = Theme.of(context).brightness == Brightness.dark;
            final loaderColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF042011) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(format == 'PDF' ? Icons.picture_as_pdf : Icons.grid_on_outlined, color: loaderColor, size: 40),
                    const SizedBox(height: 16),
                    Text(
                      'COMPILING ${widget.reportTitle.toUpperCase()}',
                      style: TextStyle(color: loaderColor, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fetching records, generating metrics matrices...',
                      style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: progress,
                      color: loaderColor,
                      backgroundColor: loaderColor.withOpacity(0.15),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    // Filter relevant personnel to show in sample preview table
    final personnel = _manager.personnel;
    List<Map<String, dynamic>> filteredList = [];
    if (widget.reportTitle.contains('Leave')) {
      filteredList = personnel.where((p) => p['status'] == 'Leave').toList();
    } else if (widget.reportTitle.contains('CMH')) {
      filteredList = personnel.where((p) => p['status'] == 'CMH').toList();
    } else if (widget.reportTitle.contains('Attachment')) {
      filteredList = personnel.where((p) => p['status'] == 'Attachments').toList();
    } else if (widget.reportTitle.contains('OSL')) {
      filteredList = personnel.where((p) => p['status'] == 'OSL / AWOL' || p['status'] == 'Prisoner').toList();
    } else {
      // Default sample subset
      filteredList = personnel.sublist(0, 10);
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: Text(widget.reportTitle, style: const TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Export actions row
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.white),
                    label: const Text('EXPORT PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _exportReport('PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.table_chart, size: 16, color: Colors.white),
                    label: const Text('EXPORT EXCEL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _exportReport('EXCEL'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // MOCK ANALYTICS DATA CHART
            _buildSectionTitle('METRIC ANALYSIS GRAPH', accentColor),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
              child: Column(
                children: [
                  Text(
                    'Manpower Battery Allocations',
                    style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  // Render a simple horizontal bar chart
                  _buildChartRow('Papa Battery (P Bty)', 0.65, const Color(0xFF90A4AE), textThemeColor),
                  const SizedBox(height: 12),
                  _buildChartRow('Quebec Battery (Q Bty)', 0.42, const Color(0xFFFFB74D), textThemeColor),
                  const SizedBox(height: 12),
                  _buildChartRow('Romeo Battery (R Bty)', 0.78, const Color(0xFF81C784), textThemeColor),
                  const SizedBox(height: 12),
                  _buildChartRow('Headquarter Bty (HQ)', 0.31, const Color(0xFFE57373), textThemeColor),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // PREVIEW TABLE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('PREVIEW DATA RECORDS', accentColor),
                Text(
                  '${filteredList.length} Records Found',
                  style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(isDark ? const Color(0xFF0A2214) : const Color(0xFFE2EFE9)),
                    columns: [
                      DataColumn(label: Text('Army No', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Rank & Name', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Battery', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Status State', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold))),
                    ],
                    rows: filteredList.map((p) {
                      return DataRow(
                        cells: [
                          DataCell(Text(p['armyNo'] ?? '', style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold))),
                          DataCell(Text('${p['rank']} ${p['name']}', style: TextStyle(color: textThemeColor))),
                          DataCell(Text(p['battery'] ?? '', style: TextStyle(color: textThemeColor))),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p['status'] == 'Present' ? Colors.green.withOpacity(0.12) : Colors.orange.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                p['status'] ?? 'Present',
                                style: TextStyle(
                                  color: p['status'] == 'Present' ? const Color(0xFF0E7A43) : const Color(0xFFB36200),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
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

  Widget _buildChartRow(String label, double ratio, Color barColor, Color textColor) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              FractionallySizedBox(
                widthFactor: ratio,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: [
                      BoxShadow(color: barColor.withOpacity(0.3), blurRadius: 4, spreadRadius: 1),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(ratio * 100).toInt()}%',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ],
    );
  }
}
