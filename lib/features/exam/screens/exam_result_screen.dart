import 'package:flutter/material.dart';
import 'package:education_group_chat/features/exam/models/question_model.dart';
import 'package:education_group_chat/core/constants/constants.dart';

class ExamResultScreen extends StatelessWidget {
  final String subject;
  final List<Question> questions;
  final Map<int, int> selectedAnswers;

  const ExamResultScreen({
    Key? key,
    required this.subject,
    required this.questions,
    required this.selectedAnswers,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int correctCount = 0;
    int wrongCount = 0;
    int unattemptedCount = 0;

    for (int i = 0; i < questions.length; i++) {
      final selected = selectedAnswers[i];
      if (selected == null) {
        unattemptedCount++;
      } else if (selected == questions[i].correctOptionIndex) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Exam Result'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Your Score',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$correctCount / ${questions.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn('Correct', correctCount, Colors.greenAccent),
                      _buildStatColumn('Wrong', wrongCount, Colors.redAccent),
                      _buildStatColumn('Skipped', unattemptedCount, Colors.white54),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Review Answers',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final question = questions[index];
                final selectedOption = selectedAnswers[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${index + 1}: ${question.text}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(question.options.length, (optIndex) {
                          Color textColor = Colors.black87;
                          FontWeight weight = FontWeight.normal;

                          if (optIndex == question.correctOptionIndex) {
                            textColor = Colors.green;
                            weight = FontWeight.bold;
                          } else if (optIndex == selectedOption) {
                            textColor = Colors.red;
                            weight = FontWeight.bold;
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              children: [
                                if (optIndex == question.correctOptionIndex)
                                  const Icon(Icons.check, color: Colors.green, size: 18)
                                else if (optIndex == selectedOption)
                                  const Icon(Icons.close, color: Colors.red, size: 18)
                                else
                                  const SizedBox(width: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    question.options[optIndex],
                                    style: TextStyle(color: textColor, fontWeight: weight),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
              childCount: questions.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }
}
