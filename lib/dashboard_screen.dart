import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Import to reuse TopographicPainter
import 'personnel_list_screen.dart';
import 'mock_data.dart';

class DashboardScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const DashboardScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  // Strength Statistics
  final int totalHeld = 500;
  
  // Real-time animation variables
  late AnimationController _updateController;
  late AnimationController _pulseController; // Controller for pulsing realtime dot
  
  double _oldPresent = 350.0;
  double _oldLeave = 90.0;
  double _oldAway = 60.0;
  
  double _currentPresent = 350.0;
  double _currentLeave = 90.0;
  double _currentAway = 60.0;
  
  double _targetPresent = 352.0;
  double _targetLeave = 88.0;
  double _targetAway = 60.0;

  Timer? _realtimeTimer;
  final math.Random _random = math.Random();
  
  int _selectedTab = 0;

  // State to simulate User Role preview (Administrator vs View-Only)
  bool get _isAdmin => MockDataManager().isAdmin;
  bool get _isDataEntry => MockDataManager().isDataEntry;

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildActiveSessionBanner(BuildContext context) {
    final isDark = widget.isDarkMode;
    final manager = MockDataManager();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: isDark ? const Color(0xFF0C5A32).withOpacity(0.12) : const Color(0xFFE2EFE9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32),
              ),
              const SizedBox(width: 8),
              Text(
                'ACTIVE SESSION:',
                style: TextStyle(
                  color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0C5A32).withOpacity(0.3) : const Color(0xFF0C5A32).withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${manager.currentUser} (${manager.currentUserRole})'.toUpperCase(),
              style: TextStyle(
                color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                fontWeight: FontWeight.w900,
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessionBadge(bool isDark) {
    final manager = MockDataManager();
    return Row(
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 12,
          color: isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32),
        ),
        const SizedBox(width: 6),
        Text(
          'SESSION: ${manager.currentUser.toUpperCase()} (${manager.currentUserRole})'.toUpperCase(),
          style: TextStyle(
            color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
            fontWeight: FontWeight.w900,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  // Active filter for Employment Dashboard
  String _activeBtyFilter = 'All';

  // Toggle state to preview Groups Summary empty state illustration
  bool _simulateEmptyState = false;

  // Group summary list data
  final List<Map<String, dynamic>> _groups = [
    {'name': 'HQ Battery', 'head': 'Maj. Gen. Ahmad', 'count': 120},
    {'name': 'Alpha Battery', 'head': 'Capt. Bilal Khan', 'count': 150},
    {'name': 'Bravo Battery', 'head': 'Lt. Col. Tariq', 'count': 110},
    {'name': 'Charlie Battery', 'head': 'Maj. Usman', 'count': 80},
    {'name': 'Delta Detachment', 'head': 'Capt. S. Ali', 'count': 40},
  ];

  // Active Dynamic Groups for Dashboard 5
  final List<Map<String, dynamic>> _activeGroups = [
    {
      'name': 'HQ Sports Team',
      'type': 'Sports',
      'head': 'Capt. Bilal Khan',
      'initials': 'BK',
      'members': 15,
      'status': 'Active', // Green theme
      'daysLeft': 5,
    },
    {
      'name': 'Border Patrol 3',
      'type': 'Travel',
      'head': 'Maj. Usman',
      'initials': 'MU',
      'members': 8,
      'status': 'In Transit', // Orange theme
      'daysLeft': 1,
    },
    {
      'name': 'Annual Training Div',
      'type': 'Training',
      'head': 'Lt. Col. Tariq',
      'initials': 'TT',
      'members': 45,
      'status': 'Training', // Blue theme
      'daysLeft': 12,
    },
    {
      'name': 'Infrastructure Repair',
      'type': 'Working Party',
      'head': 'Capt. S. Ali',
      'initials': 'SA',
      'members': 12,
      'status': 'Delayed', // Red theme
      'daysLeft': -2, // Expired 2 days ago
    },
  ];

  @override
  void initState() {
    super.initState();
    MockDataManager().addListener(_updateState);
    
    // Animation controller for smooth transitions when values change
    _updateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _updateController.addListener(() {
      setState(() {
        final t = _updateController.value;
        final easedT = Curves.easeInOutCubic.transform(t);
        
        _currentPresent = _oldPresent + (_targetPresent - _oldPresent) * easedT;
        _currentLeave = _oldLeave + (_targetLeave - _oldLeave) * easedT;
        _currentAway = _oldAway + (_targetAway - _oldAway) * easedT;
      });
    });

    // Pulse animation controller for the Supabase live dot
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Start Simulation of Supabase Realtime updates
    _startRealtimeSimulation();
  }

  void _startRealtimeSimulation() {
    _realtimeTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;

      // Capture old states
      _oldPresent = _currentPresent;
      _oldLeave = _currentLeave;
      _oldAway = _currentAway;

      // Simulate live personnel changes (always summing to totalHeld: 500)
      final int newPresent = 340 + _random.nextInt(25);
      final int newLeave = 75 + _random.nextInt(25);
      final int newAway = totalHeld - newPresent - newLeave;

      _targetPresent = newPresent.toDouble();
      _targetLeave = newLeave.toDouble();
      _targetAway = newAway.toDouble();

      // Reset and run update animation
      _updateController.forward(from: 0.0);
    });
  }

  @override
  void dispose() {
    MockDataManager().removeListener(_updateState);
    _realtimeTimer?.cancel();
    _updateController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  // Simulated PDF Report compilation
  void _exportPDFReport(String reportName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            // Automatically close dialog after 2.5 seconds to simulate rendering
            Timer(const Duration(milliseconds: 2500), () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Color(0xFF00FF66)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$reportName saved to Downloads folder successfully.',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF042011),
                ),
              );
            });

            final dialogDark = widget.isDarkMode;
            final overlayBg = dialogDark ? const Color(0xFF042011) : Colors.white;
            final textColor = dialogDark ? Colors.white : const Color(0xFF042011);
            final loaderColor = dialogDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

            return Dialog(
              backgroundColor: overlayBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: loaderColor.withOpacity(0.1),
                      ),
                      child: Icon(Icons.picture_as_pdf, color: loaderColor, size: 24),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'COMPILING REPORT',
                      style: TextStyle(
                        color: loaderColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Formatting report data for output...',
                      style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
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

  // Slide up bottom sheet showing PDF / Excel export options
  void _showExportOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isDark = widget.isDarkMode;
        final textColor = isDark ? Colors.white : const Color(0xFF042011);
        final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
        
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EXPORT OPTIONS',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 28),
                  title: Text('Export as PDF Report', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Generates formatted, high-contrast print-ready document', style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11)),
                  onTap: () {
                    Navigator.pop(context);
                    _exportPDFReport('Employment Summary PDF report');
                  },
                ),
                Divider(color: textColor.withOpacity(0.1)),
                ListTile(
                  leading: const Icon(Icons.table_chart, color: Colors.green, size: 28),
                  title: Text('Export as Excel Spreadsheet', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Downloads raw tabular spreadsheet file compatible with Excel', style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11)),
                  onTap: () {
                    Navigator.pop(context);
                    _exportPDFReport('Employment Summary Excel spreadsheet');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Slide up Create Group interactive Modal Sheet
  void _showCreateGroupSheet() {
    final nameController = TextEditingController();
    final headController = TextEditingController();
    final membersController = TextEditingController();
    final daysController = TextEditingController();
    String selectedType = 'Training';
    String selectedStatus = 'Active';

    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            final isDark = widget.isDarkMode;
            final textColor = isDark ? Colors.white : const Color(0xFF042011);
            final inputBg = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.03);
            final inputBorderColor = isDark ? const Color(0xFF0C5A32) : const Color(0xFF0C5A32).withOpacity(0.2);
            final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CREATE NEW ACTIVE GROUP',
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: 1.2,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: textColor.withOpacity(0.6)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Group Name Field
                    Text('Group Name', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'e.g. Desert Recon Patrol',
                        hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: accentColor)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Dropdowns: Type & Status
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Group Type', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: inputBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: inputBorderColor),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedType,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setStateSheet(() {
                                          selectedType = val;
                                        });
                                      }
                                    },
                                    items: ['Travel', 'Training', 'Sports', 'Working Party'].map((t) {
                                      return DropdownMenuItem(value: t, child: Text(t));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Initial Status', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: inputBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: inputBorderColor),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedStatus,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setStateSheet(() {
                                          selectedStatus = val;
                                        });
                                      }
                                    },
                                    items: ['Active', 'In Transit', 'Training', 'Delayed'].map((s) {
                                      return DropdownMenuItem(value: s, child: Text(s));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Commander Name
                    Text('Commander / Head', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: headController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'e.g. Maj. General S. Khan',
                        hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: accentColor)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Row: Member Count & Return Days
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Members Count', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: membersController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 12',
                                  hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Days to Return', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: daysController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: 'e.g. 5',
                                  hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C5A32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          if (nameController.text.trim().isEmpty || headController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill out Group Name and Commander fields.'), backgroundColor: Colors.red),
                            );
                            return;
                          }
                          
                          final count = int.tryParse(membersController.text) ?? 10;
                          final days = int.tryParse(daysController.text) ?? 3;
                          final nameWords = headController.text.trim().split(' ');
                          String initials = 'GP';
                          if (nameWords.isNotEmpty) {
                            final lastWord = nameWords.last;
                            initials = lastWord.substring(0, math.min(2, lastWord.length)).toUpperCase();
                          }

                          // Insert to dynamic list
                          setState(() {
                            _activeGroups.insert(0, {
                              'name': nameController.text.trim(),
                              'type': selectedType,
                              'head': headController.text.trim(),
                              'initials': initials,
                              'members': count,
                              'status': selectedStatus,
                              'daysLeft': days,
                            });
                          });

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Group "${nameController.text.trim()}" created successfully.'),
                              backgroundColor: const Color(0xFF0C5A32),
                            ),
                          );
                        },
                        child: const Text(
                          'ADD ACTIVE GROUP',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Slide up Group Details Overlay Sheet
  void _showGroupDetailSheet(Map<String, dynamic> group) {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isDark = widget.isDarkMode;
        final textColor = isDark ? Colors.white : const Color(0xFF042011);
        final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
        final dividerColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : Colors.black.withOpacity(0.06);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GROUP DETAIL',
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 1.5,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: textColor.withOpacity(0.6), size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  group['name'] as String,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Type: ${group['type']}',
                  style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Divider(color: dividerColor),
                const SizedBox(height: 12),

                _buildDetailRow('Group Commander / Head', group['head'] as String, isDark),
                const SizedBox(height: 10),
                _buildDetailRow('Assigned Strength', '${group['members']} Members', isDark),
                const SizedBox(height: 10),
                _buildDetailRow('Current Tracking Status', group['status'] as String, isDark),
                const SizedBox(height: 10),
                _buildDetailRow('Days Until Return', group['daysLeft'] >= 0 ? '${group['daysLeft']} days remaining' : 'Expired (${(group['daysLeft'] as int).abs()} days ago)', isDark),
                
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('MANAGE GROUP ASSIGNMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: BorderSide(color: accentColor.withOpacity(0.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Opening personnel assignments manager for ${group['name']}...'), backgroundColor: const Color(0xFF0C5A32)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String key, String val, bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF042011);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(key, style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 12, fontWeight: FontWeight.w500)),
        Text(val, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    // Theme-specific colors
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final appBarBg = isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32);
    final activeBarBg = isDark ? const Color(0xFF00FF66).withOpacity(0.08) : const Color(0xFF0C5A32).withOpacity(0.05);
    final activeTextColor = isDark ? const Color(0xFF00FF66) : const Color(0xFF0C5A32);
    final sectionTitleColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    
    // KPI Card Themes
    final kpiTotalBg = isDark ? const Color(0xFF1E2822) : Colors.white;
    final kpiTotalBorder = isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08);
    final kpiTotalText = isDark ? Colors.white : const Color(0xFF2C3E50);
    
    final kpiPresentBg = isDark ? const Color(0xFF0B2A1A) : const Color(0xFFE8F8F0);
    final kpiPresentBorder = isDark ? const Color(0xFF00FF66).withOpacity(0.25) : const Color(0xFF00FF66).withOpacity(0.4);
    final kpiPresentText = isDark ? const Color(0xFF00FF66) : const Color(0xFF0E7A43);
    
    final kpiLeaveBg = isDark ? const Color(0xFF2A1C0E) : const Color(0xFFFFF4E8);
    final kpiLeaveBorder = isDark ? const Color(0xFFFF9800).withOpacity(0.25) : const Color(0xFFFF9800).withOpacity(0.4);
    final kpiLeaveText = isDark ? const Color(0xFFFF9800) : const Color(0xFFB36200);
    
    final kpiAwayBg = isDark ? const Color(0xFF0E1E2A) : const Color(0xFFE8F4FD);
    final kpiAwayBorder = isDark ? const Color(0xFF2196F3).withOpacity(0.25) : const Color(0xFF2196F3).withOpacity(0.4);
    final kpiAwayText = isDark ? const Color(0xFF2196F3) : const Color(0xFF0D6FB8);

    // Donut Section Themes
    final donutBoxBg = isDark ? const Color(0xFF042011).withOpacity(0.5) : Colors.white;
    final donutBoxBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.3) : const Color(0xFF0C5A32).withOpacity(0.15);
    final donutCenterValColor = isDark ? Colors.white : const Color(0xFF042011);
    final donutCenterLabelColor = isDark ? Colors.white.withOpacity(0.5) : Colors.black.withOpacity(0.5);
    final legendLabelColor = isDark ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6);
    final legendValColor = isDark ? Colors.white : Colors.black;

    // Table Themes
    final tableBoxBg = isDark ? const Color(0xFF042011).withOpacity(0.3) : Colors.white;
    final tableBoxBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.15);
    final tableHeaderBg = isDark ? const Color(0xFF042011) : const Color(0xFFE2EFE9);
    final tableHeaderTextColor = isDark ? Colors.white.withOpacity(0.6) : const Color(0xFF0C5A32).withOpacity(0.85);
    final tableRowTextColor = isDark ? Colors.white : const Color(0xFF042011);
    final tableRowSubColor = isDark ? Colors.white.withOpacity(0.7) : Colors.black.withOpacity(0.6);
    final tableDividerColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : Colors.black.withOpacity(0.06);

    // Nav Bar Themes
    final navBg = isDark ? const Color(0xFF042011) : Colors.white;
    final navBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.35) : const Color(0xFF0C5A32).withOpacity(0.18);

    // Dynamic Title and actions in App Bar
    String titleText = 'CMMS';
    if (_selectedTab == 1) titleText = 'Rank Summary';
    if (_selectedTab == 2) titleText = 'Battery Summary';
    if (_selectedTab == 3) titleText = 'Employment Summary';
    if (_selectedTab == 4) titleText = 'Groups Summary';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        title: _selectedTab == 0
            ? Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFF0B3).withOpacity(0.6),
                        width: 1.0,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/army_crest.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.shield, color: Color(0xFFFFF0B3), size: 18);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    titleText,
                    style: const TextStyle(
                      color: Color(0xFFFFF0B3),
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              )
            : Text(
                titleText,
                style: const TextStyle(
                  color: Color(0xFFFFF0B3),
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 1.2,
                ),
              ),
        actions: [
          // Dynamic Export PDF Action (Shown under Rank/Battery summaries for admin)
          if ((_selectedTab == 1 || _selectedTab == 2) && _isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16, color: Color(0xFFFFF0B3)),
                label: const Text(
                  'EXPORT PDF',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Color(0xFFFFF0B3),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.08),
                  shadowColor: Colors.transparent,
                  side: BorderSide(color: const Color(0xFFFFF0B3).withOpacity(0.5), width: 1.0),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  _exportPDFReport(_selectedTab == 1 ? 'Rank Summary PDF report' : 'Battery Summary PDF report');
                },
              ),
            ),

          // Dynamic Export options bottom sheet (Employment tab index 3)
          if (_selectedTab == 3 && _isAdmin)
            IconButton(
              icon: const Icon(Icons.download, color: Colors.white, size: 24),
              onPressed: _showExportOptionsSheet,
              tooltip: 'Export Options',
            ),

          // Dynamic Create Group action (Groups tab index 4)
          if (_selectedTab == 4 && _isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_box_outlined, size: 16, color: Color(0xFFFFF0B3)),
                label: const Text(
                  'CREATE GROUP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: Color(0xFFFFF0B3),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.08),
                  side: BorderSide(color: const Color(0xFFFFF0B3).withOpacity(0.5), width: 1.0),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _showCreateGroupSheet,
              ),
            ),
          
          if (_selectedTab == 0)
            // Notification Bell (overall tab only)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_outlined, color: Colors.white, size: 26),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tapped Notifications (Supabase Channel Active)'),
                        backgroundColor: Color(0xFF0C5A32),
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 11,
                  top: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.red, blurRadius: 4, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          // Personnel List Button
          IconButton(
            icon: const Icon(
              Icons.people_outline,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PersonnelListScreen(
                    isDarkMode: widget.isDarkMode,
                    onToggleTheme: widget.onToggleTheme,
                  ),
                ),
              );
            },
            tooltip: 'Personnel Master List',
          ),
          
          // Theme Toggle Button
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: Colors.white,
              size: 22,
            ),
            onPressed: widget.onToggleTheme,
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Dynamic Topographic lines background
          Positioned.fill(
            child: CustomPaint(
              painter: TopographicPainter(
                animationValue: 0.1,
              ),
            ),
          ),

          // Main content switcher
          Column(
            children: [
              // Top pill tab switcher for dashboards
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                height: 48,
                decoration: BoxDecoration(
                  color: navBg.withOpacity(isDark ? 0.6 : 0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: navBorder,
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildTopTabItem(0, 'Overall', isDark),
                    _buildTopTabItem(1, 'Rank', isDark),
                    _buildTopTabItem(2, 'Battery', isDark),
                    _buildTopTabItem(3, 'Employment', isDark),
                    _buildTopTabItem(4, 'Groups', isDark),
                  ],
                ),
              ),
              Expanded(
                child: _buildActiveView(isDark, activeBarBg, activeTextColor, sectionTitleColor, kpiTotalBg, kpiTotalBorder, kpiTotalText, kpiPresentBg, kpiPresentBorder, kpiPresentText, kpiLeaveBg, kpiLeaveBorder, kpiLeaveText, kpiAwayBg, kpiAwayBorder, kpiAwayText, donutBoxBg, donutBoxBorder, donutCenterValColor, donutCenterLabelColor, legendLabelColor, legendValColor, tableBoxBg, tableBoxBorder, tableHeaderBg, tableHeaderTextColor, tableRowTextColor, tableRowSubColor, tableDividerColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Active view switcher based on _selectedTab
  Widget _buildActiveView(
    bool isDark,
    Color activeBarBg,
    Color activeTextColor,
    Color sectionTitleColor,
    Color kpiTotalBg,
    Color kpiTotalBorder,
    Color kpiTotalText,
    Color kpiPresentBg,
    Color kpiPresentBorder,
    Color kpiPresentText,
    Color kpiLeaveBg,
    Color kpiLeaveBorder,
    Color kpiLeaveText,
    Color kpiAwayBg,
    Color kpiAwayBorder,
    Color kpiAwayText,
    Color donutBoxBg,
    Color donutBoxBorder,
    Color donutCenterValColor,
    Color donutCenterLabelColor,
    Color legendLabelColor,
    Color legendValColor,
    Color tableBoxBg,
    Color tableBoxBorder,
    Color tableHeaderBg,
    Color tableHeaderTextColor,
    Color tableRowTextColor,
    Color tableRowSubColor,
    Color tableDividerColor,
  ) {
    switch (_selectedTab) {
      case 0:
        return _buildOverallDashboardView(
          isDark: isDark,
          activeBarBg: activeBarBg,
          activeTextColor: activeTextColor,
          sectionTitleColor: sectionTitleColor,
          kpiTotalBg: kpiTotalBg,
          kpiTotalBorder: kpiTotalBorder,
          kpiTotalText: kpiTotalText,
          kpiPresentBg: kpiPresentBg,
          kpiPresentBorder: kpiPresentBorder,
          kpiPresentText: kpiPresentText,
          kpiLeaveBg: kpiLeaveBg,
          kpiLeaveBorder: kpiLeaveBorder,
          kpiLeaveText: kpiLeaveText,
          kpiAwayBg: kpiAwayBg,
          kpiAwayBorder: kpiAwayBorder,
          kpiAwayText: kpiAwayText,
          donutBoxBg: donutBoxBg,
          donutBoxBorder: donutBoxBorder,
          donutCenterValColor: donutCenterValColor,
          donutCenterLabelColor: donutCenterLabelColor,
          legendLabelColor: legendLabelColor,
          legendValColor: legendValColor,
          tableBoxBg: tableBoxBg,
          tableBoxBorder: tableBoxBorder,
          tableHeaderBg: tableHeaderBg,
          tableHeaderTextColor: tableHeaderTextColor,
          tableRowTextColor: tableRowTextColor,
          tableRowSubColor: tableRowSubColor,
          tableDividerColor: tableDividerColor,
        );
      case 1:
        return _buildRankSummaryView(isDark);
      case 2:
        return _buildBatterySummaryView(isDark);
      case 3:
        return _buildEmploymentSummaryView(isDark);
      case 4:
        return _buildGroupsSummaryView(isDark);
      default:
        return Center(
          child: Text(
            'Layout Coming Soon',
            style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 16),
          ),
        );
    }
  }

  // overall dashboard view content
  Widget _buildOverallDashboardView({
    required bool isDark,
    required Color activeBarBg,
    required Color activeTextColor,
    required Color sectionTitleColor,
    required Color kpiTotalBg,
    required Color kpiTotalBorder,
    required Color kpiTotalText,
    required Color kpiPresentBg,
    required Color kpiPresentBorder,
    required Color kpiPresentText,
    required Color kpiLeaveBg,
    required Color kpiLeaveBorder,
    required Color kpiLeaveText,
    required Color kpiAwayBg,
    required Color kpiAwayBorder,
    required Color kpiAwayText,
    required Color donutBoxBg,
    required Color donutBoxBorder,
    required Color donutCenterValColor,
    required Color donutCenterLabelColor,
    required Color legendLabelColor,
    required Color legendValColor,
    required Color tableBoxBg,
    required Color tableBoxBorder,
    required Color tableHeaderBg,
    required Color tableHeaderTextColor,
    required Color tableRowTextColor,
    required Color tableRowSubColor,
    required Color tableDividerColor,
  }) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          color: activeBarBg,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _pulseController,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: activeTextColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: activeTextColor.withOpacity(0.8),
                        blurRadius: 4,
                        spreadRadius: 1.5,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'LIVE: SUPABASE REALTIME SUBSCRIPTION ACTIVE',
                style: TextStyle(
                  color: activeTextColor,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              _updateController.forward(from: 1.0);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _buildKPICard(
                        title: 'TOTAL HELD',
                        value: totalHeld.toString(),
                        icon: Icons.lock_outline,
                        color: kpiTotalBg,
                        borderColor: kpiTotalBorder,
                        valueColor: kpiTotalText,
                      ),
                      _buildKPICard(
                        title: 'PRESENT',
                        value: _currentPresent.round().toString(),
                        icon: Icons.check_circle_outline,
                        color: kpiPresentBg,
                        borderColor: kpiPresentBorder,
                        valueColor: kpiPresentText,
                      ),
                      _buildKPICard(
                        title: 'LEAVE',
                        value: _currentLeave.round().toString(),
                        icon: Icons.flight_takeoff_outlined,
                        color: kpiLeaveBg,
                        borderColor: kpiLeaveBorder,
                        valueColor: kpiLeaveText,
                      ),
                      _buildKPICard(
                        title: 'AWAY',
                        value: _currentAway.round().toString(),
                        icon: Icons.directions_walk_outlined,
                        color: kpiAwayBg,
                        borderColor: kpiAwayBorder,
                        valueColor: kpiAwayText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: donutBoxBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: donutBoxBorder, width: 1.0),
                      boxShadow: isDark
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'STATUS DISTRIBUTION',
                          style: TextStyle(
                            color: sectionTitleColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            SizedBox(
                              width: 140,
                              height: 140,
                              child: CustomPaint(
                                painter: DonutChartPainter(
                                  present: _currentPresent,
                                  leave: _currentLeave,
                                  away: _currentAway,
                                  total: totalHeld.toDouble(),
                                  isDarkMode: isDark,
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        totalHeld.toString(),
                                        style: TextStyle(
                                          color: donutCenterValColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 22,
                                        ),
                                      ),
                                      Text(
                                        'TOTAL',
                                        style: TextStyle(
                                          color: donutCenterLabelColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLegendItem(
                                  color: const Color(0xFF00FF66),
                                  label: 'Present',
                                  value: '${((_currentPresent / totalHeld) * 100).round()}%',
                                  labelColor: legendLabelColor,
                                  valColor: legendValColor,
                                ),
                                const SizedBox(height: 12),
                                _buildLegendItem(
                                  color: const Color(0xFFFF9800),
                                  label: 'Leave',
                                  value: '${((_currentLeave / totalHeld) * 100).round()}%',
                                  labelColor: legendLabelColor,
                                  valColor: legendValColor,
                                ),
                                const SizedBox(height: 12),
                                _buildLegendItem(
                                  color: const Color(0xFF2196F3),
                                  label: 'Away',
                                  value: '${((_currentAway / totalHeld) * 100).round()}%',
                                  labelColor: legendLabelColor,
                                  valColor: legendValColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'GROUP SUMMARY',
                    style: TextStyle(
                      color: sectionTitleColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: tableBoxBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tableBoxBorder, width: 1.0),
                      boxShadow: isDark
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: tableHeaderBg,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Group / Unit',
                                  style: TextStyle(
                                    color: tableHeaderTextColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Text(
                                  'Commander / Head',
                                  style: TextStyle(
                                    color: tableHeaderTextColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Strength',
                                    style: TextStyle(
                                      color: tableHeaderTextColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _groups.length,
                          separatorBuilder: (context, index) => Divider(
                            color: tableDividerColor,
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final group = _groups[index];
                            return InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Opening detailed dashboard for: ${group['name']}'),
                                    backgroundColor: const Color(0xFF0C5A32),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        group['name'],
                                        style: TextStyle(
                                          color: tableRowTextColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        group['head'],
                                        style: TextStyle(
                                          color: tableRowSubColor,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: activeTextColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: activeTextColor.withOpacity(0.2),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Text(
                                            group['count'].toString(),
                                            style: TextStyle(
                                              color: activeTextColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // SCREEN 4: RANK SUMMARY VIEW
  Widget _buildRankSummaryView(bool isDark) {
    // Theme Colors
    final surfaceColor = isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white;
    final borderColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final titleBarBg = isDark ? const Color(0xFF042011) : const Color(0xFFE2EFE9);
    final headerBg = isDark ? const Color(0xFF03190D) : const Color(0xFFF1F7F4);
    
    final titleTextColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtextColor = isDark ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6);
    final dividerColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : Colors.black.withOpacity(0.06);

    // Section highlighting colors
    final sectionSubtotalBg = isDark ? const Color(0xFF0A2214) : const Color(0xFFEAF5EF);
    final grandTotalBg = isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32);
    final grandTotalBorder = isDark ? const Color(0xFFD4AF37).withOpacity(0.5) : const Color(0xFFB58A1B).withOpacity(0.6);

    return Column(
      children: [
        // 1. Role switcher at top
        _buildActiveSessionBanner(context),

        // 2. Rank Summary Grid
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              children: [
                // SECTION A: OFFICERS DISTRIBUTION
                _buildProfessionalSectionCard(
                  title: 'OFFICERS DISTRIBUTION',
                  icon: Icons.military_tech,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  titleBarBg: titleBarBg,
                  titleTextColor: titleTextColor,
                  headerBg: headerBg,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  rows: [
                    _buildRankTableRow('Lt Col', 4, 3, 1, 0, false, isDark, textThemeColor),
                    _buildRankTableRow('Maj', 8, 7, 0, 1, true, isDark, textThemeColor),
                    _buildRankTableRow('Capt', 12, 10, 1, 1, false, isDark, textThemeColor),
                    _buildRankTableRow('Lt', 6, 5, 1, 0, true, isDark, textThemeColor),
                    _buildRankTableRow('2/Lt', 4, 4, 0, 0, false, isDark, textThemeColor),
                  ],
                  subtotal: _buildSubtotalTableRow('Officers Subtotal', 34, 29, 3, 2, sectionSubtotalBg, textThemeColor),
                ),
                const SizedBox(height: 20),

                // SECTION B: JCOs DISTRIBUTION
                _buildProfessionalSectionCard(
                  title: 'JCOs DISTRIBUTION',
                  icon: Icons.shield_outlined,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  titleBarBg: titleBarBg,
                  titleTextColor: titleTextColor,
                  headerBg: headerBg,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  rows: [
                    _buildRankTableRow('SM', 2, 2, 0, 0, false, isDark, textThemeColor),
                    _buildRankTableRow('Sub', 6, 5, 1, 0, true, isDark, textThemeColor),
                    _buildRankTableRow('N/Sub', 10, 8, 1, 1, false, isDark, textThemeColor),
                  ],
                  subtotal: _buildSubtotalTableRow('JCOs Subtotal', 18, 15, 2, 1, sectionSubtotalBg, textThemeColor),
                ),
                const SizedBox(height: 20),

                // SECTION C: SOLDIERS DISTRIBUTION
                _buildProfessionalSectionCard(
                  title: 'SOLDIERS DISTRIBUTION',
                  icon: Icons.groups_outlined,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  titleBarBg: titleBarBg,
                  titleTextColor: titleTextColor,
                  headerBg: headerBg,
                  isDark: isDark,
                  dividerColor: dividerColor,
                  rows: [
                    _buildRankTableRow('Hav', 48, 42, 4, 2, false, isDark, textThemeColor),
                    _buildRankTableRow('L/Hav', 32, 28, 2, 2, true, isDark, textThemeColor),
                    _buildRankTableRow('Nk', 60, 50, 6, 4, false, isDark, textThemeColor),
                    _buildRankTableRow('L/Nk', 80, 70, 6, 4, true, isDark, textThemeColor),
                    _buildRankTableRow('Sep', 228, 196, 20, 12, false, isDark, textThemeColor),
                  ],
                  subtotal: _buildSubtotalTableRow('Soldiers Subtotal', 448, 386, 38, 24, sectionSubtotalBg, textThemeColor),
                ),
                const SizedBox(height: 24),

                // Pinned Grand Total Block
                Container(
                  decoration: BoxDecoration(
                    color: grandTotalBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: grandTotalBorder, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? const Color(0xFFFFD700) : const Color(0xFF0C5A32)).withOpacity(isDark ? 0.08 : 0.04),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Row(
                          children: [
                            Icon(Icons.summarize, color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFFFFF0B3), size: 20),
                            const SizedBox(width: 10),
                            const Text(
                              'GRAND TOTAL',
                              style: TextStyle(
                                color: Color(0xFFFFF0B3),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildGrandTotalBadge('500', Colors.white, isDark),
                      _buildGrandTotalBadge('430', const Color(0xFF00FF66), isDark),
                      _buildGrandTotalBadge('43', const Color(0xFFFF9800), isDark),
                      _buildGrandTotalBadge('27', const Color(0xFF2196F3), isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 90),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // SCREEN 5: BATTERY SUMMARY VIEW
  Widget _buildBatterySummaryView(bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white;
    final borderColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtextColor = isDark ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6);
    
    // Battery Strengths (Sums exactly to Total: 500)
    final List<Map<String, dynamic>> batteryData = [
      {
        'name': 'P Bty',
        'themeColor': const Color(0xFF7F8C8D), // Gray
        'total': 110,
        'present': 90,
        'leave': 12,
        'away': 8,
      },
      {
        'name': 'Q Bty',
        'themeColor': const Color(0xFFFF9800), // Orange
        'total': 130,
        'present': 110,
        'leave': 12,
        'away': 8,
      },
      {
        'name': 'R Bty',
        'themeColor': const Color(0xFF00FF66), // Green
        'total': 140,
        'present': 120,
        'leave': 12,
        'away': 8,
      },
      {
        'name': 'HQ Bty',
        'themeColor': const Color(0xFFE74C3C), // Red
        'total': 120,
        'present': 110,
        'leave': 7,
        'away': 3,
      },
    ];

    return Column(
      children: [
        // Role toggle bar
        _buildActiveSessionBanner(context),

        // Battery Content Scroll View
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Grid of 4 Battery Cards
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    final bty = batteryData[index];
                    final btyColor = bty['themeColor'] as Color;

                    return Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: btyColor.withOpacity(0.35), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: btyColor.withOpacity(isDark ? 0.05 : 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                bty['name'],
                                style: TextStyle(
                                  color: btyColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Icon(Icons.battery_std, color: btyColor.withOpacity(0.6), size: 16),
                            ],
                          ),
                          Text(
                            'Total: ${bty['total']}',
                            style: TextStyle(
                              color: textThemeColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildBtySubstat(bty['present'].toString(), 'Pres', const Color(0xFF0E7A43)),
                              _buildBtySubstat(bty['leave'].toString(), 'Lve', const Color(0xFFB36200)),
                              _buildBtySubstat(bty['away'].toString(), 'Away', const Color(0xFF0D6FB8)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Bar Chart Comparing Total Battery Strength
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 1.0),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL STRENGTH COMPARISON',
                        style: TextStyle(
                          color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 180,
                        child: Stack(
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildGridLine('150', isDark),
                                _buildGridLine('100', isDark),
                                _buildGridLine('50', isDark),
                                _buildGridLine('0', isDark),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 36.0, right: 12.0, bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: batteryData.map((bty) {
                                  final btyColor = bty['themeColor'] as Color;
                                  final int total = bty['total'] as int;
                                  final double percentage = total / 150.0;

                                  return Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        total.toString(),
                                        style: TextStyle(
                                          color: textThemeColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        width: 24,
                                        height: 130 * percentage,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              btyColor,
                                              btyColor.withOpacity(0.5),
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                          borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(6),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        bty['name'] as String,
                                        style: TextStyle(
                                          color: subtextColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 90),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // SCREEN 6: EMPLOYMENT SUMMARY VIEW
  Widget _buildEmploymentSummaryView(bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white;
    final borderColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtextColor = isDark ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6);
    
    final List<Map<String, dynamic>> employments = [
      {'name': 'Tea Bar', 'p': 3, 'q': 2, 'r': 4, 'hq': 1},
      {'name': 'Driver', 'p': 15, 'q': 12, 'r': 18, 'hq': 10},
      {'name': 'Carpenter', 'p': 2, 'q': 1, 'r': 3, 'hq': 0},
      {'name': 'Gardener', 'p': 4, 'q': 3, 'r': 5, 'hq': 2},
      {'name': 'Welder', 'p': 3, 'q': 2, 'r': 2, 'hq': 1},
      {'name': 'Cameraman', 'p': 1, 'q': 1, 'r': 1, 'hq': 1},
      {'name': 'Purchaser', 'p': 2, 'q': 2, 'r': 3, 'hq': 1},
      {'name': 'Nursing Asst', 'p': 5, 'q': 4, 'r': 6, 'hq': 3},
      {'name': 'Storeman', 'p': 8, 'q': 6, 'r': 10, 'hq': 4},
      {'name': 'RP Duties', 'p': 12, 'q': 10, 'r': 15, 'hq': 8},
      {'name': 'DIDO', 'p': 4, 'q': 3, 'r': 4, 'hq': 2},
    ];

    final List<Map<String, dynamic>> filteredList = employments.where((emp) {
      if (_activeBtyFilter == 'All') return true;
      if (_activeBtyFilter == 'P Bty') return (emp['p'] as int) > 0;
      if (_activeBtyFilter == 'Q Bty') return (emp['q'] as int) > 0;
      if (_activeBtyFilter == 'R Bty') return (emp['r'] as int) > 0;
      if (_activeBtyFilter == 'HQ Bty') return (emp['hq'] as int) > 0;
      return true;
    }).toList();

    final List<String> btyFilters = ['All', 'P Bty', 'Q Bty', 'R Bty', 'HQ Bty'];

    return Column(
      children: [
        _buildActiveSessionBanner(context),

        // Battery Filter Chips
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: btyFilters.map((filter) {
                final isSelected = _activeBtyFilter == filter;
                
                Color chipSelectedColor = const Color(0xFF0C5A32);
                if (filter == 'P Bty') chipSelectedColor = const Color(0xFF7F8C8D);
                if (filter == 'Q Bty') chipSelectedColor = const Color(0xFFFF9800);
                if (filter == 'R Bty') chipSelectedColor = const Color(0xFF00FF66);
                if (filter == 'HQ Bty') chipSelectedColor = const Color(0xFFE74C3C);

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() {
                        _activeBtyFilter = filter;
                      });
                    },
                    selectedColor: chipSelectedColor.withOpacity(0.2),
                    checkmarkColor: chipSelectedColor,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? chipSelectedColor
                          : textThemeColor.withOpacity(0.7),
                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.normal,
                      fontSize: 12,
                    ),
                    backgroundColor: isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white,
                    side: BorderSide(
                      color: isSelected 
                          ? chipSelectedColor.withOpacity(0.5) 
                          : borderColor,
                      width: 1.0,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Scrollable List of Employments
        Expanded(
          child: filteredList.isEmpty
              ? Center(
                  child: Text(
                    'No duties active in this battery.',
                    style: TextStyle(color: subtextColor, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 90.0, top: 4.0),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final emp = filteredList[index];
                    final int p = emp['p'] as int;
                    final int q = emp['q'] as int;
                    final int r = emp['r'] as int;
                    final int hq = emp['hq'] as int;
                    final int total = p + q + r + hq;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor, width: 1.0),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              emp['name'] as String,
                              style: TextStyle(
                                color: textThemeColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildDutyBreakdownPill('P', p, const Color(0xFF7F8C8D), isDark),
                                _buildDutyBreakdownPill('Q', q, const Color(0xFFFF9800), isDark),
                                _buildDutyBreakdownPill('R', r, const Color(0xFF00FF66), isDark),
                                _buildDutyBreakdownPill('HQ', hq, const Color(0xFFE74C3C), isDark),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFFFFF0B3).withOpacity(0.08) : const Color(0xFF0C5A32).withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isDark ? const Color(0xFFFFF0B3).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.15),
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  'T: $total',
                                  style: TextStyle(
                                    color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // SCREEN 7: GROUPS SUMMARY VIEW (NEW SCREEN IMPLEMENTATION)
  Widget _buildGroupsSummaryView(bool isDark) {
    // Colors
    final surfaceColor = isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white;
    final borderColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtextColor = isDark ? Colors.white.withOpacity(0.6) : Colors.black.withOpacity(0.6);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    return Column(
      children: [
        // 1. Controller bar (Role Mode + Simulate Empty State Toggle)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          color: isDark ? const Color(0xFF042011).withOpacity(0.2) : const Color(0xFFE2EFE9).withOpacity(0.2),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildActiveSessionBadge(isDark),
                const SizedBox(width: 12),
                Container(width: 1, height: 16, color: subtextColor.withOpacity(0.3)),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text('SIMULATE EMPTY STATE', style: TextStyle(fontSize: 9)),
                  selected: _simulateEmptyState,
                  onSelected: (val) {
                    setState(() {
                      _simulateEmptyState = val;
                    });
                  },
                  selectedColor: Colors.red.withOpacity(0.15),
                  labelStyle: TextStyle(
                    color: _simulateEmptyState ? Colors.redAccent : subtextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Active Group Cards List / Empty State illustration
        Expanded(
          child: _simulateEmptyState || _activeGroups.isEmpty
              ? _buildEmptyGroupsState(isDark)
              : ListView.builder(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 90.0, top: 12.0),
                  itemCount: _activeGroups.length,
                  itemBuilder: (context, index) {
                    final group = _activeGroups[index];
                    final String status = group['status'] as String;
                    final int daysLeft = group['daysLeft'] as int;

                    // Color code cards by status
                    Color statusThemeColor = const Color(0xFF00FF66); // Default Active
                    if (status == 'In Transit') statusThemeColor = const Color(0xFFFF9800);
                    if (status == 'Training') statusThemeColor = const Color(0xFF2196F3);
                    if (status == 'Delayed') statusThemeColor = const Color(0xFFE74C3C);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: statusThemeColor.withOpacity(0.35),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: statusThemeColor.withOpacity(isDark ? 0.04 : 0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () => _showGroupDetailSheet(group),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header: Group Title + Type Badge
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        group['name'] as String,
                                        style: TextStyle(
                                          color: textThemeColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: accentColor.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: accentColor.withOpacity(0.15), width: 0.8),
                                      ),
                                      child: Text(
                                        group['type'] as String,
                                        style: TextStyle(
                                          color: accentColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Commander Avatar & Name + Member count Badge
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: statusThemeColor.withOpacity(0.15),
                                        border: Border.all(color: statusThemeColor.withOpacity(0.3), width: 1),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        group['initials'] as String,
                                        style: TextStyle(
                                          color: statusThemeColor,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            group['head'] as String,
                                            style: TextStyle(
                                              color: textThemeColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            'Commander',
                                            style: TextStyle(
                                              color: subtextColor,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    
                                    // Members capsule badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.03),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.people, color: subtextColor, size: 12),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${group['members']} Str',
                                            style: TextStyle(
                                              color: textThemeColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                
                                // Footer status indicator + countdown date chip
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Status Capsule
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: statusThemeColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: statusThemeColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            status,
                                            style: TextStyle(
                                              color: statusThemeColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    
                                    // Countdown return chip
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: daysLeft >= 0 
                                            ? (isDark ? const Color(0xFF00FF66).withOpacity(0.08) : const Color(0xFF0E7A43).withOpacity(0.06))
                                            : Colors.red.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            daysLeft >= 0 ? Icons.timer_outlined : Icons.report_problem_outlined,
                                            color: daysLeft >= 0 ? const Color(0xFF00FF66) : Colors.redAccent,
                                            size: 13,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            daysLeft >= 0 
                                                ? '$daysLeft days left' 
                                                : 'Expired (${daysLeft.abs()} days ago)',
                                            style: TextStyle(
                                              color: daysLeft >= 0 
                                                  ? (isDark ? const Color(0xFF00FF66) : const Color(0xFF0E7A43))
                                                  : Colors.redAccent,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Builder for empty active groups state
  Widget _buildEmptyGroupsState(bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF042011);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : const Color(0xFF0C5A32).withOpacity(0.06),
              ),
              child: Icon(
                Icons.group_off_outlined,
                size: 40,
                color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Active Groups Found',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'All units are currently accounted for in battery headquarters. No external travel, training, or sports delegations are active.',
              style: TextStyle(
                color: textColor.withOpacity(0.5),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Builder helper widget for duty breakdown pills
  Widget _buildDutyBreakdownPill(String btyLabel, int count, Color themeColor, bool isDark) {
    if (count == 0) {
      return Text(
        '--',
        style: TextStyle(
          color: isDark ? Colors.white24 : Colors.black26,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: themeColor.withOpacity(0.2), width: 0.8),
      ),
      child: Text(
        '$btyLabel:$count',
        style: TextStyle(
          color: themeColor,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  // Helper widget to construct KPI Cards
  Widget _buildBtySubstat(String count, String label, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: widget.isDarkMode ? Colors.white38 : Colors.black45,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Grid line indicator for bar chart
  Widget _buildGridLine(String value, bool isDark) {
    final gridColor = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.06);
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white30 : Colors.black38,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.right,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 0.8,
            color: gridColor,
          ),
        ),
      ],
    );
  }

  // Builder method to construct section tables wrapped in professional cards
  Widget _buildProfessionalSectionCard({
    required String title,
    required IconData icon,
    required Color surfaceColor,
    required Color borderColor,
    required Color titleBarBg,
    required Color titleTextColor,
    required Color headerBg,
    required bool isDark,
    required Color dividerColor,
    required List<TableRow> rows,
    required TableRow subtotal,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Card Title bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: titleBarBg,
              child: Row(
                children: [
                  Icon(icon, color: titleTextColor, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: TextStyle(
                      color: titleTextColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),

            // Proper Alignment Table
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2.5), // Rank Column
                1: FlexColumnWidth(1.8), // Total Column
                2: FlexColumnWidth(1.8), // Present Column
                3: FlexColumnWidth(1.8), // Leave Column
                4: FlexColumnWidth(1.8), // Away Column
              },
              children: [
                // Table Column Sub-headers
                TableRow(
                  decoration: BoxDecoration(
                    color: headerBg,
                    border: Border(bottom: BorderSide(color: dividerColor, width: 0.8)),
                  ),
                  children: [
                    _buildTableSubheaderCell('RANK', Alignment.centerLeft),
                    _buildTableSubheaderCell('TOTAL', Alignment.centerRight),
                    _buildTableSubheaderCell('PRESENT', Alignment.centerRight),
                    _buildTableSubheaderCell('LEAVE', Alignment.centerRight),
                    _buildTableSubheaderCell('AWAY', Alignment.centerRight),
                  ],
                ),

                // Data Rows
                ...rows,

                // Subtotal Row
                subtotal,
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Builder cell for subheaders
  Widget _buildTableSubheaderCell(String label, Alignment alignment) {
    final isDark = widget.isDarkMode;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      alignment: alignment,
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? Colors.white.withOpacity(0.5) : const Color(0xFF0C5A32).withOpacity(0.65),
          fontWeight: FontWeight.w900,
          fontSize: 9.5,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // TableRow builder for alternating rows
  TableRow _buildRankTableRow(
    String rankName,
    int total,
    int present,
    int leave,
    int away,
    bool isStripe,
    bool isDark,
    Color textColor,
  ) {
    final stripeBg = isDark ? Colors.white.withOpacity(0.015) : const Color(0xFF0C5A32).withOpacity(0.015);
    return TableRow(
      decoration: BoxDecoration(
        color: isStripe ? stripeBg : Colors.transparent,
      ),
      children: [
        // Rank name
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          alignment: Alignment.centerLeft,
          child: Text(
            rankName,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        // Total held count (dark grey bubble)
        _buildTablePillCell(total.toString(), isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.04), textColor),
        // Present count (green bubble)
        _buildTablePillCell(present.toString(), const Color(0xFF00FF66).withOpacity(0.12), const Color(0xFF0E7A43)),
        // Leave count (orange bubble)
        _buildTablePillCell(leave.toString(), const Color(0xFFFF9800).withOpacity(0.12), const Color(0xFFB36200)),
        // Away count (blue bubble)
        _buildTablePillCell(away.toString(), const Color(0xFF2196F3).withOpacity(0.12), const Color(0xFF0D6FB8)),
      ],
    );
  }

  // TableRow builder for Section Subtotal
  TableRow _buildSubtotalTableRow(
    String name,
    int total,
    int present,
    int leave,
    int away,
    Color bgColor,
    Color textColor,
  ) {
    return TableRow(
      decoration: BoxDecoration(
        color: bgColor,
      ),
      children: [
        // Name
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          alignment: Alignment.centerLeft,
          child: Text(
            name,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
        _buildTableValueCell(total.toString(), textColor, isBold: true),
        _buildTableValueCell(present.toString(), const Color(0xFF0E7A43), isBold: true),
        _buildTableValueCell(leave.toString(), const Color(0xFFB36200), isBold: true),
        _buildTableValueCell(away.toString(), const Color(0xFF0D6FB8), isBold: true),
      ],
    );
  }

  // Builder cell helper for subtotal columns (no pill shape, just clean text)
  Widget _buildTableValueCell(String value, Color color, {bool isBold = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      alignment: Alignment.centerRight,
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontWeight: isBold ? FontWeight.w900 : FontWeight.w500,
          fontSize: 12.5,
        ),
      ),
    );
  }

  // Pill builder for cell counts
  Widget _buildTablePillCell(String count, Color badgeBg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          count,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  // Pill builder for grand total columns
  Widget _buildGrandTotalBadge(String count, Color textColor, bool isDark) {
    return Expanded(
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: textColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            count,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // Builder method for Custom Navigation Items
  Widget _buildNavItem(int index, IconData inactiveIcon, IconData activeIcon, String label, bool isDark) {
    final isActive = _selectedTab == index;
    
    // Theme responsive selection colors
    final activeColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final inactiveColor = isDark ? Colors.white.withOpacity(0.4) : const Color(0xFF0C5A32).withOpacity(0.45);
    final indicatorColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFFB58A1B);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Switched to Section tab: $label'),
              backgroundColor: const Color(0xFF0C5A32),
              duration: const Duration(milliseconds: 600),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Micro-interaction animated backing bubble
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              decoration: BoxDecoration(
                color: isActive 
                    ? (isDark ? const Color(0xFFFFF0B3).withOpacity(0.08) : const Color(0xFF0C5A32).withOpacity(0.06))
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isActive ? activeIcon : inactiveIcon,
                color: isActive ? activeColor : inactiveColor,
                size: 22,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : inactiveColor,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 2),
            // Active underdot indicator dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 5 : 0,
              height: isActive ? 5 : 0,
              decoration: BoxDecoration(
                color: indicatorColor,
                shape: BoxShape.circle,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: indicatorColor.withOpacity(0.8),
                          blurRadius: 4,
                          spreadRadius: 1,
                        )
                      ]
                    : [],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopTabItem(int index, String label, bool isDark) {
    final isActive = _selectedTab == index;
    final activeBg = isDark ? const Color(0xFF0C5A32) : const Color(0xFF0C5A32);
    final activeTextColor = const Color(0xFFFFF0B3);
    final inactiveTextColor = isDark ? Colors.white70 : const Color(0xFF0C5A32);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? activeTextColor : inactiveTextColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget to construct KPI Cards
  Widget _buildKPICard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color borderColor,
    required Color valueColor,
  }) {
    final isDark = widget.isDarkMode;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.15 : 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.55) : Colors.black.withOpacity(0.5),
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 1.0,
                ),
              ),
              Icon(icon, color: valueColor.withOpacity(isDark ? 0.7 : 0.8), size: 16),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.w900,
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required String value,
    required Color labelColor,
    required Color valColor,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: labelColor,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// Custom Donut Chart Painter
class DonutChartPainter extends CustomPainter {
  final double present;
  final double leave;
  final double away;
  final double total;
  final bool isDarkMode;

  DonutChartPainter({
    required this.present,
    required this.leave,
    required this.away,
    required this.total,
    required this.isDarkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total == 0) return;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2;
    final strokeWidth = 14.0;

    final Rect rect = Rect.fromCircle(
      center: Offset(centerX, centerY),
      radius: radius - strokeWidth / 2,
    );

    // Sweep calculations
    final double presentSweep = (present / total) * 2 * math.pi;
    final double leaveSweep = (leave / total) * 2 * math.pi;
    final double awaySweep = (away / total) * 2 * math.pi;

    // Paints
    final presentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF00FF66);

    final leavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFF9800);

    final awayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2196F3);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = isDarkMode ? const Color(0xFF03140A).withOpacity(0.5) : const Color(0xFFE2EFE9);

    canvas.drawCircle(Offset(centerX, centerY), radius - strokeWidth / 2, trackPaint);

    double startAngle = -math.pi / 2;

    if (presentSweep > 0.05) {
      canvas.drawArc(rect, startAngle + 0.02, presentSweep - 0.04, false, presentPaint);
    }
    startAngle += presentSweep;

    if (leaveSweep > 0.05) {
      canvas.drawArc(rect, startAngle + 0.02, leaveSweep - 0.04, false, leavePaint);
    }
    startAngle += leaveSweep;

    if (awaySweep > 0.05) {
      canvas.drawArc(rect, startAngle + 0.02, awaySweep - 0.04, false, awayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return oldDelegate.present != present ||
        oldDelegate.leave != leave ||
        oldDelegate.away != away ||
        oldDelegate.total != total ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
