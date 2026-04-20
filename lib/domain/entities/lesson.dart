import 'package:equatable/equatable.dart';
import 'word.dart';

class Lesson extends Equatable {
  final int id;
  final int languageId;
  final String title;
  final String description;
  final String category;
  final int order;
  final List<Word> words;
  final bool isCompleted;

  const Lesson({
    required this.id,
    required this.languageId,
    required this.title,
    required this.description,
    required this.category,
    required this.order,
    this.words = const [],
    this.isCompleted = false,
  });

  Lesson copyWith({
    int? id,
    int? languageId,
    String? title,
    String? description,
    String? category,
    int? order,
    List<Word>? words,
    bool? isCompleted,
  }) {
    return Lesson(
      id: id ?? this.id,
      languageId: languageId ?? this.languageId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      order: order ?? this.order,
      words: words ?? this.words,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [id, languageId, title, description, category, order, words, isCompleted];
}