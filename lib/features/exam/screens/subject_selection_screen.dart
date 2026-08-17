import 'package:flutter/material.dart';
import 'package:education_group_chat/core/constants/constants.dart';
import 'mcq_exam_screen.dart';
import 'final_exam_screen.dart';

class SubjectSelectionScreen extends StatelessWidget {
  final String examType; // 'MCQ' or 'Final'

  const SubjectSelectionScreen({Key? key, required this.examType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {'name': 'Math', 'icon': Icons.calculate, 'color': Colors.blue},
      {'name': 'Physics', 'icon': Icons.lightbulb, 'color': Colors.orange},
      {'name': 'ICT', 'icon': Icons.computer, 'color': Colors.purple},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(examType == 'MCQ' ? 'MCQ Practice' : 'Mock Final Exam'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Subject',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 8),
              Text(
                examType == 'MCQ'
                    ? 'Prepare yourself by practicing real questions. Get instant feedback on your answers.'
                    : 'Test your knowledge with a 40-minute mock exam. Results are shown at the end.',
                style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5),
              ),
              const SizedBox(height: 24),
              GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  final name = subject['name'] as String;
                  final icon = subject['icon'] as IconData;
                  final color = subject['color'] as Color;

                  return _buildSubjectCard(context, name, icon, color);
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, String name, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            if (examType == 'MCQ') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => McqExamScreen(subject: name)),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FinalExamScreen(subject: name)),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 36, color: color),
                ),
                const Spacer(),
                Text(
                  'SSC',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
