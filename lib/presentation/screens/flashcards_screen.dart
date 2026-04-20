import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language_bloc.dart';
import '../bloc/flashcard_bloc.dart';
import '../../core/theme/app_theme.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  void _loadFlashcards({String? category}) {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is LanguagesLoaded && languageState.selectedLanguage != null) {
      context.read<FlashcardBloc>().add(
            LoadFlashcards(languageState.selectedLanguage!.id, category: category),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listener: (context, state) {
        if (state is LanguagesLoaded && state.selectedLanguage != null) {
          context
              .read<FlashcardBloc>()
              .add(LoadFlashcards(state.selectedLanguage!.id));
        }
      },
      child: BlocBuilder<FlashcardBloc, FlashcardState>(
        builder: (context, state) {
          if (state is FlashcardLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is FlashcardsLoaded) {
            return _buildFlashcardView(context, state);
          }
          return const Center(child: Text('No flashcards available'));
        },
      ),
    );
  }

  Widget _buildFlashcardView(BuildContext context, FlashcardsLoaded state) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Card ${state.currentIndex + 1} of ${state.words.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shuffle),
                    onPressed: () {
                      context.read<FlashcardBloc>().add(ShuffleCards());
                    },
                    tooltip: 'Shuffle',
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _loadFlashcards(),
                    tooltip: 'Reload',
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              context.read<FlashcardBloc>().add(FlipCard());
            },
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity! < 0) {
                context.read<FlashcardBloc>().add(NextCard());
              } else if (details.primaryVelocity! > 0) {
                context.read<FlashcardBloc>().add(PreviousCard());
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildFlashcard(context, state),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavigationButton(
                context,
                icon: Icons.arrow_back_ios,
                onPressed: state.currentIndex > 0
                    ? () => context.read<FlashcardBloc>().add(PreviousCard())
                    : null,
              ),
              _buildMarkAsLearnedButton(context, state),
              _buildNavigationButton(
                context,
                icon: Icons.arrow_forward_ios,
                onPressed: state.currentIndex < state.words.length - 1
                    ? () => context.read<FlashcardBloc>().add(NextCard())
                    : null,
              ),
            ],
          ),
        ),
        _buildProgressIndicator(state),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildFlashcard(BuildContext context, FlashcardsLoaded state) {
    final word = state.currentWord;
    final showBack = state.isFlipped;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Card(
        key: ValueKey(showBack),
        elevation: 4,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!showBack) ...[
                Text(
                  word.word,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  word.pronunciation,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textSecondaryColor,
                        fontStyle: FontStyle.italic,
                      ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Tap to reveal',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ] else ...[
                Text(
                  word.translation,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  word.word,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                ),
                if (word.example != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    word.example!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButton(
    BuildContext context, {
    required IconData icon,
    VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: onPressed != null
            ? AppTheme.primaryColor.withValues(alpha: 0.1)
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: onPressed != null ? AppTheme.primaryColor : Colors.grey),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildMarkAsLearnedButton(BuildContext context, FlashcardsLoaded state) {
    return ElevatedButton.icon(
      onPressed: () {
        context.read<FlashcardBloc>().add(MarkCardAsLearned(state.currentWord.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marked as learned!')),
        );
      },
      icon: const Icon(Icons.check),
      label: const Text('Learned'),
    );
  }

  Widget _buildProgressIndicator(FlashcardsLoaded state) {
    final progress = (state.currentIndex + 1) / state.words.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: LinearProgressIndicator(
        value: progress,
        backgroundColor: Colors.grey.shade200,
        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}