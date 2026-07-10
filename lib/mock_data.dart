import 'dart:math' as math;
import 'package:flutter/material.dart';

class MockDataManager extends ChangeNotifier {
  // Singleton Pattern
  static final MockDataManager _instance = MockDataManager._internal();
  factory MockDataManager() => _instance;
  MockDataManager._internal() {
    _initializeData();
  }

  // Session state variables for Role-Based Access Control (RBAC)
  String _currentUser = 'user';
  String _currentUserRole = 'View-Only'; // 'Administrator', 'Data Entry', 'View-Only'

  String get currentUser => _currentUser;
  String get currentUserRole => _currentUserRole;

  bool get isAdmin => _currentUserRole == 'Administrator';
  bool get isDataEntry => _currentUserRole == 'Data Entry' || _currentUserRole == 'Administrator';
  bool get isViewOnly => _currentUserRole == 'View-Only';

  void login(String username, String role) {
    _currentUser = username;
    _currentUserRole = role;
    notifyListeners();
  }

  void logout() {
    _currentUser = '';
    _currentUserRole = 'View-Only';
    notifyListeners();
  }

  // Master lists
  final List<Map<String, dynamic>> personnel = [];
  final List<Map<String, dynamic>> groups = [];
  final List<Map<String, dynamic>> auditLogs = [];
  final List<Map<String, dynamic>> notifications = [];

  // Options lists according to specifications
  static const List<String> trades = [
    'Gnr: Gunner',
    'Svy: Surveyor',
    'TA: Technical Assistant',
    'OCU: Operator Communication Unit',
    'DMT: Driver Mechanical Transport',
    'DSV: Driver Special Vehicle',
    'S/W: Sanitary Work',
    'Ck: Cook',
    'Clk: Clerk',
    'Civ: Civilian',
    'LAD: Light Aid Detachment',
    'NCB: Non Combatant Batman'
  ];

  static const List<String> classes = ['Pb: Punjabi', 'Sdh: Sindhi', 'Ptn: Pathan', 'Bl: Balochi'];

  static const List<String> ranks = [
    // Offrs
    'Lt Col: Lieutenant Colonel',
    'Maj: Major',
    'Capt: Captain',
    'Lt: Lieutenant',
    '2/Lt: Second Lieutenant',
    // JCOs
    'SM: Subedar Major',
    'Sub: Subedar',
    'N/Sub: Naib Subedar',
    // Soldiers
    'Hav: Havildar',
    'Lhav: Lance Havildar',
    'Nk: Naik',
    'Lnk: Lance Naik',
    'Sep: Sepoy'
  ];

  static const List<String> batteries = [
    'P Bty: Papa Battery',
    'Q Bty: Quebec Battery',
    'R Bty: Romeo Battery',
    'HQ Bty: Headquarter Battery'
  ];

  static const List<String> statuses = [
    'Present',
    'CMH',
    'Leave',
    'Attachments',
    'Regt Employees (Fixed)',
    'Regt Employees (Temp)',
    'Regiment Police (RP)',
    'DIDO',
    'Players',
    'Assault Course',
    'Training',
    'Attend Lecture',
    'Working Parties',
    'OSL / AWOL',
    'Prisoner'
  ];

