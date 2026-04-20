import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/learning_repository.dart';
import '../../domain/entities/language.dart';

abstract class LanguageEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadLanguages extends LanguageEvent {}

class SelectLanguage extends LanguageEvent {
  final Language language;
  SelectLanguage(this.language);
  @override
  List<Object?> get props => [language];
}

abstract class LanguageState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LanguageInitial extends LanguageState {}

class LanguageLoading extends LanguageState {}

class LanguagesLoaded extends LanguageState {
  final List<Language> languages;
  final Language? selectedLanguage;
  LanguagesLoaded(this.languages, {this.selectedLanguage});
  @override
  List<Object?> get props => [languages, selectedLanguage];
}

class LanguageError extends LanguageState {
  final String message;
  LanguageError(this.message);
  @override
  List<Object?> get props => [message];
}

class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  final LearningRepository _repository;

  LanguageBloc(this._repository) : super(LanguageInitial()) {
    on<LoadLanguages>(_onLoadLanguages);
    on<SelectLanguage>(_onSelectLanguage);
  }

  Future<void> _onLoadLanguages(LoadLanguages event, Emitter<LanguageState> emit) async {
    emit(LanguageLoading());
    try {
      final languages = await _repository.getLanguages();
      emit(LanguagesLoaded(languages, selectedLanguage: languages.isNotEmpty ? languages.first : null));
    } catch (e) {
      emit(LanguageError(e.toString()));
    }
  }

  void _onSelectLanguage(SelectLanguage event, Emitter<LanguageState> emit) {
    final currentState = state;
    if (currentState is LanguagesLoaded) {
      emit(LanguagesLoaded(currentState.languages, selectedLanguage: event.language));
    }
  }
}