import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'main.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _title = "Dashboard";

  final List<Map<String, dynamic>> _students = [
    {
      "schoolNumber": "SN1001",
      "profile": "https://via.placeholder.com/40",
      "name": "Alice Cruz",
      "age": 16,
      "gender": "Female",
    },
    {
      "schoolNumber": "SN1002",
      "profile": "https://via.placeholder.com/40",
      "name": "Ben Santos",
      "age": 17,
      "gender": "Male",
    },
    {
      "schoolNumber": "SN1003",
      "profile": "https://via.placeholder.com/40",
      "name": "Carla Dela Rosa",
      "age": 15,
      "gender": "Female",
    },
  ];

  final Set<String> _selected = {};
  bool _selectAll = false;
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _goFullScreen();
  }

  Future<void> _goFullScreen() async {
    await windowManager.setFullScreen(true);
    await windowManager.setBounds(const Rect.fromLTWH(0, 0, 1000, 650));
    await windowManager.center();
    await windowManager.setSkipTaskbar(true);
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
    await windowManager.focus();
    await windowManager.show();
    await windowManager.setMaximizable(true);
    await windowManager.setResizable(true);
  }

  void _navigate(String title) {
    setState(() => _title = title);
  }

  Future<void> _logout() async {
    await windowManager.setFullScreen(false);
    await windowManager.setBounds(const Rect.fromLTWH(0, 0, 1000, 650));
    await windowManager.center();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          // TOP BAR
          Container(
            height: 60,
            color: const Color(0xFF2F80ED),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.school, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text(
                  'ICPS E-System | $_title',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // BODY
          Expanded(
            child: Row(
              children: [
                // LEFT MENU
                Container(
                  width: 220,
                  color: const Color(0xFF2F80ED),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 30),
                      const Text(
                        'ICPS MENU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Divider(
                        color: Colors.white38,
                        height: 30,
                        thickness: 0.5,
                      ),
                      _menuItem(Icons.dashboard, "Dashboard"),
                      _menuItem(Icons.people, "Students"),
                      _menuItem(Icons.school, "Enrollment"),
                      _menuItem(Icons.settings, "Settings"),
                      const Spacer(),
                      _menuItem(Icons.logout, "Logout", isLogout: true),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                // MAIN CONTENT
                Expanded(child: _buildMainContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, {bool isLogout = false}) {
    final bool isActive = _title == title;
    return InkWell(
      onTap: () {
        if (isLogout) {
          _logout();
        } else {
          _navigate(title);
        }
      },
      child: Container(
        color: isActive ? Colors.blue[700] : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_title == "Students") return _buildStudentTable();
    return Center(
      child: Text(
        'Welcome to $_title!',
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _sort<T>(
    Comparable<T> Function(Map<String, dynamic>) getField,
    int columnIndex,
    bool ascending,
  ) {
    setState(() {
      _students.sort((a, b) {
        final aVal = getField(a);
        final bVal = getField(b);
        return ascending
            ? Comparable.compare(aVal, bVal)
            : Comparable.compare(bVal, aVal);
      });
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  Widget _buildStudentTable() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          sortColumnIndex: _sortColumnIndex,
          sortAscending: _sortAscending,
          headingRowColor:
              // ignore: deprecated_member_use
              WidgetStateProperty.all(const Color(0xFF2F80ED).withOpacity(0.1)),
          columns: [
            DataColumn(
              label: Checkbox(
                value: _selectAll,
                onChanged: (bool? value) {
                  setState(() {
                    _selectAll = value ?? false;
                    _selected.clear();
                    if (_selectAll) {
                      _selected.addAll(
                        _students.map((s) => s["schoolNumber"] as String),
                      );
                    }
                  });
                },
              ),
            ),
            DataColumn(
              label: const Text('School ID'),
              onSort: (i, asc) =>
                  _sort((s) => s['schoolNumber'] as String, i, asc),
            ),
            const DataColumn(label: Text('Profile')),
            DataColumn(
              label: const Text('Name'),
              onSort: (i, asc) => _sort((s) => s['name'] as String, i, asc),
            ),
            DataColumn(
              label: const Text('Age'),
              numeric: true,
              onSort: (i, asc) => _sort((s) => s['age'] as int, i, asc),
            ),
            DataColumn(
              label: const Text('Gender'),
              onSort: (i, asc) => _sort((s) => s['gender'] as String, i, asc),
            ),
            const DataColumn(label: Text('Actions')),
          ],
          rows: _students.map((student) {
            final schoolId = student["schoolNumber"] as String;
            final selected = _selected.contains(schoolId);
            return DataRow(
              selected: selected,
              cells: [
                DataCell(
                  Checkbox(
                    value: selected,
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selected.add(schoolId);
                        } else {
                          _selected.remove(schoolId);
                          _selectAll = false;
                        }
                      });
                    },
                  ),
                ),
                DataCell(Text(schoolId)),
                DataCell(
                  CircleAvatar(
                    backgroundImage: NetworkImage(student["profile"]),
                    radius: 18,
                  ),
                ),
                DataCell(Text(student["name"])),
                DataCell(Text(student["age"].toString())),
                DataCell(Text(student["gender"])),
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Edit $schoolId')),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _students.removeWhere(
                              (s) => s["schoolNumber"] == schoolId,
                            );
                            _selected.remove(schoolId);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