  void _initializeData() {
    // Generate Mock Personnel
    final List<String> firstNames = ['Muhammad', 'Ahmad', 'Bilal', 'Tariq', 'Usman', 'Ali', 'Zubair', 'Hamza', 'Sajid', 'Waseem', 'Faisal', 'Kamran', 'Adnan', 'Noman', 'Rizwan'];
    final List<String> lastNames = ['Khan', 'Mahmood', 'Ahmed', 'Ali', 'Tariq', 'Shah', 'Butt', 'Raza', 'Malik', 'Abbasi', 'Chaudhry', 'Lodhi', 'Siddiqui', 'Rehman', 'Javed'];
    
    final math.Random rand = math.Random(101); // Stable seed

    for (int i = 1; i <= 150; i++) {
      final String armyNo = 'AR-${10000 + rand.nextInt(90000)}';
      
      // Get display rank and full name
      final String fullRankStr = ranks[rand.nextInt(ranks.length)];
      final String rankDisplay = fullRankStr.split(':')[0]; // e.g. "Sep"
      
      final String firstName = firstNames[rand.nextInt(firstNames.length)];
      final String lastName = lastNames[rand.nextInt(lastNames.length)];
      final String name = '$firstName $lastName';
      final String initials = '${firstName[0]}${lastName[0]}';
      
      final String fullBtyStr = batteries[rand.nextInt(batteries.length)];
      final String btyDisplay = fullBtyStr.split(':')[0]; // e.g. "P Bty"
      
      final String s = statuses[rand.nextInt(statuses.length)];
      
      final String fullClassStr = classes[rand.nextInt(classes.length)];
      final String classDisplay = fullClassStr.split(':')[0]; // e.g. "Pb"
      
      final String fullTradeStr = trades[rand.nextInt(trades.length)];
      final String tradeDisplay = fullTradeStr.split(':')[0]; // e.g. "Gnr"
      
      final String phone = '+92 300 ${1000000 + rand.nextInt(9000000)}';
      final String med = rand.nextDouble() > 0.85 ? 'BEE' : 'AYE';

      personnel.add({
        'armyNo': armyNo,
        'name': name,
        'rank': rankDisplay,
        'battery': btyDisplay,
        'status': s,
        'class': classDisplay,
        'trade': tradeDisplay,
        'initials': initials,
        'phone': phone,
        'medical': med,
        'remarks': 'Assigned to duty state: $s',
        'statusHistory': [
          {'date': '2026-07-01', 'status': 'Present', 'remarks': 'Initial deployment'},
          {'date': '2026-07-05', 'status': s, 'remarks': 'Status shifted to $s'}
        ]
      });
    }

    // Generate Mock Groups
    groups.addAll([
      {
        'id': 'g1',
        'name': 'PMA Visit Team',
        'type': 'Travel',
        'headArmyNo': personnel[0]['armyNo'], // Set a head
        'headName': '${personnel[0]['rank']} ${personnel[0]['name']}',
        'location': 'Kakul Abbottabad',
        'startDate': '2026-07-08',
        'endDate': '2026-07-15',
        'members': [personnel[0]['armyNo'], personnel[1]['armyNo'], personnel[2]['armyNo'], personnel[3]['armyNo']],
        'status': 'Active',
        'remarks': 'Annual liaison inspection trip',
      },
      {
        'id': 'g2',
        'name': 'Assault Course Prep A',
        'type': 'Training',
        'headArmyNo': personnel[10]['armyNo'],
        'headName': '${personnel[10]['rank']} ${personnel[10]['name']}',
        'location': 'Training Area Sector 4',
        'startDate': '2026-07-09',
        'endDate': '2026-07-12',
        'members': [personnel[10]['armyNo'], personnel[11]['armyNo'], personnel[12]['armyNo']],
        'status': 'Active',
        'remarks': 'Physical fitness standard test prep',
      },
      {
        'id': 'g3',
        'name': 'Kitchen Working Party',
        'type': 'Working Party',
        'headArmyNo': personnel[25]['armyNo'],
        'headName': '${personnel[25]['rank']} ${personnel[25]['name']}',
        'location': 'Mess Hall Cookhouse',
        'startDate': '2026-07-09',
        'endDate': '2026-07-10',
        'members': [personnel[25]['armyNo'], personnel[26]['armyNo'], personnel[27]['armyNo'], personnel[28]['armyNo']],
        'status': 'Active',
        'remarks': 'Support for guest officers dinner',
      }
    ]);

    // Initial Audit Logs
    auditLogs.addAll([
      {'time': '04:20 PM', 'date': '2026-07-09', 'user': 'Admin', 'action': 'System initial sync completed successfully.'},
      {'time': '12:05 PM', 'date': '2026-07-09', 'user': 'User-2', 'action': 'Created Group: PMA Visit Team'},
      {'time': '10:15 AM', 'date': '2026-07-09', 'user': 'Admin', 'action': 'Moved Maj. Muhammad Khan to status: Leave'}
    ]);

    // Initial Notifications
    notifications.addAll([
      {'message': 'PMA Visit Team group successfully registered.', 'time': '12:05 PM', 'read': false},
      {'message': 'Alert: Assault Course Prep A is due for return in 3 days.', 'time': '11:30 AM', 'read': false},
      {'message': 'Personnel status change: Maj. Muhammad Khan moved to Leave.', 'time': '10:15 AM', 'read': true}
    ]);
  }

