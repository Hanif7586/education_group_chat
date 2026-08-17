import 'package:flutter/material.dart';
import 'package:education_group_chat/features/exam/models/question_model.dart';
import 'package:education_group_chat/features/exam/data/quiz_data.dart';
import 'package:education_group_chat/core/constants/constants.dart';

class McqExamScreen extends StatefulWidget {
  final String subject;

  const McqExamScreen({Key? key, required this.subject}) : super(key: key);

  @override
  State<McqExamScreen> createState() => _McqExamScreenState();
}

class _McqExamScreenState extends State<McqExamScreen> {
  late List<Question> _questions;
  // Maps question index to the selected option index
  final Map<int, int> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _questions = QuizData.getQuestions(widget.subject);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('SSC ${widget.subject} - Practice'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _questions.length,
        itemBuilder: (context, index) {
          final question = _questions[index];
          final selectedOption = _selectedAnswers[index];
          final isAnswered = selectedOption != null;

          return Card(
            margin: const EdgeInsets.only(bottom: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Q${index + 1}: ${question.text}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(question.options.length, (optIndex) {
                    Color buttonColor = Colors.white;
                    Color textColor = Colors.black87;
                    Color borderColor = Colors.grey[300]!;

                    if (isAnswered) {
                      if (optIndex == question.correctOptionIndex) {
                        // Correct answer is always green
                        buttonColor = Colors.green[100]!;
                        textColor = Colors.green[800]!;
                        borderColor = Colors.green;
                      } else if (optIndex == selectedOption) {
                        // User selected wrong answer
                        buttonColor = Colors.red[100]!;
                        textColor = Colors.red[800]!;
                        borderColor = Colors.red;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: InkWell(
                        onTap: isAnswered
                            ? null
                            : () {
                                setState(() {
                                  _selectedAnswers[index] = optIndex;
                                });
                              },
                        borderRadius: BorderRadius.circular(12),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: buttonColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor, width: 2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    question.options[optIndex],
                                    style: TextStyle(fontSize: 16, color: textColor, fontWeight: isAnswered ? FontWeight.bold : FontWeight.normal),
                                  ),
                                ),
                                if (isAnswered && optIndex == question.correctOptionIndex)
                                  const Icon(Icons.check_circle, color: Colors.green),
                                if (isAnswered && optIndex == selectedOption && optIndex != question.correctOptionIndex)
                                  const Icon(Icons.cancel, color: Colors.red),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
