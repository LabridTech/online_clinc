import 'dart:io';
import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import 'add_patient_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  _PatientListScreenState createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  // Correctly define dbHelper here
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _patients = [];

  @override
  void initState() {
    super.initState();
    _refreshPatientList();
  }

  // Fetch patients from database
  void _refreshPatientList() async {
    final db = await dbHelper.db;
    final data = await db.query('patients');
    setState(() {
      _patients = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Patient List")),
      body: _patients.isEmpty
          ? Center(child: Text("No patients found"))
          : ListView.builder(
              itemCount: _patients.length,
              itemBuilder: (context, index) {
                final patient = _patients[index];
                final imagePath = patient['imagePath'];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: imagePath != null && File(imagePath).existsSync()
                        ? Image.file(
                            File(imagePath),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : Icon(Icons.person),
                    title: Text(patient['name']),
                    subtitle: Text("Age: ${patient['age']}"),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          // Navigate to Add Patient Screen and refresh list on return
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddPatientScreen()),
          );
          _refreshPatientList();
        },
      ),
    );
  }
}
