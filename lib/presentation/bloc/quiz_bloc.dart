import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/learning_repository.dart';
import '../../domain/entities/quiz.dart';

abstract class QuizEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadQuizzes extends QuizEvent {
  final int languageId;
  LoadQuizzes(this.languageId);
  @override
  List<Object?> get props => [languageId];
}

class StartQuiz extends QuizEvent {
  final Quiz quiz;
  StartQuiz(this.quiz);
  @override
  List<Object?> get props => [quiz];
}

class AnswerQuestion extends QuizEvent {
  final int questionIndex;
  final String answer;
  AnswerQuestion(this.questionIndex, this.answer);
  @override
  List<Object?> get props => [questionIndex, answer];
}

class NextQuestion extends QuizEvent {}

class FinishQuiz extends QuizEvent {}

class ResetQuiz extends QuizEvent {}

abstract class QuizState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizzesLoaded extends QuizState {
  final List<Quiz> quizzes;
  QuizzesLoaded(this.quizzes);
  @override
  List<Object?> get props => [quizzes];
}

class QuizInProgress extends QuizState {
  final Quiz quiz;
  final int currentQuestionIndex;
  final Map<int, String> answers;
  final String? selectedAnswer;

  QuizInProgress({
    required this.quiz,
    required this.currentQuestionIndex,
    required this.answers,
    this.selectedAnswer,
  });

  @override
  List<Object?> get props => [quiz, currentQuestionIndex, answers, selectedAnswer];
}

class QuizCompleted extends QuizState {
  final Quiz quiz;
  final int score;
  final int totalQuestions;
  final Map<int, String> answers;

  QuizCompleted({
    required this.quiz,
    required this.score,
    required this.totalQuestions,
    required this.answers,
  });

  @override
  List<Object?> get props => [quiz, score, totalQuestions, answers];
}

class QuizError extends QuizState {
  final String message;
  QuizError(this.message);
  @override
  List<Object?> get props => [message];
}

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final LearningRepository _repository;

  QuizBloc(this._repository) : super(QuizInitial()) {
    on<LoadQuizzes>(_onLoadQuizzes);
    on<StartQuiz>(_onStartQuiz);
    on<AnswerQuestion>(_onAnswerQuestion);
    on<NextQuestion>(_onNextQuestion);
    on<FinishQuiz>(_onFinishQuiz);
    on<ResetQuiz>(_onResetQuiz);
  }

  Future<void> _onLoadQuizzes(LoadQuizzes event, Emitter<QuizState> emit) async {
    emit(QuizLoading());
    try {
      final quizzes = await _repository.getQuizzesByLanguage(event.languageId);
      emit(QuizzesLoaded(quizzes));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  void _onStartQuiz(StartQuiz event, Emitter<QuizState> emit) {
    emit(QuizInProgress(
      quiz: event.quiz,
      currentQuestionIndex: 0,
      answers: {},
    ));
  }

  void _onAnswerQuestion(AnswerQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is QuizInProgress) {
      final newAnswers = Map<int, String>.from(currentState.answers);
      newAnswers[event.questionIndex] = event.answer;
      emit(QuizInProgress(
        quiz: currentState.quiz,
        currentQuestionIndex: currentState.currentQuestionIndex,
        answers: newAnswers,
        selectedAnswer: event.answer,
      ));
    }
  }

  void _onNextQuestion(NextQuestion event, Emitter<QuizState> emit) {
    final currentState = state;
    if (currentState is QuizInProgress) {
      final nextIndex = currentState.currentQuestionIndex + 1;
      if (nextIndex < currentState.quiz.questions.length) {
        emit(QuizInProgress(
          quiz: currentState.quiz,
          currentQuestionIndex: nextIndex,
          answers: currentState.answers,
        ));
      } else {
        add(FinishQuiz());
      }
    }
  }

  Future<void> _onFinishQuiz(FinishQuiz event, Emitter<QuizState> emit) async {
    final currentState = state;
    if (currentState is QuizInProgress) {
      int score = 0;
      for (int i = 0; i < currentState.quiz.questions.length; i++) {
        final userAnswer = currentState.answers[i];
        if (userAnswer == currentState.quiz.questions[i].correctAnswer) {
          score++;
        }
      }

      await _repository.saveQuizResult(
        currentState.quiz.id,
        score,
        currentState.quiz.questions.length,
      );

      emit(QuizCompleted(
        quiz: currentState.quiz,
        score: score,
        totalQuestions: currentState.quiz.questions.length,
        answers: currentState.answers,
      ));
    }
  }

  void _onResetQuiz(ResetQuiz event, Emitter<QuizState> emit) {
    emit(QuizInitial());
  }
}