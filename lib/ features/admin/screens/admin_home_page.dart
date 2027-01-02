import 'dart:async';
import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/ network/api_client.dart';
import '../../../ core/ network/api_configuration.dart';
import '../../../shared/models/book.dart';
import '../../../shared/services/library_catalog_store.dart';
import '../../../shared/services/library_catalog_repository.dart';
import '../widgets/admin_shell.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final _searchController = TextEditingController();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _pageHorizontalController = ScrollController();
  final _tableHorizontalController = ScrollController();
  LibraryCatalogRepository? _catalogRepository;
  bool _isSavingBook = false;
  bool _isSavingCategory = false;
  Timer? _searchDebounce;
  List<Book>? _serverSearchResults;
  int _searchRequestId = 0;

  List<String> get categories => LibraryCatalogStore.instance.categories;
  List<Book> get books => LibraryCatalogStore.instance.books;
  String selectedCategory = '';
  String searchQuery = '';
  int? editingId;

  @override
  void initState() {
    super.initState();
    _catalogRepository = LibraryCatalogRepository.fromConfiguration();
    if (_catalogRepository == null) {
      LibraryCatalogStore.instance
          .setError(ApiConfiguration.configurationError);
      LibraryCatalogStore.instance
          .setCategoriesError(ApiConfiguration.configurationError);
    } else {
      _loadCatalog();
    }
    LibraryCatalogStore.instance.booksNotifier.addListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesNotifier
        .addListener(_onCatalogChanged);
    LibraryCatalogStore.instance.stateNotifier.addListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesStateNotifier
        .addListener(_onCatalogChanged);
  }

  void _onCatalogChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _pageHorizontalController.dispose();
    _tableHorizontalController.dispose();
    _catalogRepository?.close();
    LibraryCatalogStore.instance.booksNotifier
        .removeListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesNotifier
        .removeListener(_onCatalogChanged);
    LibraryCatalogStore.instance.stateNotifier
        .removeListener(_onCatalogChanged);
    LibraryCatalogStore.instance.categoriesStateNotifier
        .removeListener(_onCatalogChanged);
    super.dispose();
  }

  List<Book> get filteredBooks {
    final query = searchQuery.trim().toLowerCase();
    if (_serverSearchResults != null) return _serverSearchResults!;
    if (query.isEmpty) return books;
    return books
        .where((book) =>
            book.title.toLowerCase().contains(query) ||
            book.category.toLowerCase().contains(query) ||
            book.author.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _deleteBook(Book book) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const AppText('Delete book?'),
            content: AppText('Delete "${book.title}" from the library?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const AppText('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const AppText('Delete')),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    try {
      await _catalogRepository!.deleteBook(book.id);
      if (!mounted) return;
      if (editingId == book.id) setState(_resetForm);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Book deleted from the library.')));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: AppText(error is ApiException
                ? error.message
                : 'Could not delete book: $error')));
      }
    }
  }

  void _scheduleServerSearch() {
    _searchDebounce?.cancel();
    final repository = _catalogRepository;
    if (repository == null) return;
    final requestId = ++_searchRequestId;
    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final results = await repository.searchBooks(search: searchQuery);
        if (!mounted || requestId != _searchRequestId) return;
        setState(() => _serverSearchResults = results);
      } catch (error) {
        if (!mounted || requestId != _searchRequestId) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: AppText(
            error is ApiException ? error.message : 'Search failed: $error',
          ),
        ));
      }
    });
  }

  void _resetForm() {
    editingId = null;
    _titleController.clear();
    _authorController.clear();
    _quantityController.clear();
    _priceController.clear();
    _descriptionController.clear();
    _imageUrlController.clear();
    selectedCategory = categories.isEmpty ? '' : categories.first;
  }

  void _editBook(Book book) {
    setState(() {
      editingId = book.id;
      _titleController.text = book.title;
      _authorController.text = book.author;
      _quantityController.text = book.quantity.toString();
      _priceController.text = book.price.toString();
      _descriptionController.text = book.description;
      _imageUrlController.text = book.imageUrl ?? '';
      selectedCategory = book.category;
    });
  }

  Future<void> _loadCatalog() async {
    try {
      await _catalogRepository?.refresh();
    } catch (_) {
      // The catalog state stores the readable error for the page to display.
    }
  }

  Future<void> _loadCategories() async {
    try {
      await _catalogRepository?.refreshCategories();
    } catch (_) {
      // The category state stores the readable error for the form.
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const AppText('Add Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: AppStrings.translateCurrent('Category name'),
            hintText: AppStrings.translateCurrent('For example: Literature'),
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.of(dialogContext).pop(value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.of(dialogContext).pop(value);
            },
            child: const AppText('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || !mounted) return;

    final repository = _catalogRepository;
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(ApiConfiguration.configurationError)),
      );
      return;
    }

    setState(() => _isSavingCategory = true);
    try {
      final category = await repository.createCategory(name.trim());
      if (!mounted) return;
      setState(() => selectedCategory = category.name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('Category "${category.name}" added.')),
      );
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(error.message)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Could not add category: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingCategory = false);
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;
    final catalog = LibraryCatalogStore.instance;
    final categoryId = catalog.categoryIdFor(selectedCategory);
    if (selectedCategory.isEmpty || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: AppText('Choose a category loaded from the server first.'),
      ));
      return;
    }
    final repository = _catalogRepository;
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(ApiConfiguration.configurationError)),
      );
      return;
    }
    final book = Book(
      id: editingId ?? 0,
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      category: selectedCategory,
      categoryId: categoryId,
      quantity: int.parse(_quantityController.text.trim()),
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );
    final wasEditing = editingId != null;
    setState(() => _isSavingBook = true);
    try {
      final savedBook = wasEditing
          ? await repository.updateBook(book)
          : await repository.createBook(book);
      if (!mounted) return;
      catalog.saveBook(savedBook);
      setState(_resetForm);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: AppText(wasEditing
              ? 'Book updated in the library.'
              : 'Book added to the library.')));
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(error.message)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Could not save book: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingBook = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      selectedIndex: 0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth =
              constraints.maxWidth < 1250 ? 1250.0 : constraints.maxWidth;
          return Scrollbar(
            controller: _pageHorizontalController,
            thumbVisibility: true,
            trackVisibility: true,
            child: SingleChildScrollView(
              controller: _pageHorizontalController,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(constraints.maxWidth < 700 ? 18 : 30),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _booksPanel()),
                      const SizedBox(width: 20),
                      SizedBox(width: 300, child: _bookForm()),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _booksPanel() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const AppText('Books & Stock',
          style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppColors.primary)),
      const SizedBox(height: 6),
      const AppText('Manage the library catalogue and available quantities.',
          style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 22),
      Row(children: [
        Expanded(
            child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => searchQuery = value);
                  _scheduleServerSearch();
                },
                decoration: InputDecoration(
                    hintText: AppStrings.translateCurrent(
                        'Search by book title or category...'),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none)))),
        const SizedBox(width: 12),
        ElevatedButton.icon(
            onPressed: () => setState(_resetForm),
            icon: const Icon(Icons.add),
            label: const AppText('Add Book'),
            style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
                minimumSize: const Size(0, 0)))
      ]),
      const SizedBox(height: 16),
      _bookTable(),
    ]);
  }

  Widget _bookTable() {
    if (filteredBooks.isEmpty) {
      final catalog = LibraryCatalogStore.instance;
      final state = catalog.stateNotifier.value;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: state == CatalogLoadState.loading
              ? const CircularProgressIndicator()
              : AppText(
                  state == CatalogLoadState.error
                      ? catalog.errorNotifier.value ??
                          'Could not load the catalog.'
                      : books.isEmpty
                          ? 'No books loaded yet.'
                          : 'No books match your search.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300)),
      child: Scrollbar(
          controller: _tableHorizontalController,
          thumbVisibility: true,
          trackVisibility: true,
          child: SingleChildScrollView(
              controller: _tableHorizontalController,
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingTextStyle: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.primary),
                columns: const [
                  DataColumn(label: AppText('Book Title')),
                  DataColumn(label: AppText('Author')),
                  DataColumn(label: AppText('Category')),
                  DataColumn(label: AppText('Available Qty')),
                  DataColumn(label: AppText('Price')),
                  DataColumn(label: AppText('Actions'))
                ],
                rows: filteredBooks
                    .map((book) => DataRow(cells: [
                          DataCell(Text(book.title)),
                          DataCell(Text(book.author)),
                          DataCell(Text(book.category)),
                          DataCell(Text(book.quantity.toString())),
                          DataCell(Text('\$${book.price.toStringAsFixed(2)}')),
                          DataCell(
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                                onPressed: () => _editBook(book),
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.primary),
                                tooltip:
                                    AppStrings.translateCurrent('Edit book')),
                            IconButton(
                                onPressed: () => _deleteBook(book),
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.error),
                                tooltip:
                                    AppStrings.translateCurrent('Delete book')),
                          ]))
                        ]))
                    .toList(),
              ))),
    );
  }

  Widget _bookForm() {
    final editing = editingId != null;
    final catalog = LibraryCatalogStore.instance;
    final categoryState = catalog.categoriesStateNotifier.value;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300)),
      child: Form(
          key: _formKey,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppText(editing ? 'Edit Book' : 'Add New Book',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary)),
            const SizedBox(height: 16),
            _field(_titleController, 'Book Title'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: categories.contains(selectedCategory)
                      ? selectedCategory
                      : null,
                  decoration: InputDecoration(
                      labelText: AppStrings.translateCurrent('Category')),
                  items: categories
                      .map((item) =>
                          DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: categories.isEmpty
                      ? null
                      : (value) =>
                          setState(() => selectedCategory = value ?? ''),
                  hint: AppText(categories.isEmpty
                      ? categoryState == CatalogLoadState.loading
                          ? 'Loading categories...'
                          : 'No categories yet'
                      : 'Select a category'),
                ),
              ),
              IconButton(
                tooltip: AppStrings.translateCurrent('Add category'),
                onPressed: _isSavingCategory ||
                        categoryState == CatalogLoadState.loading
                    ? null
                    : _showAddCategoryDialog,
                icon: _isSavingCategory
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_circle_outline),
              ),
            ]),
            if (categoryState == CatalogLoadState.error)
              Row(children: [
                Expanded(
                  child: AppText(
                    catalog.categoriesErrorNotifier.value ??
                        'Could not load categories.',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                TextButton(
                  onPressed: _loadCategories,
                  child: const AppText('Retry'),
                ),
              ])
            else if (categoryState == CatalogLoadState.loaded &&
                categories.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child:
                    AppText('No categories yet. Use + to add the first one.'),
              ),
            const SizedBox(height: 12),
            _field(_authorController, 'Author'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _field(_quantityController, 'Available Qty',
                      number: true)),
              const SizedBox(width: 10),
              Expanded(
                  child: _field(_priceController, 'Price (\$)',
                      number: true, decimal: true))
            ]),
            const SizedBox(height: 12),
            _field(_descriptionController, 'Description', maxLines: 3),
            const SizedBox(height: 12),
            _field(
              _imageUrlController,
              'Cover image URL (optional)',
              required: false,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final uri = Uri.tryParse(value.trim());
                return uri != null &&
                        uri.hasAuthority &&
                        (uri.scheme == 'http' || uri.scheme == 'https')
                    ? null
                    : AppStrings.translateCurrent(
                        'Enter a valid http or https image URL');
              },
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: ElevatedButton(
                      onPressed: _isSavingBook ? null : _saveBook,
                      child: _isSavingBook
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : AppText(editing ? 'Update Book' : 'Save Book'))),
              const SizedBox(width: 10),
              TextButton(
                  onPressed: () => setState(_resetForm),
                  child: const AppText('Cancel'))
            ]),
          ])),
    );
  }

  Widget _field(TextEditingController controller, String label,
      {bool number = false,
      bool decimal = false,
      bool required = true,
      int maxLines = 1,
      String? Function(String?)? validator}) {
    return TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: number
            ? TextInputType.numberWithOptions(decimal: decimal)
            : TextInputType.text,
        validator: validator ??
            (value) => required && (value == null || value.trim().isEmpty)
                ? AppStrings.translateCurrent('Required')
                : null,
        decoration:
            InputDecoration(labelText: AppStrings.translateCurrent(label)));
  }
}
