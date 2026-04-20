import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/learning_repository.dart';
import '../../domain/entities/word.dart';

abstract class FlashcardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadFlashcards extends FlashcardEvent {
  final int languageId;
  final String? category;
  LoadFlashcards(this.languageId, {this.category});
  @override
  List<Object?> get props => [languageId, category];
}

class NextCard extends FlashcardEvent {}

class PreviousCard extends FlashcardEvent {}

class FlipCard extends FlashcardEvent {}

class MarkCardAsLearned extends FlashcardEvent {
  final int wordId;
  MarkCardAsLearned(this.wordId);
  @override
  List<Object?> get props => [wordId];
}

class ShuffleCards extends FlashcardEvent {}

abstract class FlashcardState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FlashcardInitial extends FlashcardState {}

class FlashcardLoading extends FlashcardState {}

class FlashcardsLoaded extends FlashcardState {
  final List<Word> words;
  final int currentIndex;
  final bool isFlipped;

  FlashcardsLoaded({
    required this.words,
    this.currentIndex = 0,
    this.isFlipped = false,
  });

  Word get currentWord => words[currentIndex];

  @override
  List<Object?> get props => [words, currentIndex, isFlipped];
}

class FlashcardError extends FlashcardState {
  final String message;
  FlashcardError(this.message);
  @override
  List<Object?> get props => [message];
}

class FlashcardBloc extends Bloc<FlashcardEvent, FlashcardState> {
  final LearningRepository _repository;

  FlashcardBloc(this._repository) : super(FlashcardInitial()) {
    on<LoadFlashcards>(_onLoadFlashcards);
    on<NextCard>(_onNextCard);
    on<PreviousCard>(_onPreviousCard);
    on<FlipCard>(_onFlipCard);
    on<MarkCardAsLearned>(_onMarkCardAsLearned);
    on<ShuffleCards>(_onShuffleCards);
  }

  Future<void> _onLoadFlashcards(LoadFlashcards event, Emitter<FlashcardState> emit) async {
    emit(FlashcardLoading());
    try {
      List<Word> words;
      if (event.category != null) {
        words = await _repository.getWordsByCategory(event.languageId, event.category!);
      } else {
        words = await _repository.getWordsByLanguage(event.languageId);
      }
      words.shuffle();
      emit(FlashcardsLoaded(words: words));
    } catch (e) {
      emit(FlashcardError(e.toString()));
    }
  }

  void _onNextCard(NextCard event, Emitter<FlashcardState> emit) {
    final currentState = state;
    if (currentState is FlashcardsLoaded) {
      if (currentState.currentIndex < currentState.words.length - 1) {
        emit(FlashcardsLoaded(
          words: currentState.words,
          currentIndex: currentState.currentIndex + 1,
          isFlipped: false,
        ));
      }
    }
  }

  void _onPreviousCard(PreviousCard event, Emitter<FlashcardState> emit) {
    final currentState = state;
    if (currentState is FlashcardsLoaded) {
      if (currentState.currentIndex > 0) {
        emit(FlashcardsLoaded(
          words: currentState.words,
          currentIndex: currentState.currentIndex - 1,
          isFlipped: false,
        ));
      }
    }
  }

  void _onFlipCard(FlipCard event, Emitter<FlashcardState> emit) {
    final currentState = state;
    if (currentState is FlashcardsLoaded) {
      emit(FlashcardsLoaded(
        words: currentState.words,
        currentIndex: currentState.currentIndex,
        isFlipped: !currentState.isFlipped,
      ));
    }
  }

  Future<void> _onMarkCardAsLearned(MarkCardAsLearned event, Emitter<FlashcardState> emit) async {
    await _repository.markWordAsLearned(event.wordId);
  }

  void _onShuffleCards(ShuffleCards event, Emitter<FlashcardState> emit) {
    final currentState = state;
    if (currentState is FlashcardsLoaded) {
      final shuffledWords = List<Word>.from(currentState.words)..shuffle();
      emit(FlashcardsLoaded(
        words: shuffledWords,
        currentIndex: 0,
        isFlipped: false,
      ));
    }
  }
}