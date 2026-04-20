import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../domain/entities/language.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/quiz.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lingua_learn.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE languages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        flag TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language_id INTEGER NOT NULL,
        word TEXT NOT NULL,
        translation TEXT NOT NULL,
        pronunciation TEXT NOT NULL,
        audio_path TEXT,
        category TEXT NOT NULL,
        example TEXT,
        is_learned INTEGER DEFAULT 0,
        FOREIGN KEY (language_id) REFERENCES languages (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE lessons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        lesson_order INTEGER NOT NULL,
        is_completed INTEGER DEFAULT 0,
        FOREIGN KEY (language_id) REFERENCES languages (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE lesson_words (
        lesson_id INTEGER NOT NULL,
        word_id INTEGER NOT NULL,
        PRIMARY KEY (lesson_id, word_id),
        FOREIGN KEY (lesson_id) REFERENCES lessons (id),
        FOREIGN KEY (word_id) REFERENCES words (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE quizzes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0,
        score INTEGER,
        total_questions INTEGER,
        FOREIGN KEY (language_id) REFERENCES languages (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quiz_id INTEGER NOT NULL,
        question TEXT NOT NULL,
        correct_answer TEXT NOT NULL,
        option1 TEXT NOT NULL,
        option2 TEXT NOT NULL,
        option3 TEXT NOT NULL,
        option4 TEXT NOT NULL,
        audio_question TEXT,
        FOREIGN KEY (quiz_id) REFERENCES quizzes (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE user_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        language_id INTEGER NOT NULL,
        lessons_completed INTEGER DEFAULT 0,
        words_learned INTEGER DEFAULT 0,
        quizzes_taken INTEGER DEFAULT 0,
        average_score REAL DEFAULT 0.0,
        streak_days INTEGER DEFAULT 0,
        last_activity TEXT NOT NULL,
        FOREIGN KEY (language_id) REFERENCES languages (id)
      )
    ''');

    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // Languages
    await db.insert('languages', {'name': 'Spanish', 'code': 'es', 'flag': '🇪🇸'});
    await db.insert('languages', {'name': 'French', 'code': 'fr', 'flag': '🇫🇷'});
    await db.insert('languages', {'name': 'German', 'code': 'de', 'flag': '🇩🇪'});
    await db.insert('languages', {'name': 'Japanese', 'code': 'ja', 'flag': '🇯🇵'});

    // Spanish Words
    final spanishWords = [
      {'language_id': 1, 'word': 'Hola', 'translation': 'Hello', 'pronunciation': 'OH-lah', 'category': 'Vocabulary', 'example': 'Hola, ¿cómo estás?'},
      {'language_id': 1, 'word': 'Adiós', 'translation': 'Goodbye', 'pronunciation': 'ah-DYOHS', 'category': 'Vocabulary', 'example': 'Adiós, hasta mañana'},
      {'language_id': 1, 'word': 'Gracias', 'translation': 'Thank you', 'pronunciation': 'GRAH-syahs', 'category': 'Vocabulary', 'example': 'Muchas gracias'},
      {'language_id': 1, 'word': 'Por favor', 'translation': 'Please', 'pronunciation': 'por fah-VOR', 'category': 'Vocabulary', 'example': 'Por favor, pásame la sal'},
      {'language_id': 1, 'word': 'Sí', 'translation': 'Yes', 'pronunciation': 'see', 'category': 'Vocabulary', 'example': 'Sí, quiero'},
      {'language_id': 1, 'word': 'No', 'translation': 'No', 'pronunciation': 'noh', 'category': 'Vocabulary', 'example': 'No, gracias'},
      {'language_id': 1, 'word': 'Buenos días', 'translation': 'Good morning', 'pronunciation': 'BWEH-nohs DEE-ahs', 'category': 'Greetings', 'example': 'Buenos días, señora'},
      {'language_id': 1, 'word': 'Buenas noches', 'translation': 'Good night', 'pronunciation': 'BWEH-nahs NOH-chehs', 'category': 'Greetings', 'example': 'Buenas noches, dulces sueños'},
      {'language_id': 1, 'word': '¿Cómo estás?', 'translation': 'How are you?', 'pronunciation': 'koh-MOH ehs-TAHS', 'category': 'Phrases', 'example': 'Hola, ¿cómo estás hoy?'},
      {'language_id': 1, 'word': 'Me llamo', 'translation': 'My name is', 'pronunciation': 'meh YAH-moh', 'category': 'Phrases', 'example': 'Me llamo María'},
      {'language_id': 1, 'word': 'Uno', 'translation': 'One', 'pronunciation': 'OO-noh', 'category': 'Numbers'},
      {'language_id': 1, 'word': 'Dos', 'translation': 'Two', 'pronunciation': 'dohs', 'category': 'Numbers'},
      {'language_id': 1, 'word': 'Tres', 'translation': 'Three', 'pronunciation': 'trehs', 'category': 'Numbers'},
      {'language_id': 1, 'word': 'Cuatro', 'translation': 'Four', 'pronunciation': 'KWAH-troh', 'category': 'Numbers'},
      {'language_id': 1, 'word': 'Cinco', 'translation': 'Five', 'pronunciation': 'SEEN-koh', 'category': 'Numbers'},
      {'language_id': 1, 'word': 'El agua', 'translation': 'Water', 'pronunciation': 'ehl AH-gwah', 'category': 'Nouns', 'example': 'Necesito agua'},
      {'language_id': 1, 'word': 'La comida', 'translation': 'Food', 'pronunciation': 'lah koh-MEE-dah', 'category': 'Nouns', 'example': 'La comida está deliciosa'},
      {'language_id': 1, 'word': 'La casa', 'translation': 'House', 'pronunciation': 'lah KAH-sah', 'category': 'Nouns', 'example': 'Mi casa es grande'},
      {'language_id': 1, 'word': 'Comer', 'translation': 'To eat', 'pronunciation': 'koh-MEHR', 'category': 'Verbs', 'example': 'Quiero comer'},
      {'language_id': 1, 'word': 'Beber', 'translation': 'To drink', 'pronunciation': 'beh-BEHR', 'category': 'Verbs', 'example': 'Voy a beber agua'},
    ];

    for (final word in spanishWords) {
      await db.insert('words', word);
    }

    // Spanish Lessons
    await db.insert('lessons', {'language_id': 1, 'title': 'Basic Greetings', 'description': 'Learn essential greeting phrases', 'category': 'Greetings', 'lesson_order': 1});
    await db.insert('lessons', {'language_id': 1, 'title': 'Numbers 1-5', 'description': 'Count from 1 to 5', 'category': 'Numbers', 'lesson_order': 2});
    await db.insert('lessons', {'language_id': 1, 'title': 'Essential Words', 'description': 'Common everyday words', 'category': 'Vocabulary', 'lesson_order': 3});

    // Lesson-Word associations
    await db.insert('lesson_words', {'lesson_id': 1, 'word_id': 1});
    await db.insert('lesson_words', {'lesson_id': 1, 'word_id': 7});
    await db.insert('lesson_words', {'lesson_id': 1, 'word_id': 8});
    await db.insert('lesson_words', {'lesson_id': 1, 'word_id': 9});
    await db.insert('lesson_words', {'lesson_id': 2, 'word_id': 11});
    await db.insert('lesson_words', {'lesson_id': 2, 'word_id': 12});
    await db.insert('lesson_words', {'lesson_id': 2, 'word_id': 13});
    await db.insert('lesson_words', {'lesson_id': 2, 'word_id': 14});
    await db.insert('lesson_words', {'lesson_id': 2, 'word_id': 15});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 1});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 2});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 3});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 4});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 5});
    await db.insert('lesson_words', {'lesson_id': 3, 'word_id': 6});

    // Spanish Quizzes
    await db.insert('quizzes', {'language_id': 1, 'title': 'Basic Greetings Quiz', 'category': 'Greetings'});
    await db.insert('quizzes', {'language_id': 1, 'title': 'Numbers Quiz', 'category': 'Numbers'});

    // Quiz Questions
    await db.insert('quiz_questions', {'quiz_id': 1, 'question': 'What does "Hola" mean?', 'correct_answer': 'Hello', 'option1': 'Hello', 'option2': 'Goodbye', 'option3': 'Thank you', 'option4': 'Please'});
    await db.insert('quiz_questions', {'quiz_id': 1, 'question': 'What does "Buenos días" mean?', 'correct_answer': 'Good morning', 'option1': 'Good morning', 'option2': 'Good night', 'option3': 'Good evening', 'option4': 'Good day'});
    await db.insert('quiz_questions', {'quiz_id': 1, 'question': 'What does "Gracias" mean?', 'correct_answer': 'Thank you', 'option1': 'Please', 'option2': 'Thank you', 'option3': 'Sorry', 'option4': 'Hello'});
    await db.insert('quiz_questions', {'quiz_id': 2, 'question': 'What is "Uno"?', 'correct_answer': 'One', 'option1': 'One', 'option2': 'Two', 'option3': 'Three', 'option4': 'Four'});
    await db.insert('quiz_questions', {'quiz_id': 2, 'question': 'What is "Tres"?', 'correct_answer': 'Three', 'option1': 'Two', 'option2': 'Three', 'option3': 'Four', 'option4': 'Five'});

    // User Progress
    await db.insert('user_progress', {'language_id': 1, 'last_activity': DateTime.now().toIso8601String()});
  }

  // Language operations
  Future<List<Language>> getLanguages() async {
    final db = await database;
    final result = await db.query('languages');
    return result.map((map) => Language(
      id: map['id'] as int,
      name: map['name'] as String,
      code: map['code'] as String,
      flag: map['flag'] as String,
    )).toList();
  }

  // Word operations
  Future<List<Word>> getWordsByLanguage(int languageId) async {
    final db = await database;
    final result = await db.query('words', where: 'language_id = ?', whereArgs: [languageId]);
    return result.map((map) => Word(
      id: map['id'] as int,
      languageId: map['language_id'] as int,
      word: map['word'] as String,
      translation: map['translation'] as String,
      pronunciation: map['pronunciation'] as String,
      audioPath: map['audio_path'] as String?,
      category: map['category'] as String,
      example: map['example'] as String?,
      isLearned: (map['is_learned'] as int) == 1,
    )).toList();
  }

  Future<List<Word>> getWordsByCategory(int languageId, String category) async {
    final db = await database;
    final result = await db.query('words', where: 'language_id = ? AND category = ?', whereArgs: [languageId, category]);
    return result.map((map) => Word(
      id: map['id'] as int,
      languageId: map['language_id'] as int,
      word: map['word'] as String,
      translation: map['translation'] as String,
      pronunciation: map['pronunciation'] as String,
      audioPath: map['audio_path'] as String?,
      category: map['category'] as String,
      example: map['example'] as String?,
      isLearned: (map['is_learned'] as int) == 1,
    )).toList();
  }

  Future<void> markWordAsLearned(int wordId) async {
    final db = await database;
    await db.update('words', {'is_learned': 1}, where: 'id = ?', whereArgs: [wordId]);
  }

  // Lesson operations
  Future<List<Lesson>> getLessonsByLanguage(int languageId) async {
    final db = await database;
    final result = await db.query('lessons', where: 'language_id = ?', whereArgs: [languageId], orderBy: 'lesson_order');
    
    List<Lesson> lessons = [];
    for (final map in result) {
      final lessonId = map['id'] as int;
      final words = await _getWordsForLesson(lessonId);
      
      lessons.add(Lesson(
        id: lessonId,
        languageId: map['language_id'] as int,
        title: map['title'] as String,
        description: map['description'] as String,
        category: map['category'] as String,
        order: map['lesson_order'] as int,
        words: words,
        isCompleted: (map['is_completed'] as int) == 1,
      ));
    }
    return lessons;
  }

  Future<List<Word>> _getWordsForLesson(int lessonId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT w.* FROM words w
      INNER JOIN lesson_words lw ON w.id = lw.word_id
      WHERE lw.lesson_id = ?
    ''', [lessonId]);
    
    return result.map((map) => Word(
      id: map['id'] as int,
      languageId: map['language_id'] as int,
      word: map['word'] as String,
      translation: map['translation'] as String,
      pronunciation: map['pronunciation'] as String,
      audioPath: map['audio_path'] as String?,
      category: map['category'] as String,
      example: map['example'] as String?,
      isLearned: (map['is_learned'] as int) == 1,
    )).toList();
  }

  Future<void> markLessonAsCompleted(int lessonId) async {
    final db = await database;
    await db.update('lessons', {'is_completed': 1}, where: 'id = ?', whereArgs: [lessonId]);
  }

  // Quiz operations
  Future<List<Quiz>> getQuizzesByLanguage(int languageId) async {
    final db = await database;
    final result = await db.query('quizzes', where: 'language_id = ?', whereArgs: [languageId]);
    
    List<Quiz> quizzes = [];
    for (final map in result) {
      final quizId = map['id'] as int;
      final questions = await _getQuestionsForQuiz(quizId);
      
      quizzes.add(Quiz(
        id: quizId,
        languageId: map['language_id'] as int,
        title: map['title'] as String,
        category: map['category'] as String,
        questions: questions,
        isCompleted: (map['is_completed'] as int) == 1,
        score: map['score'] as int?,
        totalQuestions: map['total_questions'] as int?,
      ));
    }
    return quizzes;
  }

  Future<List<QuizQuestion>> _getQuestionsForQuiz(int quizId) async {
    final db = await database;
    final result = await db.query('quiz_questions', where: 'quiz_id = ?', whereArgs: [quizId]);
    
    return result.map((map) => QuizQuestion(
      id: map['id'] as int,
      question: map['question'] as String,
      correctAnswer: map['correct_answer'] as String,
      options: [
        map['option1'] as String,
        map['option2'] as String,
        map['option3'] as String,
        map['option4'] as String,
      ],
    )).toList();
  }

  Future<void> saveQuizResult(int quizId, int score, int totalQuestions) async {
    final db = await database;
    await db.update(
      'quizzes',
      {'is_completed': 1, 'score': score, 'total_questions': totalQuestions},
      where: 'id = ?',
      whereArgs: [quizId],
    );
  }

  // Categories
  Future<List<String>> getCategories(int languageId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT DISTINCT category FROM words WHERE language_id = ?
    ''', [languageId]);
    return result.map((map) => map['category'] as String).toList();
  }

  // User Progress
  Future<Map<String, dynamic>?> getUserProgress(int languageId) async {
    final db = await database;
    final result = await db.query('user_progress', where: 'language_id = ?', whereArgs: [languageId]);
    if (result.isEmpty) return null;
    return result.first;
  }

  Future<void> updateUserProgress(int languageId, Map<String, dynamic> updates) async {
    final db = await database;
    await db.update('user_progress', updates, where: 'language_id = ?', whereArgs: [languageId]);
  }
}