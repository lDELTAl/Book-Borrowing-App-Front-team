import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../shared/models/book.dart';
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
  final _formKey = GlobalKey<FormState>();

  final List<String> categories = ['Novels', 'Science', 'History'];
  String selectedCategory = 'Novels';
  String searchQuery = '';
  int? editingId;

  final List<Book> books = [
    const Book(id: 1, title: '1984', author: 'George Orwell', category: 'Novels', quantity: 10, price: 5, description: 'Dystopian novel about surveillance and control.', color: Color(0xFF1F2E3D)),
    const Book(id: 2, title: 'Clean Code', author: 'Robert C. Martin', category: 'Science', quantity: 6, price: 12, description: 'A handbook of agile software craftsmanship.', color: Colors.deepPurple),
    const Book(id: 3, title: 'Sapiens', author: 'Yuval Noah Harari', category: 'History', quantity: 14, price: 15, description: 'A brief history of humankind.', color: Color(0xFFC8A96E)),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<Book> get filteredBooks {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return books;
    return books.where((book) => book.title.toLowerCase().contains(query) || book.category.toLowerCase().contains(query) || book.author.toLowerCase().contains(query)).toList();
  }

  void _resetForm() {
    editingId = null;
    _titleController.clear();
    _authorController.clear();
    _quantityController.clear();
    _priceController.clear();
    _descriptionController.clear();
    selectedCategory = categories.first;
  }

  void _editBook(Book book) {
    setState(() {
      editingId = book.id;
      _titleController.text = book.title;
      _authorController.text = book.author;
      _quantityController.text = book.quantity.toString();
      _priceController.text = book.price.toString();
      _descriptionController.text = book.description;
      selectedCategory = book.category;
    });
  }

  void _saveBook() {
    if (!_formKey.currentState!.validate()) return;
    final book = Book(
      id: editingId ?? (books.isEmpty ? 1 : books.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1),
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      category: selectedCategory,
      quantity: int.parse(_quantityController.text.trim()),
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      color: AppColors.secondary,
    );
    setState(() {
      if (editingId == null) {
        books.add(book);
      } else {
        final index = books.indexWhere((item) => item.id == editingId);
        books[index] = book;
      }
      _resetForm();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(editingId == null ? 'Book added successfully' : 'Book updated successfully')));
  }

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      selectedIndex: 0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 1050;
          return SingleChildScrollView(
            padding: EdgeInsets.all(constraints.maxWidth < 700 ? 18 : 30),
            child: wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _booksPanel()), const SizedBox(width: 20), SizedBox(width: 300, child: _bookForm())]) : Column(children: [_booksPanel(), const SizedBox(height: 20), _bookForm()]),
          );
        },
      ),
    );
  }

  Widget _booksPanel() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Books & Stock', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: AppColors.primary)),
      const SizedBox(height: 6),
      const Text('Manage the library catalogue and available quantities.', style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 22),
      Row(children: [Expanded(child: TextField(controller: _searchController, onChanged: (value) => setState(() => searchQuery = value), decoration: InputDecoration(hintText: 'Search by book title or category...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: AppColors.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))), const SizedBox(width: 12), ElevatedButton.icon(onPressed: () => setState(_resetForm), icon: const Icon(Icons.add), label: const Text('Add Book'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17), minimumSize: const Size(0, 0))) ]),
      const SizedBox(height: 16),
      _bookTable(),
    ]);
  }

  Widget _bookTable() {
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade300)),
      child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(
        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
        columns: const [DataColumn(label: Text('Book Title')), DataColumn(label: Text('Author')), DataColumn(label: Text('Category')), DataColumn(label: Text('Available Qty')), DataColumn(label: Text('Price')), DataColumn(label: Text('Actions'))],
        rows: filteredBooks.map((book) => DataRow(cells: [DataCell(Text(book.title)), DataCell(Text(book.author)), DataCell(Text(book.category)), DataCell(Text(book.quantity.toString())), DataCell(Text('\$${book.price.toStringAsFixed(2)}')), DataCell(IconButton(onPressed: () => _editBook(book), icon: const Icon(Icons.edit_outlined, color: AppColors.primary), tooltip: 'Edit book'))])).toList(),
      )),
    );
  }

  Widget _bookForm() {
    final editing = editingId != null;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade300)),
      child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(editing ? 'Edit Book' : 'Add New Book', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 16),
        _field(_titleController, 'Book Title'),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: selectedCategory, decoration: const InputDecoration(labelText: 'Category'), items: categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => setState(() => selectedCategory = value ?? categories.first)),
        const SizedBox(height: 12),
        _field(_authorController, 'Author'),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: _field(_quantityController, 'Available Qty', number: true)), const SizedBox(width: 10), Expanded(child: _field(_priceController, 'Price (\$)', number: true, decimal: true))]),
        const SizedBox(height: 12),
        _field(_descriptionController, 'Description', maxLines: 3),
        const SizedBox(height: 16),
        Row(children: [Expanded(child: ElevatedButton(onPressed: _saveBook, child: Text(editing ? 'Update Book' : 'Save Book'))), const SizedBox(width: 10), TextButton(onPressed: () => setState(_resetForm), child: const Text('Cancel'))]),
      ])),
    );
  }

  Widget _field(TextEditingController controller, String label, {bool number = false, bool decimal = false, int maxLines = 1}) {
    return TextFormField(controller: controller, maxLines: maxLines, keyboardType: number ? TextInputType.numberWithOptions(decimal: decimal) : TextInputType.text, validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null, decoration: InputDecoration(labelText: label));
  }
}

