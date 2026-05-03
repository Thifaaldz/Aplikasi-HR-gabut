import 'package:flutter/material.dart';

enum UserRole {
  administrator('Administrator'),
  employee('Employee');

  const UserRole(this.label);

  final String label;
}

enum HrmSection {
  dashboard('Dashboard', Icons.dashboard_outlined),
  employees('Karyawan', Icons.groups_outlined),
  attendance('Absensi', Icons.fact_check_outlined),
  leave('Cuti & Izin', Icons.event_available_outlined),
  payroll('Payroll', Icons.payments_outlined),
  reports('Laporan', Icons.bar_chart_outlined);

  const HrmSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum AttendanceStatus {
  belum('Belum Hadir', Icons.schedule, Color(0xFF64748B)),
  hadir('Hadir', Icons.check_circle, Color(0xFF0F766E)),
  terlambat('Terlambat', Icons.access_time_filled, Color(0xFFB45309)),
  izin('Izin', Icons.event_available, Color(0xFF2563EB));

  const AttendanceStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum LeaveStatus {
  pending('Menunggu', Color(0xFFB45309)),
  approved('Disetujui', Color(0xFF0F766E)),
  rejected('Ditolak', Color(0xFFDC2626));

  const LeaveStatus(this.label, this.color);

  final String label;
  final Color color;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.password,
    required this.name,
    required this.role,
    this.employeeName,
  });

  final String id;
  final String password;
  final String name;
  final UserRole role;
  final String? employeeName;

  bool get isAdmin => role == UserRole.administrator;
}

class Employee {
  Employee({
    required this.name,
    required this.role,
    required this.department,
    required this.salary,
    this.status = AttendanceStatus.belum,
    this.checkIn,
    this.checkOut,
    this.leaveBalance = 12,
  });

  final String name;
  final String role;
  final String department;
  final int salary;
  AttendanceStatus status;
  TimeOfDay? checkIn;
  TimeOfDay? checkOut;
  int leaveBalance;
}

class LeaveRequest {
  LeaveRequest({
    required this.employeeName,
    required this.type,
    required this.date,
    required this.note,
    this.status = LeaveStatus.pending,
  });

  final String employeeName;
  final String type;
  final String date;
  final String note;
  LeaveStatus status;
}
