import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/lesson_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/word.dart';

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          if (!lesson.isCompleted)
            TextButton(
              onPressed: () {
                _completeLesson(context);
              },
              child: const Text(
                'Complete',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lesson.words.length,
        itemBuilder: (context, index) {
          return _buildWordCard(context, lesson.words[index], index);
        },
      ),
    );
  }

  void _completeLesson(BuildContext context) {
    context.read<LessonBloc>().add(CompleteLesson(lesson.id));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lesson completed!')),
    );
  }

  Widget _buildWordCard(BuildContext context, Word word, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ),
        title: Text(word.word, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(word.translation, style: Theme.of(context).textTheme.bodyMedium),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Pronunciation', word.pronunciation),
                const SizedBox(height: 8),
                if (word.example != null) ...[
                  _buildInfoRow('Example', word.example!),
                  const SizedBox(height: 8),
                ],
                _buildInfoRow('Category', word.category),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}