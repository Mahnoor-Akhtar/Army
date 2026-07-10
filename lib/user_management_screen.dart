import 'package:flutter/material.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final List<Map<String, dynamic>> _operators = [
    {'name': 'Admin User', 'email': 'admin@pakistanarmy.gov.pk', 'role': 'Administrator', 'active': true},
    {'name': 'Havildar Waseem (Data Entry)', 'email': 'waseem.de@pakistanarmy.gov.pk', 'role': 'Data Entry', 'active': true},
    {'name': 'Naik Rizwan (Data Entry)', 'email': 'rizwan.de@pakistanarmy.gov.pk', 'role': 'Data Entry', 'active': true},
    {'name': 'Major General Ahmad (View-Only)', 'email': 'ahmad.vo@pakistanarmy.gov.pk', 'role': 'View-Only', 'active': false},
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedRole = 'Data Entry';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _addOperator() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _operators.add({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': _selectedRole,
        'active': true,
      });
    });

    _nameController.clear();
    _emailController.clear();
    Navigator.pop(context); // Close sheet

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New System Operator registered successfully.'), backgroundColor: Color(0xFF0C5A32)),
    );
  }

  void _showAddOperatorSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF042011) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textColor = isDark ? Colors.white : const Color(0xFF042011);
        final inputBg = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.03);
        final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);
        final border = isDark ? const Color(0xFF0C5A32) : const Color(0xFF0C5A32).withOpacity(0.2);

        return StatefulBuilder(
          builder: (context, setStateSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'REGISTER NEW OPERATOR',
                          style: TextStyle(color: accentColor, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.2),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: textColor.withOpacity(0.6)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Operator Full Name', style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'e.g. Subedar Bilal',
                        hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border)),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    Text('Secure Military Email', style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'e.g. bilal@pakistanarmy.gov.pk',
                        hintStyle: TextStyle(color: textColor.withOpacity(0.4)),
                        filled: true,
                        fillColor: inputBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border)),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Email is required' : null,
                    ),
                    const SizedBox(height: 12),
                    Text('System Access Level Role', style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: border)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRole,
                          isExpanded: true,
                          dropdownColor: isDark ? const Color(0xFF042011) : Colors.white,
                          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
                          onChanged: (val) {
                            if (val != null) setStateSheet(() => _selectedRole = val);
                          },
                          items: ['Administrator', 'Data Entry', 'View-Only'].map((r) {
                            return DropdownMenuItem(value: r, child: Text(r));
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C5A32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _addOperator,
                        child: const Text('ADD SYSTEM OPERATOR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF03140A) : const Color(0xFFF4FAF7);
    final cardBg = isDark ? const Color(0xFF042011) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF0C5A32).withOpacity(0.2) : const Color(0xFF0C5A32).withOpacity(0.12);
    final textThemeColor = isDark ? Colors.white : const Color(0xFF042011);
    final accentColor = isDark ? const Color(0xFFFFF0B3) : const Color(0xFF0C5A32);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF042011) : const Color(0xFF0C5A32),
        title: const Text('Operator Management', style: TextStyle(color: Color(0xFFFFF0B3), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions Box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0C5A32).withOpacity(0.15) : const Color(0xFFE2EFE9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentColor.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_person_outlined, color: accentColor, size: 18),
                      const SizedBox(width: 8),
                      Text('System Access Guidelines', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Administrator: Full access. Create, edit and delete personnel & settings.\n'
                    '• Data Entry: Can add personnel, update status, and manage groups. Cannot delete or change system settings.\n'
                    '• View-Only: Can view dashboards, search personnel and generate reports. No editing rights.',
                    style: TextStyle(color: textThemeColor.withOpacity(0.8), fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('ACTIVE OPERATORS', accentColor),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Operator', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(foregroundColor: accentColor),
                  onPressed: _showAddOperatorSheet,
                ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _operators.length,
              itemBuilder: (context, idx) {
                final op = _operators[idx];
                final role = op['role'];
                
                Color roleColor = Colors.grey;
                if (role == 'Administrator') roleColor = Colors.redAccent;
                if (role == 'Data Entry') roleColor = Colors.orange;
                if (role == 'View-Only') roleColor = Colors.blue;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: roleColor.withOpacity(0.12),
                          child: Icon(Icons.security, color: roleColor, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    op['name'] ?? '',
                                    style: TextStyle(color: textThemeColor, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(color: roleColor.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                                    child: Text(
                                      role.toUpperCase(),
                                      style: TextStyle(color: roleColor, fontWeight: FontWeight.bold, fontSize: 8),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                op['email'] ?? '',
                                style: TextStyle(color: textThemeColor.withOpacity(0.55), fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: op['active'] == true,
                          activeColor: const Color(0xFF00FF66),
                          onChanged: (val) {
                            setState(() {
                              op['active'] = val;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Operator ${op['name']} status toggled: ${val ? "Active" : "Suspended"}'),
                                backgroundColor: const Color(0xFF0C5A32),
                              ),
                            );
                          },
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
}
