import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../pages/instructor_dashboard.dart';

class InstructorWrapper extends StatelessWidget {
  final String instructorName;

  const InstructorWrapper({
    Key? key,
    required this.instructorName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InstructorDashboard(instructorName: instructorName);
  }
}