  // Add personnel
  void addPersonnel(Map<String, dynamic> record) {
    personnel.insert(0, record);
    logAction('Admin', 'Added Personnel: ${record['rank']} ${record['name']} (${record['armyNo']})');
    addNotification('New Personnel profile created: ${record['rank']} ${record['name']}');
    notifyListeners();
  }

  // Edit personnel
  void editPersonnel(String armyNo, Map<String, dynamic> updatedData) {
    final index = personnel.indexWhere((p) => p['armyNo'] == armyNo);
    if (index != -1) {
      personnel[index] = {
        ...personnel[index],
        ...updatedData,
      };
      logAction('Admin', 'Updated Personnel Profile: ${personnel[index]['rank']} ${personnel[index]['name']}');
      notifyListeners();
    }
  }

  // Delete personnel
  void deletePersonnel(String armyNo) {
    final index = personnel.indexWhere((p) => p['armyNo'] == armyNo);
    if (index != -1) {
      final p = personnel[index];
      personnel.removeAt(index);
      logAction('Admin', 'Deleted Personnel: ${p['rank']} ${p['name']} (${p['armyNo']})');
      addNotification('Personnel deleted from records: ${p['rank']} ${p['name']}');
      notifyListeners();
    }
  }

  // Update status and record in history
  void updatePersonnelStatus(String armyNo, String newStatus, String remarks) {
    final index = personnel.indexWhere((p) => p['armyNo'] == armyNo);
    if (index != -1) {
      final oldStatus = personnel[index]['status'];
      personnel[index]['status'] = newStatus;
      personnel[index]['remarks'] = remarks;
      
      // Add to status history
      final history = List<Map<String, dynamic>>.from(personnel[index]['statusHistory'] ?? []);
      history.insert(0, {
        'date': DateTime.now().toString().substring(0, 10),
        'status': newStatus,
        'remarks': remarks.isEmpty ? 'Status updated to $newStatus' : remarks,
      });
      personnel[index]['statusHistory'] = history;

      logAction('Admin', 'Moved ${personnel[index]['rank']} ${personnel[index]['name']} from $oldStatus to $newStatus');
      addNotification('${personnel[index]['rank']} ${personnel[index]['name']} moved from $oldStatus to $newStatus');
      
      // Cascade to groups: If this person is a group head, change status of all group members
      for (var group in groups) {
        if (group['headArmyNo'] == armyNo) {
          cascadeGroupStatus(group['id'], newStatus, remarks);
        }
      }

      notifyListeners();
    }
  }

  // Group Cascading status updates
  void cascadeGroupStatus(String groupId, String newStatus, String remarks) {
    final groupIndex = groups.indexWhere((g) => g['id'] == groupId);
    if (groupIndex != -1) {
      final group = groups[groupIndex];
      final memberNos = List<String>.from(group['members'] ?? []);
      
      for (var armyNo in memberNos) {
        final pIndex = personnel.indexWhere((p) => p['armyNo'] == armyNo);
        if (pIndex != -1 && personnel[pIndex]['status'] != newStatus) {
          personnel[pIndex]['status'] = newStatus;
          personnel[pIndex]['remarks'] = 'Cascaded update from Group Head (${group['name']})';
          
          final history = List<Map<String, dynamic>>.from(personnel[pIndex]['statusHistory'] ?? []);
          history.insert(0, {
            'date': DateTime.now().toString().substring(0, 10),
            'status': newStatus,
            'remarks': 'Cascaded update from Group Head (${group['name']})',
          });
          personnel[pIndex]['statusHistory'] = history;
        }
      }
      
      logAction('System', 'Cascaded status update to ${memberNos.length} members of group: ${group['name']}');
      addNotification('Cascaded status change applied to all members of group: ${group['name']}');
    }
  }

