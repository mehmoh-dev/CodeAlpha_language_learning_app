import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language_bloc.dart';
import '../bloc/lesson_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/lesson.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  void _loadLessons() {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is LanguagesLoaded && languageState.selectedLanguage != null) {
      context.read<LessonBloc>().add(LoadLessons(languageState.selectedLanguage!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listener: (context, state) {
        if (state is LanguagesLoaded && state.selectedLanguage != null) {
          context.read<LessonBloc>().add(LoadLessons(state.selectedLanguage!.id));
        }
      },
      child: BlocBuilder<LessonBloc, LessonState>(
        builder: (context, state) {
          if (state is LessonLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is LessonsLoaded) {
            return _buildLessonsList(context, state.lessons);
          }
          return const Center(child: Text('No lessons available'));
        },
      ),
    );
  }

  Widget _buildLessonsList(BuildContext context, List<Lesson> lessons) {
    final groupedLessons = <String, List<Lesson>>{};
    for (final lesson in lessons) {
      groupedLessons.putIfAbsent(lesson.category, () => []).add(lesson);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedLessons.length,
      itemBuilder: (context, index) {
        final category = groupedLessons.keys.elementAt(index);
        final categoryLessons = groupedLessons[category]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                category,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            ...categoryLessons.map((lesson) => _buildLessonCard(context, lesson)),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildLessonCard(BuildContext context, Lesson lesson) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LessonDetailScreen(lesson: lesson),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: lesson.isCompleted
                      ? Colors.green.withValues(alpha: 0.1)
                      : AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  lesson.isCompleted ? Icons.check_circle : Icons.play_arrow,
                  color: lesson.isCompleted ? Colors.green : AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${lesson.words.length} words',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (lesson.isCompleted)
                const Icon(Icons.check_circle, color: Colors.green, size: 20)
              else
                const Icon(Icons.chevron_right, color: AppTheme.textSecondaryColor),
            ],
          ),
        ),
      ),
    );
  }
}