import 'package:flutter/material.dart';

import 'models.dart';

final users = <AppUser>[
  const AppUser(
    id: 'admin',
    password: 'admin',
    name: 'Administrator',
    role: UserRole.administrator,
  ),
  const AppUser(
    id: 'user1',
    password: '123',
    name: 'Andi Pratama',
    role: UserRole.employee,
    employeeName: 'Andi Pratama',
  ),
  const AppUser(
    id: 'user2',
    password: '123',
    name: 'Sari Wulandari',
    role: UserRole.employee,
    employeeName: 'Sari Wulandari',
  ),
  const AppUser(
    id: 'user3',
    password: '123',
    name: 'Bima Saputra',
    role: UserRole.employee,
    employeeName: 'Bima Saputra',
  ),
];

List<Employee> seedEmployees() {
  return [
    Employee(
      name: 'Andi Pratama',
      role: 'HR Admin',
      department: 'People',
      salary: 7200000,
      status: AttendanceStatus.hadir,
      checkIn: const TimeOfDay(hour: 7, minute: 54),
    ),
    Employee(
      name: 'Sari Wulandari',
      role: 'Finance Officer',
      department: 'Finance',
      salary: 6800000,
      status: AttendanceStatus.terlambat,
      checkIn: const TimeOfDay(hour: 8, minute: 17),
    ),
    Employee(
      name: 'Bima Saputra',
      role: 'Warehouse Lead',
      department: 'Operations',
      salary: 6100000,
    ),
    Employee(
      name: 'Rina Maharani',
      role: 'Sales Executive',
      department: 'Commercial',
      salary: 6500000,
      status: AttendanceStatus.izin,
    ),
  ];
}

List<LeaveRequest> seedLeaveRequests() {
  return [
    LeaveRequest(
      employeeName: 'Rina Maharani',
      type: 'Izin Sakit',
      date: '03 Mei 2026',
      note: 'Periksa ke klinik pagi ini.',
    ),
    LeaveRequest(
      employeeName: 'Bima Saputra',
      type: 'Cuti Tahunan',
      date: '06 Mei 2026',
      note: 'Keperluan keluarga.',
      status: LeaveStatus.approved,
    ),
  ];
}