  // Create group
  void addGroup(Map<String, dynamic> group) {
    groups.insert(0, group);
    logAction('Admin', 'Created Group: ${group['name']}');
    addNotification('New Group Registered: ${group['name']}');
    notifyListeners();
  }

  // Edit group
  void editGroup(String groupId, Map<String, dynamic> updatedData) {
    final index = groups.indexWhere((g) => g['id'] == groupId);
    if (index != -1) {
      groups[index] = {
        ...groups[index],
        ...updatedData,
      };
      logAction('Admin', 'Updated Group: ${groups[index]['name']}');
      notifyListeners();
    }
  }

  // Delete group
  void deleteGroup(String groupId) {
    final index = groups.indexWhere((g) => g['id'] == groupId);
    if (index != -1) {
      final g = groups[index];
      groups.removeAt(index);
      logAction('Admin', 'Deleted Group: ${g['name']}');
      addNotification('Group deleted: ${g['name']}');
      notifyListeners();
    }
  }

  // Logging and Notifications helpers
  void logAction(String user, String action) {
    final timeStr = _getCurrentTimeFormatted();
    final dateStr = DateTime.now().toString().substring(0, 10);
    auditLogs.insert(0, {
      'time': timeStr,
      'date': dateStr,
      'user': user,
      'action': action,
    });
    if (auditLogs.length > 100) auditLogs.removeLast();
  }

  void addNotification(String message) {
    final timeStr = _getCurrentTimeFormatted();
    notifications.insert(0, {
      'message': message,
      'time': timeStr,
      'read': false,
    });
    if (notifications.length > 50) notifications.removeLast();
  }

  void markAllNotificationsRead() {
    for (var n in notifications) {
      n['read'] = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    notifications.clear();
    notifyListeners();
  }

  String _getCurrentTimeFormatted() {
    final now = DateTime.now();
    int hour = now.hour;
    final isPm = hour >= 12;
    if (hour > 12) hour -= 12;
    if (hour == 0) hour = 12;
    final minuteStr = now.minute.toString().padLeft(2, '0');
    final amPm = isPm ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minuteStr $amPm';
  }

  // Stats calculation functions
  Map<String, int> getSummaryCounts() {
    int present = 0;
    int leave = 0;
    int away = 0; // Everything else
    
    for (var p in personnel) {
      if (p['status'] == 'Present') {
        present++;
      } else if (p['status'] == 'Leave') {
        leave++;
      } else {
        away++;
      }
    }
    
    return {
      'total': personnel.length,
      'present': present,
      'leave': leave,
      'away': away,
    };
  }

  Map<String, int> getStatusCounts() {
    final counts = <String, int>{};
    for (var s in statuses) {
      counts[s] = 0;
    }
    for (var p in personnel) {
      final s = p['status'] as String;
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, int> getBatteryCounts() {
    final counts = {'P Bty': 0, 'Q Bty': 0, 'R Bty': 0, 'HQ Bty': 0};
    for (var p in personnel) {
      final b = p['battery'] as String;
      if (counts.containsKey(b)) {
        counts[b] = counts[b]! + 1;
      }
    }
    return counts;
  }

  Map<String, int> getRankCounts() {
    final counts = <String, int>{};
    for (var p in personnel) {
      final r = p['rank'] as String;
      counts[r] = (counts[r] ?? 0) + 1;
    }
    return counts;
  }
}
