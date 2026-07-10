import 'package:flutter/material.dart';
import 'mock_data.dart';

class CreateEditGroupScreen extends StatefulWidget {
  final Map<String, dynamic>? group; // If null, we are in Create mode

  const CreateEditGroupScreen({super.key, this.group});

  @override
  State<CreateEditGroupScreen> createState() => _CreateEditGroupScreenState();
}

class _CreateEditGroupScreenState extends State<CreateEditGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _remarksController = TextEditingController();
  final _searchMemberController = TextEditingController();

  String _selectedType = 'Travel';
  String? _selectedHeadNo;
  String _selectedHeadName = '';
  
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  
  final List<String> _selectedMemberNos = [];
  String _memberSearchQuery = '';

  bool get isEditMode => widget.group != null;
  late List<Map<String, dynamic>> _personnelList;

  @override
  void initState() {
    super.initState();
    _personnelList = MockDataManager().personnel;

    if (isEditMode) {
      final g = widget.group!;
      _nameController.text = g['name'] ?? '';
      _locationController.text = g['location'] ?? '';
      _remarksController.text = g['remarks'] ?? '';
      _selectedType = g['type'] ?? 'Travel';
      _selectedHeadNo = g['headArmyNo'];
      _selectedHeadName = g['headName'] ?? '';
      _startDate = DateTime.parse(g['startDate'] ?? DateTime.now().toString());
      _endDate = DateTime.parse(g['endDate'] ?? DateTime.now().add(const Duration(days: 7)).toString());
      _selectedMemberNos.addAll(List<String>.from(g['members'] ?? []));
    } else {
      // Default leader as first person
      if (_personnelList.isNotEmpty) {
        _selectedHeadNo = _personnelList[0]['armyNo'];
        _selectedHeadName = '${_personnelList[0]['rank']} ${_personnelList[0]['name']}';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _remarksController.dispose();
    _searchMemberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0C5A32),
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _saveGroup() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedHeadNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Group Head'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final data = {
      'id': isEditMode ? widget.group!['id'] : 'g_${DateTime.now().millisecondsSinceEpoch}',
      'name': _nameController.text.trim(),
      'type': _selectedType,
      'headArmyNo': _selectedHeadNo,
      'headName': _selectedHeadName,
      'location': _locationController.text.trim(),
      'startDate': _startDate.toString().substring(0, 10),
      'endDate': _endDate.toString().substring(0, 10),
      'members': _selectedMemberNos,
      'status': 'Active',
      'remarks': _remarksController.text.trim(),
    };

    final manager = MockDataManager();

    if (isEditMode) {
      manager.editGroup(widget.group!['id'], data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Group "${data['name']}" updated successfully.'),
          backgroundColor: const Color(0xFF0C5A32),
        ),
      );
    } else {
      manager.addGroup(data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Group "${data['name']}" registered successfully.'),
          backgroundColor: const Color(0xFF0C5A32),
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final appBarBg = isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final inputBg = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03);

    // Filtered personnel list for members search
    final filteredMembersSearch = _personnelList.where((p) {
      final name = p['name'].toString().toLowerCase();
      final armyNo = p['armyNo'].toString().toLowerCase();
      return name.contains(_memberSearchQuery.toLowerCase()) || armyNo.contains(_memberSearchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        title: Text(
          isEditMode ? 'Edit Movement Group' : 'Register Movement Group',
          style: const TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Details Card
              _buildSectionTitle('GROUP METADATA', accentColor),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('GROUP NAME', textThemeColor),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: textThemeColor),
                      decoration: _buildInputDecoration('e.g. PMA Visit Team', inputBg, cardBorder, textThemeColor),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Group name is required' : null,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('MOVEMENT TYPE', textThemeColor),
                              const SizedBox(height: 6),
                              _buildCustomDropdown(
                                value: _selectedType,
                                items: ['Travel', 'Training', 'Sports', 'Working Party'],
                                onChanged: (val) => setState(() => _selectedType = val!),
                                isDark: isDark,
                                textColor: textThemeColor,
                                border: cardBorder,
                                inputBg: inputBg,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('DESTINATION / LOCATION', textThemeColor),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _locationController,
                                style: TextStyle(color: textThemeColor),
                                decoration: _buildInputDecoration('e.g. MCJ Sarai Alamgir', inputBg, cardBorder, textThemeColor),
                                validator: (val) => val == null || val.trim().isEmpty ? 'Destination location is required' : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Date range picker row
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: _buildDateTile('DEPARTURE DATE', _startDate, textThemeColor, cardBorder, inputBg),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: _buildDateTile('EXPECTED RETURN', _endDate, textThemeColor, cardBorder, inputBg),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Group Head selection
              _buildSectionTitle('GROUP HEAD COMMANDER', accentColor),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('SELECT COMMANDING LEADER', textThemeColor),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cardBorder, width: 1.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedHeadNo,
                          isExpanded: true,
                          dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                          style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                          onChanged: (val) {
                            if (val != null) {
                              final p = _personnelList.firstWhere((p) => p['armyNo'] == val);
                              setState(() {
                                _selectedHeadNo = val;
                                _selectedHeadName = '${p['rank']} ${p['name']}';
                              });
                            }
                          },
                          items: _personnelList.map((p) {
                            return DropdownMenuItem<String>(
                              value: p['armyNo'],
                              child: Text('${p['rank']} ${p['name']} (${p['armyNo']})'),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Group Members selection
              _buildSectionTitle('GROUP MEMBERS ASSIGNMENT', accentColor),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: cardBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Horizontal scroll of selected members avatars
                    Text(
                      'SELECTED MEMBERS (${_selectedMemberNos.length})',
                      style: TextStyle(color: textThemeColor.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (_selectedMemberNos.isEmpty)
                      Text('No members selected yet.', style: TextStyle(color: textThemeColor.withOpacity(0.4), fontSize: 12))
                    else
                      SizedBox(
                        height: 48,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedMemberNos.length,
                          itemBuilder: (context, idx) {
                            final armyNo = _selectedMemberNos[idx];
                            final pIdx = _personnelList.indexWhere((p) => p['armyNo'] == armyNo);
                            final initials = pIdx != -1 ? _personnelList[pIdx]['initials'] : 'P';
                            
                            return Padding(
                              padding: const EdgeInsets.only(right: 6.0),
                              child: Tooltip(
                                message: pIdx != -1 ? '${_personnelList[pIdx]['rank']} ${_personnelList[pIdx]['name']}' : armyNo,
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: const Color(0xFF0C5A32),
                                      child: Text(
                                        initials,
                                        style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _selectedMemberNos.remove(armyNo);
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(1),
                                          decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                          child: const Icon(Icons.close, color: Colors.white, size: 8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 18),
                    _buildFieldLabel('SEARCH & ADD TEAM MEMBERS', textThemeColor),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _searchMemberController,
                      style: TextStyle(color: textThemeColor),
                      onChanged: (val) {
                        setState(() {
                          _memberSearchQuery = val.trim();
                        });
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search, size: 18),
                        hintText: 'Search personnel name/reg number...',
                        hintStyle: TextStyle(color: textThemeColor.withOpacity(0.35), fontSize: 13),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: cardBorder)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Search Results List
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cardBorder),
                      ),
                      child: ListView.builder(
                        itemCount: filteredMembersSearch.length,
                        itemBuilder: (context, idx) {
                          final person = filteredMembersSearch[idx];
                          final armyNo = person['armyNo'];
                          final isAdded = _selectedMemberNos.contains(armyNo);

                          return CheckboxListTile(
                            dense: true,
                            title: Text(
                              '${person['rank']} ${person['name']}',
                              style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            subtitle: Text(
                              'No: $armyNo · Bty: ${person['battery']}',
                              style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11),
                            ),
                            activeColor: const Color(0xFF0C5A32),
                            value: isAdded,
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  if (!isAdded) _selectedMemberNos.add(armyNo);
                                } else {
                                  _selectedMemberNos.remove(armyNo);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Remarks Details
              _buildSectionTitle('ADDITIONAL NOTES / INSTRUCTIONS', accentColor),
              const SizedBox(height: 8),
              TextFormField(
                controller: _remarksController,
                maxLines: 3,
                style: TextStyle(color: textThemeColor),
                decoration: _buildInputDecoration('Enter notes, routing details, transit parameters, etc.', inputBg, cardBorder, textThemeColor),
              ),
              const SizedBox(height: 35),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C5A32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                  onPressed: _saveGroup,
                  child: Text(
                    isEditMode ? 'UPDATE GROUP PARAMETERS' : 'CREATE MOVEMENT GROUP',
                    style: const TextStyle(
                      color: Color(0xFFFFF0B3),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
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

  Widget _buildFieldLabel(String label, Color color) {
    return Text(
      label,
      style: TextStyle(color: color.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8),
    );
  }

  InputDecoration _buildInputDecoration(String hint, Color bg, Color border, Color textColor) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: textColor.withOpacity(0.35), fontSize: 13),
      filled: true,
      fillColor: bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border.withOpacity(0.8), width: 1.5),
      ),
    );
  }

  Widget _buildCustomDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required bool isDark,
    required Color textColor,
    required Color border,
    required Color inputBg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime date, Color textColor, Color border, Color inputBg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 12, color: textColor.withOpacity(0.5)),
              const SizedBox(width: 8),
              Text(
                date.toString().substring(0, 10),
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
