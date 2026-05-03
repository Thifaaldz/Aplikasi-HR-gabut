import 'package:flutter/material.dart';

import 'models.dart';
import 'section_views.dart';
import 'seed_data.dart';
import 'ui_components.dart';

class HrmHomePage extends StatefulWidget {
  const HrmHomePage({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  final AppUser currentUser;
  final VoidCallback onLogout;

  @override
  State<HrmHomePage> createState() => _HrmHomePageState();
}

class _HrmHomePageState extends State<HrmHomePage> {
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _departmentController = TextEditingController();
  final _leaveNameController = TextEditingController();
  final _leaveNoteController = TextEditingController();

  late final List<Employee> _employees = seedEmployees();
  late final List<LeaveRequest> _leaveRequests = seedLeaveRequests();

  HrmSection _section = HrmSection.dashboard;
  String _leaveType = 'Cuti Tahunan';

  List<HrmSection> get _allowedSections {
    if (widget.currentUser.isAdmin) return HrmSection.values;
    return const [
      HrmSection.dashboard,
      HrmSection.attendance,
      HrmSection.leave,
      HrmSection.reports,
    ];
  }

  List<Employee> get _visibleEmployees {
    if (widget.currentUser.isAdmin) return _employees;
    return _employees
        .where((employee) => employee.name == widget.currentUser.employeeName)
        .toList();
  }

  List<LeaveRequest> get _visibleLeaveRequests {
    if (widget.currentUser.isAdmin) return _leaveRequests;
    return _leaveRequests
        .where(
          (request) => request.employeeName == widget.currentUser.employeeName,
        )
        .toList();
  }

  int get _presentCount => _countStatus(AttendanceStatus.hadir);
  int get _lateCount => _countStatus(AttendanceStatus.terlambat);
  int get _permissionCount => _countStatus(AttendanceStatus.izin);
  int get _pendingLeaveCount => _visibleLeaveRequests
      .where((request) => request.status == LeaveStatus.pending)
      .length;
  int get _monthlyPayroll =>
      _visibleEmployees.fold(0, (total, employee) => total + employee.salary);

  @override
  void initState() {
    super.initState();
    if (!widget.currentUser.isAdmin) {
      _leaveNameController.text =
          widget.currentUser.employeeName ?? widget.currentUser.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _departmentController.dispose();
    _leaveNameController.dispose();
    _leaveNoteController.dispose();
    super.dispose();
  }

  int _countStatus(AttendanceStatus status) {
    return _visibleEmployees
        .where((employee) => employee.status == status)
        .length;
  }

  void _selectSection(HrmSection section) {
    setState(() => _section = section);
  }

  void _addEmployee() {
    final name = _nameController.text.trim();
    final role = _roleController.text.trim();
    final department = _departmentController.text.trim();

    if (name.isEmpty || role.isEmpty || department.isEmpty) {
      _showMessage('Nama, jabatan, dan departemen wajib diisi.');
      return;
    }

    setState(() {
      _employees.add(
        Employee(
          name: name,
          role: role,
          department: department,
          salary: 5000000,
        ),
      );
      _nameController.clear();
      _roleController.clear();
      _departmentController.clear();
    });
  }

  void _submitLeave() {
    final name = widget.currentUser.isAdmin
        ? _leaveNameController.text.trim()
        : widget.currentUser.employeeName ?? widget.currentUser.name;
    final note = _leaveNoteController.text.trim();

    if (name.isEmpty || note.isEmpty) {
      _showMessage('Nama karyawan dan catatan izin wajib diisi.');
      return;
    }

    setState(() {
      _leaveRequests.insert(
        0,
        LeaveRequest(
          employeeName: name,
          type: _leaveType,
          date: 'Hari ini',
          note: note,
        ),
      );
      if (widget.currentUser.isAdmin) _leaveNameController.clear();
      _leaveNoteController.clear();
    });
  }

  void _checkIn(Employee employee) {
    final now = TimeOfDay.now();
    setState(() {
      employee.checkIn = now;
      employee.checkOut = null;
      employee.status = _isLate(now)
          ? AttendanceStatus.terlambat
          : AttendanceStatus.hadir;
    });
  }

  void _checkOut(Employee employee) {
    setState(() => employee.checkOut = TimeOfDay.now());
  }

  void _markPermission(Employee employee) {
    setState(() {
      employee.status = AttendanceStatus.izin;
      employee.checkIn = null;
      employee.checkOut = null;
    });
  }

  void _updateLeave(LeaveRequest request, LeaveStatus status) {
    setState(() => request.status = status);
  }

  bool _isLate(TimeOfDay time) {
    return time.hour > 8 || (time.hour == 8 && time.minute > 0);
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _rupiah(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < text.length; index++) {
      final position = text.length - index;
      buffer.write(text[index]);
      if (position > 1 && position % 3 == 1) buffer.write('.');
    }
    return 'Rp $buffer';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final sections = _allowedSections;

        if (!sections.contains(_section)) {
          _section = sections.first;
        }

        return Scaffold(
          appBar: wide
              ? null
              : AppBar(
                  title: const Text('KaryaHR'),
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.white,
                ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: sections.indexOf(_section),
                  onDestinationSelected: (index) =>
                      _selectSection(sections[index]),
                  destinations: sections
                      .map(
                        (section) => NavigationDestination(
                          icon: Icon(section.icon),
                          label: section.label,
                        ),
                      )
                      .toList(),
                ),
          body: Row(
            children: [
              if (wide)
                SideNavigation(
                  sections: sections,
                  selected: _section,
                  user: widget.currentUser,
                  onChanged: _selectSection,
                ),
              Expanded(
                child: SafeArea(
                  child: ListView(
                    padding: EdgeInsets.all(wide ? 24 : 16),
                    children: [
                      PageTitle(
                        title: _section.label,
                        subtitle: widget.currentUser.isAdmin
                            ? 'Kelola operasional HR harian dari satu tempat.'
                            : 'Kelola absensi dan pengajuan pribadi anda.',
                        user: widget.currentUser,
                        onLogout: widget.onLogout,
                      ),
                      const SizedBox(height: 16),
                      _buildCurrentSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrentSection() {
    final employees = _visibleEmployees;
    final requests = _visibleLeaveRequests;

    return switch (_section) {
      HrmSection.dashboard => DashboardView(
        user: widget.currentUser,
        employees: employees.length,
        present: _presentCount,
        late: _lateCount,
        pendingLeave: _pendingLeaveCount,
        payroll: _rupiah(_monthlyPayroll),
        activities: [
          if (employees.isNotEmpty)
            '${employees.first.name} status ${employees.first.status.label}',
          'Pengajuan cuti menunggu: $_pendingLeaveCount',
          if (widget.currentUser.isAdmin)
            'Administrator dapat mengakses semua menu',
        ],
      ),
      HrmSection.employees => EmployeesView(
        employees: employees,
        nameController: _nameController,
        roleController: _roleController,
        departmentController: _departmentController,
        onAdd: _addEmployee,
      ),
      HrmSection.attendance => AttendanceView(
        employees: employees,
        formatTime: _formatTime,
        onCheckIn: _checkIn,
        onCheckOut: _checkOut,
        onPermission: _markPermission,
      ),
      HrmSection.leave => LeaveView(
        requests: requests,
        nameController: _leaveNameController,
        noteController: _leaveNoteController,
        selectedType: _leaveType,
        onTypeChanged: (value) => setState(() => _leaveType = value),
        onSubmit: _submitLeave,
        onUpdate: _updateLeave,
        canApprove: widget.currentUser.isAdmin,
      ),
      HrmSection.payroll => PayrollView(
        employees: employees,
        totalPayroll: _rupiah(_monthlyPayroll),
        rupiah: _rupiah,
      ),
      HrmSection.reports => ReportsView(
        employees: employees.length,
        present: _presentCount,
        late: _lateCount,
        permission: _permissionCount,
        leaveRequests: requests.length,
      ),
    };
  }
}

class SideNavigation extends StatelessWidget {
  const SideNavigation({
    super.key,
    required this.sections,
    required this.selected,
    required this.user,
    required this.onChanged,
  });

  final List<HrmSection> sections;
  final HrmSection selected;
  final AppUser user;
  final ValueChanged<HrmSection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF134E4A)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF14B8A6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.business_center, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Text(
                'KaryaHR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  user.role.label,
                  style: const TextStyle(color: Color(0xFFCCFBF1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: NavButton(
                section: section,
                selected: section == selected,
                onTap: () => onChanged(section),
              ),
            ),
          ),
          const Spacer(),
          const Text(
            'HRM prototype',
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }
}

class NavButton extends StatelessWidget {
  const NavButton({
    super.key,
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final HrmSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(section.icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                section.label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
