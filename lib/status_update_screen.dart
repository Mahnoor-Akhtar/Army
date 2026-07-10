import 'package:flutter/material.dart';
import 'mock_data.dart';

class StatusUpdateScreen extends StatefulWidget {
  final String armyNo;

  const StatusUpdateScreen({super.key, required this.armyNo});

  @override
  State<StatusUpdateScreen> createState() => _StatusUpdateScreenState();
}

class _StatusUpdateScreenState extends State<StatusUpdateScreen> {
  final _remarksController = TextEditingController();
  String _selectedStatus = 'Present';

  // State sub-parameters
  String _selectedCMH = 'CMH Rawalpindi';
  String _selectedAttachment = 'PMA';
  String _selectedTraining = 'OCMC';
  String _selectedWorkingParty = 'Security';
  String _selectedRegtEmp = 'Driver';
  
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    final p = MockDataManager().personnel.firstWhere((p) => p['armyNo'] == widget.armyNo);
    _selectedStatus = p['status'] ?? 'Present';
  }

  @override
  void dispose() {
    _remarksController.dispose();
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

  void _submitStatusUpdate() {
    // Generate context-rich remarks
    String fullRemarks = _remarksController.text.trim();
    final dateRangeStr = '${_startDate.toString().substring(0, 10)} to ${_endDate.toString().substring(0, 10)}';
    
    if (_selectedStatus == 'CMH') {
      fullRemarks = 'Hospitalized at $_selectedCMH. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    } else if (_selectedStatus == 'Leave') {
      fullRemarks = 'Approved Leave from $dateRangeStr. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    } else if (_selectedStatus == 'Attachments') {
      fullRemarks = 'Attached to $_selectedAttachment from $dateRangeStr. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    } else if (_selectedStatus == 'Training') {
      fullRemarks = 'Course Duty: $_selectedTraining. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    } else if (_selectedStatus == 'Working Parties') {
      fullRemarks = 'Working Party: $_selectedWorkingParty. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    } else if (_selectedStatus == 'Regt Employees (Fixed)' || _selectedStatus == 'Regt Employees (Temp)') {
      fullRemarks = 'Employment: $_selectedRegtEmp. ${fullRemarks.isNotEmpty ? "Notes: $fullRemarks" : ""}';
    }

    if (fullRemarks.isEmpty) {
      fullRemarks = 'Status updated to $_selectedStatus';
    }

    MockDataManager().updatePersonnelStatus(widget.armyNo, _selectedStatus, fullRemarks);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status shifted to $_selectedStatus (Live State updated).'),
        backgroundColor: const Color(0xFF0C5A32),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = MockDataManager().personnel.firstWhere((p) => p['armyNo'] == widget.armyNo);
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.25) : const Color(0xFF0C5A32).withOpacity(0.12);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
    final inputBg = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        elevation: 0,
        title: const Text(
          'Update Duty Status',
          style: TextStyle(
            color: Color(0xFFFFF0B3),
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PERSONNEL PROFILE SUMMARY ROW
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
                    radius: 20,
                    backgroundColor: const Color(0xFF0C5A32),
                    child: Text(
                      p['initials'] ?? 'P',
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['rank']} ${p['name']}',
                          style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Army No: ${p['armyNo']} · Battery: ${p['battery']}',
                          style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // MAIN STATUS SELECTOR
            _buildSectionTitle('SELECT OPERATIONAL STATE STATUS', accentColor),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardBorder, width: 1.0),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                  style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 14),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedStatus = val);
                  },
                  items: MockDataManager.statuses.map((s) {
                    return DropdownMenuItem<String>(value: s, child: Text(s));
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 25),

            // CONDITIONAL CARD INPUTS BASED ON STATE
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildConditionalForm(isDark, cardBg, cardBorder, textThemeColor, accentColor, inputBg),
            ),

            const SizedBox(height: 20),

            // GENERAL REMARKS
            _buildSectionTitle('STATUS UPDATE NOTES / REMARKS', accentColor),
            const SizedBox(height: 8),
            TextFormField(
              controller: _remarksController,
              maxLines: 3,
              style: TextStyle(color: textThemeColor),
              decoration: InputDecoration(
                hintText: 'Enter additional context or comments...',
                hintStyle: TextStyle(color: textThemeColor.withOpacity(0.35), fontSize: 14),
                filled: true,
                fillColor: inputBg,
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: cardBorder),
                ),
              ),
            ),
            const SizedBox(height: 35),

            // SUBMIT STATUS UPDATE
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0C5A32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                ),
                onPressed: _submitStatusUpdate,
                child: const Text(
                  'COMMIT STATUS UPDATE',
                  style: TextStyle(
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

  Widget _buildConditionalForm(
    bool isDark,
    Color bg,
    Color border,
    Color textColor,
    Color accent,
    Color inputBg,
  ) {
    // 1. CMH Options
    if (_selectedStatus == 'CMH') {
      return Container(
        key: const ValueKey('CMHForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CMH HOSPITAL FACILITY', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 8),
            _buildCustomDropdown(
              value: _selectedCMH,
              items: ['CMH Rawalpindi', 'CMH Lahore', 'CMH Gujranwala', 'CMH Peshawar', 'Custom Base'],
              onChanged: (val) => setState(() => _selectedCMH = val!),
              isDark: isDark,
              textColor: textColor,
              border: border,
              inputBg: inputBg,
            ),
          ],
        ),
      );
    }

    // 2. Leave Options (Date range selection)
    if (_selectedStatus == 'Leave') {
      return Container(
        key: const ValueKey('LeaveForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LEAVE TYPE & DATES', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: _buildDateTile('START DATE', _startDate, textColor, border, inputBg),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: _buildDateTile('END DATE', _endDate, textColor, border, inputBg),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 3. Attachments (Date range + Agency)
    if (_selectedStatus == 'Attachments') {
      return Container(
        key: const ValueKey('AttachmentsForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ATTACHED EXTERNAL UNIT', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 8),
            _buildCustomDropdown(
              value: _selectedAttachment,
              items: ['PMA', 'MCJ', 'GHQ', 'Corps HQ', 'Sialkot Base', 'Other Custom'],
              onChanged: (val) => setState(() => _selectedAttachment = val!),
              isDark: isDark,
              textColor: textColor,
              border: border,
              inputBg: inputBg,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: _buildDateTile('START DATE', _startDate, textColor, border, inputBg),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: _buildDateTile('RETURN DATE', _endDate, textColor, border, inputBg),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 4. Training Course
    if (_selectedStatus == 'Training') {
      return Container(
        key: const ValueKey('TrainingForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ACTIVE TRAINING COURSE', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 8),
            _buildCustomDropdown(
              value: _selectedTraining,
              items: ['OCMC', 'JSC', 'SNBIC', 'ARIG', 'Tactics Wing A', 'General Drill'],
              onChanged: (val) => setState(() => _selectedTraining = val!),
              isDark: isDark,
              textColor: textColor,
              border: border,
              inputBg: inputBg,
            ),
          ],
        ),
      );
    }

    // 5. Working Parties
    if (_selectedStatus == 'Working Parties') {
      return Container(
        key: const ValueKey('WorkingPartiesForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('WORKING PARTY ASSIGNMENT', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 8),
            _buildCustomDropdown(
              value: _selectedWorkingParty,
              items: ['Security Detail', 'Construction Site 2', 'Kitchen mess', 'Event Guard', 'General cleaning'],
              onChanged: (val) => setState(() => _selectedWorkingParty = val!),
              isDark: isDark,
              textColor: textColor,
              border: border,
              inputBg: inputBg,
            ),
          ],
        ),
      );
    }

    // 6. Regt Employees (Fixed & Temp)
    if (_selectedStatus == 'Regt Employees (Fixed)' || _selectedStatus == 'Regt Employees (Temp)') {
      return Container(
        key: const ValueKey('RegtForm'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SPECIFIC REGIMENTAL TRADE EMPLOYMENT', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(height: 8),
            _buildCustomDropdown(
              value: _selectedRegtEmp,
              items: ['Driver', 'Carpenter', 'Gardener', 'Welder', 'Cameraman', 'Purchaser', 'Nursing Assistant', 'Storeman'],
              onChanged: (val) => setState(() => _selectedRegtEmp = val!),
              isDark: isDark,
              textColor: textColor,
              border: border,
              inputBg: inputBg,
            ),
          ],
        ),
      );
    }

    // Default: Present or other status
    return Container(key: const ValueKey('DefaultForm'));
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
          Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 9, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: textColor.withOpacity(0.6)),
              const SizedBox(width: 8),
              Text(
                date.toString().substring(0, 10),
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
