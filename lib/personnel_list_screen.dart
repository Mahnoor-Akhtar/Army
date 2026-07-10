import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Import to reuse TopographicPainter
import 'mock_data.dart';
import 'add_edit_personnel_screen.dart';
import 'personnel_detail_screen.dart';

class PersonnelListScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const PersonnelListScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<PersonnelListScreen> createState() => _PersonnelListScreenState();
}

class _PersonnelListScreenState extends State<PersonnelListScreen> {
  late MockDataManager _manager;
  List<Map<String, dynamic>> _filteredPersonnel = [];
  List<Map<String, dynamic>> _displayedPersonnel = [];

  // Pagination parameters
  int _currentPage = 1;
  static const int _pageSize = 50;
  bool _isLoadingMore = false;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  // Active filters
  String _selectedRank = 'All';
  String _selectedBattery = 'All';
  String _selectedStatus = 'All';
  String _selectedClass = 'All';
  String _selectedTrade = 'All';

  // State to simulate User Role preview (Administrator vs View-Only)
  bool get _isAdmin => _manager.isAdmin;
  bool get _isDataEntry => _manager.isDataEntry;

  void _updateState() {
    if (mounted) {
      _applyFiltersAndSearch();
    }
  }

  @override
  void initState() {
    super.initState();
    _manager = MockDataManager();
    _manager.addListener(_updateState);
    _applyFiltersAndSearch();

    // Listen to scroll actions to load next page (Infinite Scroll simulation)
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        _loadNextPage();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    _manager.removeListener(_updateState);
    super.dispose();
  }

  // Generates 150 structured realistic personnel records
  List<Map<String, dynamic>> _generateMockPersonnel() {
    final List<String> firstNames = ['Muhammad', 'Ahmad', 'Bilal', 'Tariq', 'Usman', 'Ali', 'Zubair', 'Hamza', 'Sajid', 'Waseem', 'Faisal', 'Kamran', 'Adnan', 'Noman', 'Rizwan'];
    final List<String> lastNames = ['Khan', 'Mahmood', 'Ahmed', 'Ali', 'Tariq', 'Shah', 'Butt', 'Raza', 'Malik', 'Abbasi', 'Chaudhry', 'Lodhi', 'Siddiqui', 'Rehman', 'Javed'];
    final List<String> ranks = ['Lt Col', 'Maj', 'Capt', 'Lt', '2/Lt', 'SM', 'Sub', 'N/Sub', 'Hav', 'L/Hav', 'Nk', 'L/Nk', 'Sep'];
    final List<String> batteries = ['P Bty', 'Q Bty', 'R Bty', 'HQ Bty'];
    final List<String> statuses = ['Present', 'Leave', 'Away'];
    final List<String> classes = ['Class A', 'Class B', 'Class C'];
    final List<String> trades = ['Driver', 'Carpenter', 'Gardener', 'Welder', 'Cameraman', 'Purchaser', 'Nursing Asst', 'Storeman', 'RP duties', 'DIDO', 'Gunner'];

    final List<Map<String, dynamic>> list = [];
    final math.Random rand = math.Random(101); // Seed for reproducible consistency

    for (int i = 1; i <= 150; i++) {
      final String armyNo = 'AR-${10000 + rand.nextInt(90000)}';
      final String r = ranks[rand.nextInt(ranks.length)];
      final String firstName = firstNames[rand.nextInt(firstNames.length)];
      final String lastName = lastNames[rand.nextInt(lastNames.length)];
      final String name = '$r $firstName $lastName';
      final String initials = '${firstName[0]}${lastName[0]}';
      final String b = batteries[rand.nextInt(batteries.length)];
      final String s = statuses[rand.nextInt(statuses.length)];
      final String c = classes[rand.nextInt(classes.length)];
      final String t = trades[rand.nextInt(trades.length)];
      final String phone = '+92 300 ${1000000 + rand.nextInt(9000000)}';
      final String med = rand.nextDouble() > 0.85 ? 'BEE' : 'AYE';

      list.add({
        'armyNo': armyNo,
        'name': name,
        'firstName': firstName,
        'lastName': lastName,
        'rank': r,
        'battery': b,
        'status': s,
        'classType': c,
        'trade': t,
        'initials': initials,
        'phone': phone,
        'medical': med,
      });
    }
    return list;
  }

