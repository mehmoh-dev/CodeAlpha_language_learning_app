import 'package:equatable/equatable.dart';

class UserProgress extends Equatable {
  final int id;
  final int languageId;
  final int lessonsCompleted;
  final int wordsLearned;
  final int quizzesTaken;
  final double averageScore;
  final int streakDays;
  final DateTime lastActivity;

  const UserProgress({
    required this.id,
    required this.languageId,
    this.lessonsCompleted = 0,
    this.wordsLearned = 0,
    this.quizzesTaken = 0,
    this.averageScore = 0.0,
    this.streakDays = 0,
    required this.lastActivity,
  });

  UserProgress copyWith({
    int? id,
    int? languageId,
    int? lessonsCompleted,
    int? wordsLearned,
    int? quizzesTaken,
    double? averageScore,
    int? streakDays,
    DateTime? lastActivity,
  }) {
    return UserProgress(
      id: id ?? this.id,
      languageId: languageId ?? this.languageId,
      lessonsCompleted: lessonsCompleted ?? this.lessonsCompleted,
      wordsLearned: wordsLearned ?? this.wordsLearned,
      quizzesTaken: quizzesTaken ?? this.quizzesTaken,
      averageScore: averageScore ?? this.averageScore,
      streakDays: streakDays ?? this.streakDays,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }

  @override
  List<Object?> get props => [id, languageId, lessonsCompleted, wordsLearned, quizzesTaken, averageScore, streakDays, lastActivity];
}