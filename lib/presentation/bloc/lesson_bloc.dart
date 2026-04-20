import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/learning_repository.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/word.dart';

abstract class LessonEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadLessons extends LessonEvent {
  final int languageId;
  LoadLessons(this.languageId);
  @override
  List<Object?> get props => [languageId];
}

class LoadLessonWords extends LessonEvent {
  final Lesson lesson;
  LoadLessonWords(this.lesson);
  @override
  List<Object?> get props => [lesson];
}

class CompleteLesson extends LessonEvent {
  final int lessonId;
  CompleteLesson(this.lessonId);
  @override
  List<Object?> get props => [lessonId];
}

class MarkWordAsLearned extends LessonEvent {
  final int wordId;
  MarkWordAsLearned(this.wordId);
  @override
  List<Object?> get props => [wordId];
}

abstract class LessonState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LessonInitial extends LessonState {}

class LessonLoading extends LessonState {}

class LessonsLoaded extends LessonState {
  final List<Lesson> lessons;
  LessonsLoaded(this.lessons);
  @override
  List<Object?> get props => [lessons];
}

class LessonWordsLoaded extends LessonState {
  final Lesson lesson;
  final List<Word> words;
  LessonWordsLoaded(this.lesson, this.words);
  @override
  List<Object?> get props => [lesson, words];
}

class LessonError extends LessonState {
  final String message;
  LessonError(this.message);
  @override
  List<Object?> get props => [message];
}

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final LearningRepository _repository;
  int? _currentLanguageId;

  LessonBloc(this._repository) : super(LessonInitial()) {
    on<LoadLessons>(_onLoadLessons);
    on<CompleteLesson>(_onCompleteLesson);
  }

  Future<void> _onLoadLessons(LoadLessons event, Emitter<LessonState> emit) async {
    emit(LessonLoading());
    _currentLanguageId = event.languageId;
    try {
      final lessons = await _repository.getLessonsByLanguage(event.languageId);
      emit(LessonsLoaded(lessons));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onCompleteLesson(CompleteLesson event, Emitter<LessonState> emit) async {
    try {
      await _repository.markLessonAsCompleted(event.lessonId);
      if (_currentLanguageId != null) {
        final lessons = await _repository.getLessonsByLanguage(_currentLanguageId!);
        emit(LessonsLoaded(lessons));
      }
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }
}