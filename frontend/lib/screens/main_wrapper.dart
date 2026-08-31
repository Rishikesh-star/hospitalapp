import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'search_screen.dart';
import 'patients/patient_list_screen.dart';
import 'reports/report_list_screen.dart';
import 'doctors/doctor_list_screen.dart';
import 'departments/department_list_screen.dart';
import 'visit_types/visit_type_list_screen.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  // All 7 screens preserved in order
  final List<Widget> _screens = [
    const DashboardScreen(),
    const PatientListScreen(),
    const DoctorListScreen(),
    const DepartmentListScreen(),
    const VisitTypeListScreen(),
    const ReportListScreen(),
    const SearchScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed, // Shows all 7 icons & labels evenly
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        iconSize: 22,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Patients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Doctors',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.domain),
            label: 'Depts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Visit Types',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
        ],
      ),
    );
  }
}