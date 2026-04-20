import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/learning_repository.dart';
import 'presentation/bloc/language_bloc.dart';
import 'presentation/bloc/lesson_bloc.dart';
import 'presentation/bloc/quiz_bloc.dart';
import 'presentation/bloc/flashcard_bloc.dart';
import 'presentation/screens/main_navigation.dart';

void main() {
  runApp(const LinguaLearnApp());
}

class LinguaLearnApp extends StatelessWidget {
  const LinguaLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = LearningRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageBloc>(
          create: (_) => LanguageBloc(repository)..add(LoadLanguages()),
        ),
        BlocProvider<LessonBloc>(
          create: (_) => LessonBloc(repository),
        ),
        BlocProvider<QuizBloc>(
          create: (_) => QuizBloc(repository),
        ),
        BlocProvider<FlashcardBloc>(
          create: (_) => FlashcardBloc(repository),
        ),
      ],
      child: MaterialApp(
        title: 'LinguaLearn',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainNavigation(),
      ),
    );
  }
}