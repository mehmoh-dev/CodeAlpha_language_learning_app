import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language_bloc.dart';
import '../bloc/quiz_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/quiz.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  void _loadQuizzes() {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is LanguagesLoaded && languageState.selectedLanguage != null) {
      context.read<QuizBloc>().add(LoadQuizzes(languageState.selectedLanguage!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listener: (context, state) {
        if (state is LanguagesLoaded && state.selectedLanguage != null) {
          context.read<QuizBloc>().add(LoadQuizzes(state.selectedLanguage!.id));
        }
      },
      child: BlocBuilder<QuizBloc, QuizState>(
        builder: (context, state) {
          if (state is QuizLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is QuizzesLoaded) {
            return _buildQuizzesList(context, state.quizzes);
          }
          if (state is QuizInProgress) {
            return _buildQuizQuestion(context, state);
          }
          if (state is QuizCompleted) {
            return _buildQuizResults(context, state);
          }
          return const Center(child: Text('No quizzes available'));
        },
      ),
    );
  }

  Widget _buildQuizzesList(BuildContext context, List<Quiz> quizzes) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: quizzes.length,
      itemBuilder: (context, index) {
        return _buildQuizCard(context, quizzes[index]);
      },
    );
  }

  Widget _buildQuizCard(BuildContext context, Quiz quiz) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          context.read<QuizBloc>().add(StartQuiz(quiz));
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
                  color: quiz.isCompleted
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  quiz.isCompleted ? Icons.check_circle : Icons.quiz,
                  color: quiz.isCompleted ? Colors.green : Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quiz.isCompleted
                          ? 'Score: ${quiz.score}/${quiz.totalQuestions}'
                          : '${quiz.questions.length} questions',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_arrow, color: AppTheme.primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizQuestion(BuildContext context, QuizInProgress state) {
    final question = state.quiz.questions[state.currentQuestionIndex];
    final totalQuestions = state.quiz.questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  context.read<QuizBloc>().add(ResetQuiz());
                },
              ),
              Text(
                'Question ${state.currentQuestionIndex + 1}/$totalQuestions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 24),
          LinearProgressIndicator(
            value: (state.currentQuestionIndex + 1) / totalQuestions,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 32),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    question.question,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ...question.options.map((option) => _buildOptionButton(context, option, state)),
                  const SizedBox(height: 24),
                  if (state.selectedAnswer != null)
                    ElevatedButton(
                      onPressed: () {
                        context.read<QuizBloc>().add(NextQuestion());
                      },
                      child: Text(
                        state.currentQuestionIndex < totalQuestions - 1
                            ? 'Next Question'
                            : 'Finish Quiz',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(BuildContext context, String option, QuizInProgress state) {
    final isSelected = state.selectedAnswer == option;
    final currentQuestion = state.quiz.questions[state.currentQuestionIndex];
    final isCorrect = currentQuestion.correctAnswer == option;
    final showResult = state.selectedAnswer != null;

    Color? backgroundColor;
    Color? borderColor;

    if (showResult) {
      if (isCorrect) {
        backgroundColor = Colors.green.withValues(alpha: 0.1);
        borderColor = Colors.green;
      } else if (isSelected) {
        backgroundColor = Colors.red.withValues(alpha: 0.1);
        borderColor = Colors.red;
      }
    } else if (isSelected) {
      backgroundColor = AppTheme.primaryColor.withValues(alpha: 0.1);
      borderColor = AppTheme.primaryColor;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: state.selectedAnswer == null
            ? () {
                context.read<QuizBloc>().add(AnswerQuestion(state.currentQuestionIndex, option));
              }
            : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(color: borderColor ?? Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            option,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: borderColor,
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizResults(BuildContext context, QuizCompleted state) {
    final percentage = (state.score / state.totalQuestions * 100).round();
    final isPassing = percentage >= 70;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPassing ? Icons.celebration : Icons.sentiment_dissatisfied,
              size: 80,
              color: isPassing ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 24),
            Text(
              isPassing ? 'Great Job!' : 'Keep Practicing!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Your Score: ${state.score}/${state.totalQuestions}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '$percentage%',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: isPassing ? Colors.green : Colors.orange,
                  ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                context.read<QuizBloc>().add(ResetQuiz());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}