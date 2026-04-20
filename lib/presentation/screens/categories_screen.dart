import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/language_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/learning_repository.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final LearningRepository _repository = LearningRepository();
  List<String> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is LanguagesLoaded && languageState.selectedLanguage != null) {
      final categories = await _repository.getCategories(languageState.selectedLanguage!.id);
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listener: (context, state) {
        if (state is LanguagesLoaded && state.selectedLanguage != null) {
          setState(() => _isLoading = true);
          _loadCategories();
        }
      },
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildCategoriesList(context),
    );
  }

  Widget _buildCategoriesList(BuildContext context) {
    final categoryIcons = {
      'Vocabulary': Icons.book,
      'Grammar': Icons.edit_note,
      'Phrases': Icons.chat_bubble,
      'Numbers': Icons.pin,
      'Greetings': Icons.waving_hand,
      'Nouns': Icons.category,
      'Verbs': Icons.directions_run,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Explore words by category',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            return _buildCategoryCard(
              context,
              category,
              categoryIcons[category] ?? Icons.folder,
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoryCard(BuildContext context, String category, IconData icon) {
    final colors = [
      AppTheme.primaryColor,
      Colors.orange,
      Colors.green,
      Colors.blue,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final color = colors[_categories.indexOf(category) % colors.length];

    return Card(
      child: InkWell(
        onTap: () => _showCategoryWords(context, category),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                category,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCategoryWords(BuildContext context, String category) async {
    final languageState = context.read<LanguageBloc>().state;
    if (languageState is! LanguagesLoaded || languageState.selectedLanguage == null) {
      return;
    }

    final words = await _repository.getWordsByCategory(
      languageState.selectedLanguage!.id,
      category,
    );

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    category,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  Text(
                    '${words.length} words',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: words.length,
                itemBuilder: (context, index) {
                  final word = words[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(word.word),
                      subtitle: Text(word.translation),
                      trailing: Text(
                        word.pronunciation,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}