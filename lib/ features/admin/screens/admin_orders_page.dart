import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
import '../widgets/admin_shell.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  String orderFilter = 'All';
  String paymentFilter = 'All';
  final orders = <Map<String, String>>[
    {'id': '#101', 'borrower': 'Ahmed Al-Mohammad', 'books': '1984 × 1', 'return_date': '2026-12-25', 'payment': 'Paid', 'status': 'Sent'},
    {'id': '#102', 'borrower': 'Sara Al-Ali', 'books': 'Clean Code × 1', 'return_date': '2026-12-30', 'payment': 'Unpaid', 'status': 'Preparing'},
    {'id': '#103', 'borrower': 'Khaled Omar', 'books': 'Sapiens × 2', 'return_date': '2027-01-05', 'payment': 'Paid', 'status': 'Received'},
  ];

  List<Map<String, String>> get filteredOrders => orders.where((order) => (orderFilter == 'All' || order['status'] == orderFilter) && (paymentFilter == 'All' || order['payment'] == paymentFilter)).toList();

  @override
  Widget build(BuildContext context) {
    return AdminShell(selectedIndex: 1, child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(padding: EdgeInsets.all(constraints.maxWidth < 700 ? 18 : 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Borrow Orders', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: AppColors.primary)),
      const SizedBox(height: 6),
      const Text('Review borrowing requests and update their status.', style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 22),
      Wrap(spacing: 10, runSpacing: 10, children: [_filter('Order Status', orderFilter, ['All', 'Pending approval', 'Preparing', 'Sent', 'Received'], (value) => setState(() => orderFilter = value)), _filter('Payment', paymentFilter, ['All', 'Paid', 'Unpaid'], (value) => setState(() => paymentFilter = value))]),
      const SizedBox(height: 16),
      _ordersTable(),
    ]))));
  }

  Widget _filter(String label, String value, List<String> items, ValueChanged<String> onChanged) {
    return Container(width: 190, padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: AppColors.surface, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)), child: DropdownButtonHideUnderline(child: DropdownButton<String>(isExpanded: true, value: value, hint: Text(label), items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(), onChanged: (item) { if (item != null) onChanged(item); })));
  }

  Widget _ordersTable() {
    return Container(decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade300)), child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary), columns: const [DataColumn(label: Text('Order ID')), DataColumn(label: Text('Borrower')), DataColumn(label: Text('Books')), DataColumn(label: Text('Return Date')), DataColumn(label: Text('Payment Status')), DataColumn(label: Text('Order Status'))], rows: filteredOrders.map((order) => DataRow(cells: [DataCell(Text(order['id']!)), DataCell(Text(order['borrower']!)), DataCell(Text(order['books']!)), DataCell(Text(order['return_date']!)), DataCell(_statusDropdown(order, 'payment', ['Paid', 'Unpaid'])), DataCell(_statusDropdown(order, 'status', ['Pending approval', 'Preparing', 'Sent', 'Received']))])).toList())));
  }

  Widget _statusDropdown(Map<String, String> order, String field, List<String> values) {
    final value = order[field]!;
    final color = field == 'payment' ? (value == 'Paid' ? const Color(0xFFB9E5D0) : const Color(0xFFE58C7B)) : (value == 'Sent' ? const Color(0xFFA8BBB2) : value == 'Received' ? const Color(0xFF8996A8) : const Color(0xFFE3E3E0));
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)), child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: value, icon: const Icon(Icons.keyboard_arrow_down, size: 17), items: values.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (newValue) { if (newValue != null) setState(() => order[field] = newValue); })));
  }
}
