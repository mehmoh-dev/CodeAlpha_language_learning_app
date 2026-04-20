import 'package:equatable/equatable.dart';

class Quiz extends Equatable {
  final int id;
  final int languageId;
  final String title;
  final String category;
  final List<QuizQuestion> questions;
  final bool isCompleted;
  final int? score;
  final int? totalQuestions;

  const Quiz({
    required this.id,
    required this.languageId,
    required this.title,
    required this.category,
    this.questions = const [],
    this.isCompleted = false,
    this.score,
    this.totalQuestions,
  });

  Quiz copyWith({
    int? id,
    int? languageId,
    String? title,
    String? category,
    List<QuizQuestion>? questions,
    bool? isCompleted,
    int? score,
    int? totalQuestions,
  }) {
    return Quiz(
      id: id ?? this.id,
      languageId: languageId ?? this.languageId,
      title: title ?? this.title,
      category: category ?? this.category,
      questions: questions ?? this.questions,
      isCompleted: isCompleted ?? this.isCompleted,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
    );
  }

  @override
  List<Object?> get props => [id, languageId, title, category, questions, isCompleted, score, totalQuestions];
}

class QuizQuestion extends Equatable {
  final int id;
  final String question;
  final String correctAnswer;
  final List<String> options;
  final String? audioQuestion;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.correctAnswer,
    required this.options,
    this.audioQuestion,
  });

  @override
  List<Object?> get props => [id, question, correctAnswer, options, audioQuestion];
}