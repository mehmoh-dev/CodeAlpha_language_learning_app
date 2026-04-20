import 'package:equatable/equatable.dart';

class Word extends Equatable {
  final int id;
  final int languageId;
  final String word;
  final String translation;
  final String pronunciation;
  final String? audioPath;
  final String category;
  final String? example;
  final bool isLearned;

  const Word({
    required this.id,
    required this.languageId,
    required this.word,
    required this.translation,
    required this.pronunciation,
    this.audioPath,
    required this.category,
    this.example,
    this.isLearned = false,
  });

  Word copyWith({
    int? id,
    int? languageId,
    String? word,
    String? translation,
    String? pronunciation,
    String? audioPath,
    String? category,
    String? example,
    bool? isLearned,
  }) {
    return Word(
      id: id ?? this.id,
      languageId: languageId ?? this.languageId,
      word: word ?? this.word,
      translation: translation ?? this.translation,
      pronunciation: pronunciation ?? this.pronunciation,
      audioPath: audioPath ?? this.audioPath,
      category: category ?? this.category,
      example: example ?? this.example,
      isLearned: isLearned ?? this.isLearned,
    );
  }

  @override
  List<Object?> get props => [id, languageId, word, translation, pronunciation, audioPath, category, example, isLearned];
}