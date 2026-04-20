import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language_bloc.dart';
import '../bloc/lesson_bloc.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/flashcard_bloc.dart';
import '../../domain/entities/language.dart';
import 'home_screen.dart';
import 'lessons_screen.dart';
import 'flashcards_screen.dart';
import 'quiz_screen.dart';
import 'categories_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    LessonsScreen(),
    FlashcardsScreen(),
    QuizScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is LanguagesLoaded && languageState.selectedLanguage != null) {
      final langId = languageState.selectedLanguage!.id;
      context.read<LanguageBloc>().add(LoadLanguages());
      context.read<LessonBloc>().add(LoadLessons(langId));
      context.read<FlashcardBloc>().add(LoadFlashcards(langId));
      context.read<QuizBloc>().add(LoadQuizzes(langId));
    }
  }

  void selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listener: (context, state) {
        if (state is LanguagesLoaded && state.selectedLanguage != null) {
          final langId = state.selectedLanguage!.id;
          context.read<LessonBloc>().add(LoadLessons(langId));
          context.read<FlashcardBloc>().add(LoadFlashcards(langId));
          context.read<QuizBloc>().add(LoadQuizzes(langId));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getTitle()),
          actions: _buildAppBarActions(),
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: selectTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book),
              label: 'Lessons',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.style_outlined),
              activeIcon: Icon(Icons.style),
              label: 'Flashcards',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.quiz_outlined),
              activeIcon: Icon(Icons.quiz),
              label: 'Quiz',
            ),
          ],
        ),
        drawer: _buildDrawer(),
      ),
    );
  }

  String _getTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'LinguaLearn';
      case 1:
        return 'Lessons';
      case 2:
        return 'Flashcards';
      case 3:
        return 'Quiz';
      default:
        return 'LinguaLearn';
    }
  }

  List<Widget>? _buildAppBarActions() {
    if (_selectedIndex == 0) {
      return [
        PopupMenuButton<Language>(
          icon: const Icon(Icons.language),
          tooltip: 'Change Language',
          onSelected: (language) {
            context.read<LanguageBloc>().add(SelectLanguage(language));
          },
          itemBuilder: (context) {
            final state = context.read<LanguageBloc>().state;
            if (state is LanguagesLoaded) {
              return state.languages
                  .map((lang) => PopupMenuItem<Language>(
                        value: lang,
                        child: Row(
                          children: [
                            Text(lang.flag, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text(lang.name),
                            if (lang == state.selectedLanguage)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(Icons.check, size: 16),
                              ),
                          ],
                        ),
                      ))
                  .toList();
            }
            return [];
          },
        ),
      ];
    }
    return null;
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: BlocBuilder<LanguageBloc, LanguageState>(
              builder: (context, state) {
                if (state is LanguagesLoaded && state.selectedLanguage != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        state.selectedLanguage!.flag,
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.selectedLanguage!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Categories'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoriesScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              _showSettings(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              _showAbout(context);
            },
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: const Text('Settings coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About LinguaLearn'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('LinguaLearn is an interactive language learning app designed to help you master vocabulary, grammar, and phrases in your target language.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}