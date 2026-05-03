import 'package:flutter/material.dart';

import 'models.dart';
import 'ui_components.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.user,
    required this.employees,
    required this.present,
    required this.late,
    required this.pendingLeave,
    required this.payroll,
    required this.activities,
  });

  final AppUser user;
  final int employees;
  final int present;
  final int late;
  final int pendingLeave;
  final String payroll;
  final List<String> activities;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Surface(
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFCCFBF1),
                child: Text(user.name.characters.first),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang, ${user.name}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      user.isAdmin
                          ? 'Anda memiliki akses penuh administrator.'
                          : 'Anda masuk sebagai employee self-service.',
                      style: const TextStyle(color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MetricGrid(
          metrics: [
            Metric(
              user.isAdmin ? 'Karyawan' : 'Profil',
              employees.toString(),
              Icons.groups,
              const Color(0xFF334155),
            ),
            Metric(
              'Hadir Hari Ini',
              present.toString(),
              Icons.check_circle,
              const Color(0xFF0F766E),
            ),
            Metric(
              'Terlambat',
              late.toString(),
              Icons.access_time_filled,
              const Color(0xFFB45309),
            ),
            Metric(
              'Approval Cuti',
              pendingLeave.toString(),
              Icons.task_alt,
              const Color(0xFF2563EB),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: 'Ringkasan Bulan Ini',
          child: Column(
            children: [
              InfoRow(
                icon: Icons.payments,
                label: 'Estimasi payroll',
                value: payroll,
              ),
              const Divider(height: 24),
              ...activities.map(
                (activity) => InfoRow(
                  icon: Icons.circle,
                  label: activity,
                  value: 'baru',
                  smallIcon: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmployeesView extends StatelessWidget {
  const EmployeesView({
    super.key,
    required this.employees,
    required this.nameController,
    required this.roleController,
    required this.departmentController,
    required this.onAdd,
  });

  final List<Employee> employees;
  final TextEditingController nameController;
  final TextEditingController roleController;
  final TextEditingController departmentController;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionCard(
          title: 'Tambah Karyawan',
          child: ResponsiveFields(
            children: [
              AppInput(
                controller: nameController,
                label: 'Nama',
                icon: Icons.person_add,
              ),
              AppInput(
                controller: roleController,
                label: 'Jabatan',
                icon: Icons.work_outline,
              ),
              AppInput(
                controller: departmentController,
                label: 'Departemen',
                icon: Icons.apartment,
              ),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...employees.map((employee) => EmployeeTile(employee: employee)),
      ],
    );
  }
}

class EmployeeTile extends StatelessWidget {
  const EmployeeTile({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return Surface(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE0F2FE),
            child: Text(employee.name.characters.first),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                Text(
                  '${employee.role} - ${employee.department}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          StatusPill(status: employee.status),
        ],
      ),
    );
  }
}

class AttendanceView extends StatelessWidget {
  const AttendanceView({
    super.key,
    required this.employees,
    required this.formatTime,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.onPermission,
  });

  final List<Employee> employees;
  final String Function(TimeOfDay? time) formatTime;
  final ValueChanged<Employee> onCheckIn;
  final ValueChanged<Employee> onCheckOut;
  final ValueChanged<Employee> onPermission;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: employees
          .map(
            (employee) => AttendanceTile(
              employee: employee,
              checkInText: formatTime(employee.checkIn),
              checkOutText: formatTime(employee.checkOut),
              onCheckIn: () => onCheckIn(employee),
              onCheckOut: employee.checkIn == null
                  ? null
                  : () => onCheckOut(employee),
              onPermission: () => onPermission(employee),
            ),
          )
          .toList(),
    );
  }
}

class AttendanceTile extends StatelessWidget {
  const AttendanceTile({
    super.key,
    required this.employee,
    required this.checkInText,
    required this.checkOutText,
    required this.onCheckIn,
    required this.onPermission,
    this.onCheckOut,
  });

  final Employee employee;
  final String checkInText;
  final String checkOutText;
  final VoidCallback onCheckIn;
  final VoidCallback? onCheckOut;
  final VoidCallback onPermission;

  @override
  Widget build(BuildContext context) {
    return Surface(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: EmployeeNameBlock(employee: employee)),
              StatusPill(status: employee.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InfoMini(
                  icon: Icons.login,
                  label: 'Masuk',
                  value: checkInText,
                ),
              ),
              Expanded(
                child: InfoMini(
                  icon: Icons.logout,
                  label: 'Pulang',
                  value: checkOutText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: onCheckIn,
                icon: const Icon(Icons.login),
                label: const Text('Check in'),
              ),
              OutlinedButton.icon(
                onPressed: onCheckOut,
                icon: const Icon(Icons.logout),
                label: const Text('Check out'),
              ),
              TextButton.icon(
                onPressed: onPermission,
                icon: const Icon(Icons.event_available),
                label: const Text('Izin'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EmployeeNameBlock extends StatelessWidget {
  const EmployeeNameBlock({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: employee.status.color.withValues(alpha: 0.12),
          child: Icon(employee.status.icon, color: employee.status.color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                employee.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              Text(employee.department, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}

class LeaveView extends StatelessWidget {
  const LeaveView({
    super.key,
    required this.requests,
    required this.nameController,
    required this.noteController,
    required this.selectedType,
    required this.onTypeChanged,
    required this.onSubmit,
    required this.onUpdate,
    required this.canApprove,
  });

  final List<LeaveRequest> requests;
  final TextEditingController nameController;
  final TextEditingController noteController;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onSubmit;
  final void Function(LeaveRequest request, LeaveStatus status) onUpdate;
  final bool canApprove;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionCard(
          title: 'Pengajuan Baru',
          child: ResponsiveFields(
            children: [
              AppInput(
                controller: nameController,
                label: 'Nama karyawan',
                icon: Icons.person,
              ),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Tipe'),
                items: const [
                  DropdownMenuItem(
                    value: 'Cuti Tahunan',
                    child: Text('Cuti Tahunan'),
                  ),
                  DropdownMenuItem(
                    value: 'Izin Sakit',
                    child: Text('Izin Sakit'),
                  ),
                  DropdownMenuItem(
                    value: 'Izin Pribadi',
                    child: Text('Izin Pribadi'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) onTypeChanged(value);
                },
              ),
              AppInput(
                controller: noteController,
                label: 'Catatan',
                icon: Icons.notes,
              ),
              FilledButton.icon(
                onPressed: onSubmit,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Ajukan'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...requests.map(
          (request) => LeaveTile(
            request: request,
            canApprove: canApprove,
            onApprove: () => onUpdate(request, LeaveStatus.approved),
            onReject: () => onUpdate(request, LeaveStatus.rejected),
          ),
        ),
      ],
    );
  }
}

class LeaveTile extends StatelessWidget {
  const LeaveTile({
    super.key,
    required this.request,
    required this.canApprove,
    required this.onApprove,
    required this.onReject,
  });

  final LeaveRequest request;
  final bool canApprove;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.employeeName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              LeavePill(status: request.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${request.type} - ${request.date}'),
          const SizedBox(height: 4),
          Text(request.note, style: const TextStyle(color: Color(0xFF64748B))),
          if (canApprove && request.status == LeaveStatus.pending) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check),
                  label: const Text('Setujui'),
                ),
                OutlinedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close),
                  label: const Text('Tolak'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class PayrollView extends StatelessWidget {
  const PayrollView({
    super.key,
    required this.employees,
    required this.totalPayroll,
    required this.rupiah,
  });

  final List<Employee> employees;
  final String totalPayroll;
  final String Function(int value) rupiah;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Payroll Bulanan',
      child: Column(
        children: [
          InfoRow(
            icon: Icons.account_balance_wallet,
            label: 'Total payroll',
            value: totalPayroll,
          ),
          const Divider(height: 24),
          ...employees.map(
            (employee) => InfoRow(
              icon: Icons.person,
              label: employee.name,
              value: rupiah(employee.salary),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsView extends StatelessWidget {
  const ReportsView({
    super.key,
    required this.employees,
    required this.present,
    required this.late,
    required this.permission,
    required this.leaveRequests,
  });

  final int employees;
  final int present;
  final int late;
  final int permission;
  final int leaveRequests;

  @override
  Widget build(BuildContext context) {
    return MetricGrid(
      metrics: [
        Metric(
          'Total Karyawan',
          employees.toString(),
          Icons.groups,
          const Color(0xFF334155),
        ),
        Metric(
          'Rasio Hadir',
          '$present/$employees',
          Icons.trending_up,
          const Color(0xFF0F766E),
        ),
        Metric(
          'Terlambat',
          late.toString(),
          Icons.timer,
          const Color(0xFFB45309),
        ),
        Metric(
          'Cuti & Izin',
          (permission + leaveRequests).toString(),
          Icons.event_note,
          const Color(0xFF2563EB),
        ),
      ],
    );
  }
}
