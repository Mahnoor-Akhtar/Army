import 'package:flutter/material.dart';
import 'mock_data.dart';

class AddEditPersonnelScreen extends StatefulWidget {
  final Map<String, dynamic>? personnel; // If null, we are in Add mode

  const AddEditPersonnelScreen({super.key, this.personnel});

  @override
  State<AddEditPersonnelScreen> createState() => _AddEditPersonnelScreenState();
}

class _AddEditPersonnelScreenState extends State<AddEditPersonnelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _armyNoController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _remarksController = TextEditingController();

  String _selectedRank = 'Sep';
  String _selectedBattery = 'P Bty';
  String _selectedStatus = 'Present';
  String _selectedClass = 'Pb';
  String _selectedTrade = 'Gnr';

  bool get isEditMode => widget.personnel != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final p = widget.personnel!;
      _armyNoController.text = p['armyNo'] ?? '';
      _nameController.text = p['name'] ?? '';
      _phoneController.text = p['phone'] ?? '';
      _remarksController.text = p['remarks'] ?? '';
      _selectedRank = p['rank'] ?? 'Sep';
      _selectedBattery = p['battery'] ?? 'P Bty';
      _selectedStatus = p['status'] ?? 'Present';
      _selectedClass = p['class'] ?? 'Pb';
      _selectedTrade = p['trade'] ?? 'Gnr';
    }
  }

  @override
  void dispose() {
    _armyNoController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> data = {
      'armyNo': _armyNoController.text.trim().toUpperCase(),
      'name': _nameController.text.trim(),
      'rank': _selectedRank,
      'battery': _selectedBattery,
      'status': _selectedStatus,
      'class': _selectedClass,
      'trade': _selectedTrade,
      'phone': _phoneController.text.trim().isEmpty ? '+92 300 0000000' : _phoneController.text.trim(),
      'remarks': _remarksController.text.trim(),
      'initials': _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim().substring(0, 1).toUpperCase()
          : 'P',
    };

    final manager = MockDataManager();

    if (isEditMode) {
      manager.editPersonnel(widget.personnel!['armyNo'], data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Personnel "${data['name']}" updated successfully.'),
          backgroundColor: const Color(0xFF0C5A32),
        ),
      );
    } else {
      // Set initial status history for new profile
      data['medical'] = 'AYE';
      data['statusHistory'] = [
        {'date': DateTime.now().toString().substring(0, 10), 'status': _selectedStatus, 'remarks': 'Initial profile setup'}
      ];
      manager.addPersonnel(data);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Personnel "${data['name']}" added successfully.'),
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
    final inputBg = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03);
    final inputBorderColor = isDark ? const Color(0xFF0C5A32) : const Color(0xFF0C5A32).withOpacity(0.2);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        title: Text(
          isEditMode ? 'Edit Personnel Profile' : 'Add New Personnel',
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
              // Info Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFFE2EFE9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: accentColor, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditMode
                            ? 'Modify official records. All modifications are instantly logged to audit trails.'
                            : 'Enter credential identifiers. All fields must follow GHQ classification rules.',
                        style: TextStyle(color: textThemeColor.withOpacity(0.85), fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // Army Number Input
              _buildSectionTitle('ARMY REGISTRATION NUMBER', accentColor),
              const SizedBox(height: 8),
              TextFormField(
                controller: _armyNoController,
                enabled: !isEditMode, // Army No is primary key, cannot edit
                style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold),
                decoration: _buildInputDecoration('e.g. AR-19804', inputBg, inputBorderColor, textThemeColor),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Army Number is required';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Full Name Input
              _buildSectionTitle('FULL NAME', accentColor),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: textThemeColor),
                decoration: _buildInputDecoration('e.g. Muhammad Bilal', inputBg, inputBorderColor, textThemeColor),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Full Name is required';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // Rank & Battery Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('RANK', accentColor),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedRank,
                          items: MockDataManager.ranks.map((r) => r.split(':')[0]).toList(),
                          onChanged: (val) => setState(() => _selectedRank = val!),
                          inputBg: inputBg,
                          border: inputBorderColor,
                          textThemeColor: textThemeColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('BATTERY', accentColor),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedBattery,
                          items: MockDataManager.batteries.map((b) => b.split(':')[0]).toList(),
                          onChanged: (val) => setState(() => _selectedBattery = val!),
                          inputBg: inputBg,
                          border: inputBorderColor,
                          textThemeColor: textThemeColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Trade & Class Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('TRADE', accentColor),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedTrade,
                          items: MockDataManager.trades.map((t) => t.split(':')[0]).toList(),
                          onChanged: (val) => setState(() => _selectedTrade = val!),
                          inputBg: inputBg,
                          border: inputBorderColor,
                          textThemeColor: textThemeColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('CLASS', accentColor),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedClass,
                          items: MockDataManager.classes.map((c) => c.split(':')[0]).toList(),
                          onChanged: (val) => setState(() => _selectedClass = val!),
                          inputBg: inputBg,
                          border: inputBorderColor,
                          textThemeColor: textThemeColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Status & Contact Number Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('STATUS', accentColor),
                        const SizedBox(height: 8),
                        _buildDropdown(
                          value: _selectedStatus,
                          items: MockDataManager.statuses,
                          onChanged: (val) => setState(() => _selectedStatus = val!),
                          inputBg: inputBg,
                          border: inputBorderColor,
                          textThemeColor: textThemeColor,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('CONTACT PHONE', accentColor),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: textThemeColor),
                          decoration: _buildInputDecoration('+92 300 1234567', inputBg, inputBorderColor, textThemeColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Remarks Input
              _buildSectionTitle('REMARKS / OBSERVATIONS', accentColor),
              const SizedBox(height: 8),
              TextFormField(
                controller: _remarksController,
                maxLines: 3,
                style: TextStyle(color: textThemeColor),
                decoration: _buildInputDecoration('Enter notes, duty details, or leave extensions...', inputBg, inputBorderColor, textThemeColor),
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
                    elevation: 4,
                  ),
                  onPressed: _saveForm,
                  child: Text(
                    isEditMode ? 'UPDATE REGISTER PROFILE' : 'REGISTER PERSONNEL RECORD',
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

  InputDecoration _buildInputDecoration(String hint, Color bg, Color border, Color textColor) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: textColor.withOpacity(0.35), fontSize: 14),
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

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required Color inputBg,
    required Color border,
    required Color textThemeColor,
    required bool isDark,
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
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
          style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
      ),
    );
  }
}