  // Applies active filters and search inputs dynamically
  void _applyFiltersAndSearch() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredPersonnel = _manager.personnel.where((p) {
        // Search text check
        final matchSearch = query.isEmpty ||
            p['name'].toString().toLowerCase().contains(query) ||
            p['armyNo'].toString().toLowerCase().contains(query);

        // Filter chips checks
        final matchRank = _selectedRank == 'All' || p['rank'] == _selectedRank;
        final matchBattery = _selectedBattery == 'All' || p['battery'] == _selectedBattery;
        final matchStatus = _selectedStatus == 'All' || p['status'] == _selectedStatus;
        final matchClass = _selectedClass == 'All' || p['class'] == _selectedClass;
        final matchTrade = _selectedTrade == 'All' || p['trade'] == _selectedTrade;

        return matchSearch && matchRank && matchBattery && matchStatus && matchClass && matchTrade;
      }).toList();

      // Reset pagination on search change
      _currentPage = 1;
      final end = math.min(_pageSize, _filteredPersonnel.length);
      _displayedPersonnel = List.from(_filteredPersonnel.sublist(0, end));
    });
  }

  // Load next 50 personnel records (Pagination simulation)
  void _loadNextPage() {
    if (_isLoadingMore || _displayedPersonnel.length >= _filteredPersonnel.length) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Add 800ms delay to simulate network/Supabase load response
    Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _currentPage++;
        final start = (_currentPage - 1) * _pageSize;
        final end = math.min(_currentPage * _pageSize, _filteredPersonnel.length);
        _displayedPersonnel.addAll(_filteredPersonnel.sublist(start, end));
        _isLoadingMore = false;
      });
    });
  }

  // Debounced search trigger (avoids excessive rebuilds on every stroke)
  void _onSearchChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applyFiltersAndSearch();
    });
  }

  // Dropdown dialog sheets to select filters
  void _showFilterOptions(String title, List<String> options, String selectedValue, ValueChanged<String> onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final isDark = widget.isDarkMode;
        final textColor = isDark ? Colors.white : const Color(0xFF042011);
        final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FILTER BY $title',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final isCurrent = option == selectedValue;

                      return ListTile(
                        title: Text(
                          option,
                          style: TextStyle(
                            color: isCurrent ? accentColor : textColor,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: isCurrent ? Icon(Icons.check, color: accentColor) : null,
                        onTap: () {
                          onSelected(option);
                          Navigator.pop(context);
                          _applyFiltersAndSearch();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Slide up Personnel Profile detailed sheet
  void _showPersonnelProfileSheet(Map<String, dynamic> personnel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final isDark = widget.isDarkMode;
        final textColor = isDark ? Colors.white : const Color(0xFF042011);
        final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
        final dividerColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : Colors.black.withOpacity(0.06);

        // Color badge matching battery theme
        Color btyColor = const Color(0xFF7F8C8D);
        if (personnel['battery'] == 'Q Bty') btyColor = const Color(0xFFFF9800);
        if (personnel['battery'] == 'R Bty') btyColor = const Color(0xFF00FF66);
        if (personnel['battery'] == 'HQ Bty') btyColor = const Color(0xFFE74C3C);

        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Upper drag bar indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: textColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header card details
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: btyColor.withOpacity(0.15),
                          border: Border.all(color: btyColor.withOpacity(0.5), width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          personnel['initials'] as String,
                          style: TextStyle(color: btyColor, fontWeight: FontWeight.w900, fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              personnel['name'] as String,
                              style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Army No: ${personnel['armyNo']}',
                              style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Divider(color: dividerColor),
                  const SizedBox(height: 12),

                  // Key Details list
                  _buildProfileRow('Rank Classification', personnel['rank'] as String, isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Battery Unit', personnel['battery'] as String, isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Regt Employment (Trade)', personnel['trade'] as String, isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Class Type', (personnel['class'] ?? personnel['classType'] ?? 'Class A').toString(), isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Current State Status', personnel['status'] as String, isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Medical Category', personnel['medical'] as String, isDark),
                  const SizedBox(height: 12),
                  _buildProfileRow('Contact Phone', personnel['phone'] as String, isDark),

                  const SizedBox(height: 28),
                  
                  // Interactive Action buttons
                  if (_isDataEntry) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.edit_outlined, size: 16, color: Colors.white),
                            label: const Text('EDIT PROFILE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0C5A32),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddEditPersonnelScreen(personnel: personnel),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.history_edu, size: 16),
                            label: const Text('DUTY RECORDS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: accentColor,
                              side: BorderSide(color: accentColor.withOpacity(0.6)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Loading leave & duty history logs for ${personnel['armyNo']}...'), backgroundColor: const Color(0xFF0C5A32)),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileRow(String label, String value, bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF042011);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: textColor.withOpacity(0.55), fontSize: 12, fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // Slide up Add Personnel Form Modal Sheet
  void _showAddPersonnelSheet() {
    final nameController = TextEditingController();
    final armyNoController = TextEditingController();
    final phoneController = TextEditingController();
    
    String selectedRank = 'Sep';
    String selectedBattery = 'P Bty';
    String selectedStatus = 'Present';
    String selectedClass = 'Class A';
    String selectedTrade = 'Driver';

    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isDarkMode ? const Color(0xFF042011) : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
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
                          'ADD NEW PERSONNEL',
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
                    const SizedBox(height: 12),

                    // Army Number & Full Name
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Army Number', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: armyNoController,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: 'AR-10394',
                                  hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Full Name', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: nameController,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Noor Khan',
                                  hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Rank & Battery Dropdowns
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Rank', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: inputBorderColor)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedRank,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    onChanged: (val) {
                                      if (val != null) setStateSheet(() => selectedRank = val);
                                    },
                                    items: ['Lt Col', 'Maj', 'Capt', 'Lt', '2/Lt', 'SM', 'Sub', 'N/Sub', 'Hav', 'L/Hav', 'Nk', 'L/Nk', 'Sep'].map((t) {
                                      return DropdownMenuItem(value: t, child: Text(t));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Battery', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: inputBorderColor)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedBattery,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    onChanged: (val) {
                                      if (val != null) setStateSheet(() => selectedBattery = val);
                                    },
                                    items: ['P Bty', 'Q Bty', 'R Bty', 'HQ Bty'].map((b) {
                                      return DropdownMenuItem(value: b, child: Text(b));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Trade & Status Dropdowns
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Trade', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: inputBorderColor)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedTrade,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    onChanged: (val) {
                                      if (val != null) setStateSheet(() => selectedTrade = val);
                                    },
                                    items: ['Driver', 'Carpenter', 'Gardener', 'Welder', 'Cameraman', 'Purchaser', 'Nursing Asst', 'Storeman', 'RP duties', 'DIDO', 'Gunner'].map((t) {
                                      return DropdownMenuItem(value: t, child: Text(t));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Status', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: inputBorderColor)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedStatus,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    onChanged: (val) {
                                      if (val != null) setStateSheet(() => selectedStatus = val);
                                    },
                                    items: ['Present', 'Leave', 'Away'].map((s) {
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
                    const SizedBox(height: 12),

                    // Phone & Class Type
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Contact Phone', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: phoneController,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: '+92 300 1234567',
                                  hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                                  filled: true,
                                  fillColor: inputBg,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: inputBorderColor)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Class Type', style: TextStyle(color: textColor.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: inputBorderColor)),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedClass,
                                    isExpanded: true,
                                    dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    onChanged: (val) {
                                      if (val != null) setStateSheet(() => selectedClass = val);
                                    },
                                    items: ['Class A', 'Class B', 'Class C'].map((c) {
                                      return DropdownMenuItem(value: c, child: Text(c));
                                    }).toList(),
                                  ),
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
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C5A32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          if (nameController.text.trim().isEmpty || armyNoController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill out Army Number and Name fields.'), backgroundColor: Colors.red),
                            );
                            return;
                          }

                          final fullName = '$selectedRank ${nameController.text.trim()}';
                          final init = nameController.text.trim().substring(0, math.min(2, nameController.text.trim().length)).toUpperCase();

                          _manager.addPersonnel({
                            'armyNo': armyNoController.text.trim().toUpperCase(),
                            'name': fullName,
                            'firstName': nameController.text.trim(),
                            'lastName': '',
                            'rank': selectedRank,
                            'battery': selectedBattery,
                            'status': selectedStatus,
                            'class': selectedClass,
                            'classType': selectedClass,
                            'trade': selectedTrade,
                            'initials': init.isEmpty ? 'GP' : init,
                            'phone': phoneController.text.trim().isEmpty ? '+92 300 0000000' : phoneController.text.trim(),
                            'medical': 'AYE',
                            'remarks': 'Assigned to duty state: $selectedStatus',
                            'statusHistory': [
                              {
                                'date': DateTime.now().toString().substring(0, 10),
                                'status': selectedStatus,
                                'remarks': 'Initial profile setup'
                              }
                            ]
                          });

                          Navigator.pop(context);
                          _applyFiltersAndSearch();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Personnel $fullName added successfully (Supabase live write simulated).'),
                              backgroundColor: const Color(0xFF0C5A32),
                            ),
                          );
                        },
                        child: const Text('ADD PERSONNEL RECORD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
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

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    // Theme-specific colors
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final appBarBg = isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32);
    final borderCardColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final subtextColor = isDark ? Colors.white.withOpacity(0.55) : Colors.black.withOpacity(0.55);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        title: const Text(
          'Personnel Master List',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          // Theme Toggle
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: Colors.white,
              size: 22,
            ),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background topographic line graphics
          Positioned.fill(
            child: CustomPaint(
              painter: TopographicPainter(
                animationValue: 0.1,
              ),
            ),
          ),

          // Main Search + Filter + Scroll view layout
          Column(
            children: [
              // Preview role controller bar
              // Active Session display bar
              Container(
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
                        '${_manager.currentUser} (${_manager.currentUserRole})'.toUpperCase(),
                        style: TextStyle(
                          color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                          fontWeight: FontWeight.w900,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search Bar block
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF042011).withOpacity(0.5) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderCardColor, width: 1.0),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: TextStyle(color: textThemeColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search by Army Number, Full Name...',
                      hintStyle: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 13),
                      prefixIcon: Icon(Icons.search, color: textThemeColor.withOpacity(0.6), size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),

              // Horizontal scrollable Filter Chips
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildFilterChip('Rank: $_selectedRank', () {
                      _showFilterOptions('RANK', ['All', 'Lt Col', 'Maj', 'Capt', 'Lt', '2/Lt', 'SM', 'Sub', 'N/Sub', 'Hav', 'L/Hav', 'Nk', 'L/Nk', 'Sep'], _selectedRank, (val) => _selectedRank = val);
                    }, _selectedRank != 'All'),
                    _buildFilterChip('Battery: $_selectedBattery', () {
                      _showFilterOptions('BATTERY', ['All', 'P Bty', 'Q Bty', 'R Bty', 'HQ Bty'], _selectedBattery, (val) => _selectedBattery = val);
                    }, _selectedBattery != 'All'),
                    _buildFilterChip('Status: $_selectedStatus', () {
                      _showFilterOptions('STATUS', ['All', 'Present', 'Leave', 'Away'], _selectedStatus, (val) => _selectedStatus = val);
                    }, _selectedStatus != 'All'),
                    _buildFilterChip('Class: $_selectedClass', () {
                      _showFilterOptions('CLASS', ['All', 'Class A', 'Class B', 'Class C'], _selectedClass, (val) => _selectedClass = val);
                    }, _selectedClass != 'All'),
                    _buildFilterChip('Trade: $_selectedTrade', () {
                      _showFilterOptions('TRADE', ['All', 'Driver', 'Carpenter', 'Gardener', 'Welder', 'Cameraman', 'Purchaser', 'Nursing Asst', 'Storeman', 'RP duties', 'DIDO', 'Gunner'], _selectedTrade, (val) => _selectedTrade = val);
                    }, _selectedTrade != 'All'),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Master Scrollable Paginated List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _applyFiltersAndSearch();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Personnel database reloaded from Supabase.'), backgroundColor: Color(0xFF0C5A32)),
                    );
                  },
                  color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                  child: _displayedPersonnel.isEmpty
                      ? Center(
                          child: Text(
                            'No personnel record matches your filters.',
                            style: TextStyle(color: subtextColor, fontSize: 13),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 20.0, top: 4.0),
                          itemCount: _displayedPersonnel.length + (_isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _displayedPersonnel.length) {
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32),
                                    ),
                                  ),
                                ),
                              );
                            }

                            final p = _displayedPersonnel[index];
                            final String status = p['status'] as String;

                            Color statusColor = const Color(0xFF00FF66); // Present
                            if (status == 'Leave') statusColor = const Color(0xFFFF9800);
                            if (status == 'Away') statusColor = const Color(0xFF2196F3);

                            Color btyColor = const Color(0xFF7F8C8D); // P Bty
                            if (p['battery'] == 'Q Bty') btyColor = const Color(0xFFFF9800);
                            if (p['battery'] == 'R Bty') btyColor = const Color(0xFF00FF66);
                            if (p['battery'] == 'HQ Bty') btyColor = const Color(0xFFE74C3C);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              color: isDark ? const Color(0xFF042011).withOpacity(0.4) : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: borderCardColor, width: 1.0),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PersonnelDetailScreen(armyNo: p['armyNo']),
                                    ),
                                  );
                                },
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: btyColor.withOpacity(0.12),
                                    border: Border.all(color: btyColor.withOpacity(0.4), width: 1.0),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    p['initials'] as String,
                                    style: TextStyle(
                                      color: btyColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  p['name'] as String,
                                  style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                subtitle: Row(
                                  children: [
                                    Text(
                                      p['armyNo'] as String,
                                      style: TextStyle(color: subtextColor, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(color: subtextColor.withOpacity(0.5), shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      p['trade'] as String,
                                      style: TextStyle(color: subtextColor, fontSize: 11),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: btyColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: btyColor.withOpacity(0.2), width: 0.8),
                                      ),
                                      child: Text(
                                        p['battery'] as String,
                                        style: TextStyle(color: btyColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(color: statusColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ],
      ),

      // FAB: Add button (shown to admins only)
      floatingActionButton: _isDataEntry
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF0C5A32),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 18),
              label: const Text(
                'ADD',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5, fontSize: 12),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditPersonnelScreen(),
                  ),
                );
              },
            )
          : null,
    );
  }

  // Builder helper widget for filter chips
  Widget _buildFilterChip(String label, VoidCallback onTap, bool isActive) {
    final isDark = widget.isDarkMode;
    final borderCardColor = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.15);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isActive 
                ? accentColor.withOpacity(0.12) 
                : (isDark ? const Color(0xFF042011).withOpacity(0.3) : Colors.white),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? accentColor.withOpacity(0.5) : borderCardColor,
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isActive ? accentColor : textThemeColor.withOpacity(0.7),
                  fontSize: 11.5,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down,
                color: isActive ? accentColor : textThemeColor.withOpacity(0.5),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
