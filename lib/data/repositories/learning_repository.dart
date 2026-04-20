import '../database/database_helper.dart';
import '../../domain/entities/language.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/quiz.dart';

class LearningRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Language>> getLanguages() => _db.getLanguages();

  Future<List<Word>> getWordsByLanguage(int languageId) => _db.getWordsByLanguage(languageId);

  Future<List<Word>> getWordsByCategory(int languageId, String category) => _db.getWordsByCategory(languageId, category);

  Future<void> markWordAsLearned(int wordId) => _db.markWordAsLearned(wordId);

  Future<List<Lesson>> getLessonsByLanguage(int languageId) => _db.getLessonsByLanguage(languageId);

  Future<void> markLessonAsCompleted(int lessonId) => _db.markLessonAsCompleted(lessonId);

  Future<List<Quiz>> getQuizzesByLanguage(int languageId) => _db.getQuizzesByLanguage(languageId);

  Future<void> saveQuizResult(int quizId, int score, int totalQuestions) => _db.saveQuizResult(quizId, score, totalQuestions);

  Future<List<String>> getCategories(int languageId) => _db.getCategories(languageId);

  Future<Map<String, dynamic>?> getUserProgress(int languageId) => _db.getUserProgress(languageId);

  Future<void> updateUserProgress(int languageId, Map<String, dynamic> updates) => _db.updateUserProgress(languageId, updates);
}