import 'package:flutter/material.dart';
import 'package:online_clinc/screens/activation_screen.dart'
    hide LicenseService;
import 'package:online_clinc/screens/patient_history_view.dart';
import 'package:online_clinc/screens/patient_list_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_patient_screen.dart';
import 'screens/signup_screen.dart';
import 'LicenseService.dart';
//import 'screens/add_surgery_record_screen.dart';

void main() async {
  // 1. Initialize SQLite for Windows/macOS/Linux
  WidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  bool isActivated = await LicenseService().isActivated();

  runApp(PatientApp(initialRoute: isActivated ? '/' : '/activation'));
}

class PatientApp extends StatelessWidget {
  final String initialRoute;
  const PatientApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clinic Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      // 2. Define the initial page
      initialRoute: initialRoute,
      // 3. Define the routing table
      routes: {
        '/': (context) => const LoginScreen(),
        '/activation': (context) => ActivationScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/add_patient': (context) => AddPatientScreen(),
        '/patient_history': (context) => PatientHistoryView(patientId: 1),
        '/patient_list': (context) => PatientListScreen(),
        //'/add_opd_record': (context) => AddOPDRecordScreen(),
        //'/add_surgery_record': (context) => AddSurgeryRecordScreen(),
      },
    );
  }
}
