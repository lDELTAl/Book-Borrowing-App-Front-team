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

  // بيانات تجريبية لمعاينة شكل الطلبات قبل ربطها مع Laravel.
  final orders = <Map<String, String>>[
    {
      'id': '#101',
      'borrower': 'Ahmed Al-Mohammad',
      'books': '1984 × 1',
      'return_date': '2026-12-25',
      'address': 'Damascus, Al-Mazzeh',
      'amount': '15.00',
      'transfer_code': 'SHAM-482915',
      'payment': 'Paid',
      'status': 'Sent',
    },
    {
      'id': '#102',
      'borrower': 'Sara Al-Ali',
      'books': 'Clean Code × 1, Sapiens × 2',
      'return_date': '2026-12-30',
      'address': 'Damascus, Al-Muhajireen',
      'amount': '59.00',
      'transfer_code': 'SHAM-731064',
      'payment': 'Unpaid',
      'status': 'Preparing',
    },
    {
      'id': '#103',
      'borrower': 'Khaled Omar',
      'books': 'Sapiens × 2',
      'return_date': '2027-01-05',
      'address': 'Damascus, Baramkeh',
      'amount': '44.00',
      'transfer_code': 'SHAM-296518',
      'payment': 'Paid',
      'status': 'Received',
    },
  ];

  List<Map<String, String>> get filteredOrders => orders
      .where((order) =>
          (orderFilter == 'All' || order['status'] == orderFilter) &&
          (paymentFilter == 'All' || order['payment'] == paymentFilter))
      .toList();

  @override
  Widget build(BuildContext context) {
    return AdminShell(
      selectedIndex: 1,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 700 ? 18 : 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Borrow Orders',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Review borrowing requests and update their status.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              const Text(
                'Preview data — ready to be replaced with Laravel API data.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _filter(
                    'Order Status',
                    orderFilter,
                    [
                      'All',
                      'Pending approval',
                      'Preparing',
                      'Sent',
                      'Received',
                    ],
                    (value) => setState(() => orderFilter = value),
                  ),
                  _filter(
                    'Payment',
                    paymentFilter,
                    ['All', 'Paid', 'Unpaid'],
                    (value) => setState(() => paymentFilter = value),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filteredOrders.isEmpty)
                _emptyOrders()
              else
                ...filteredOrders.map(_orderCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filter(
    String label,
    String value,
    List<String> items,
    ValueChanged<String> onChanged,
  ) {
    return Container(
      width: 190,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(label),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (item) {
            if (item != null) onChanged(item);
          },
        ),
      ),
    );
  }

  Widget _orderCard(Map<String, String> order) {
    final compact = MediaQuery.sizeOf(context).width < 900;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Borrowing details',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _detail('Order ID', order['id']!, width: compact ? 120 : 100),
              _detail('Borrower', order['borrower']!,
                  width: compact ? 220 : 190),
              _detail('Books & quantities', order['books']!,
                  width: compact ? 260 : 280),
              _detail('Return date', order['return_date']!,
                  width: compact ? 150 : 135),
              _statusDropdown(
                order,
                'status',
                ['Pending approval', 'Preparing', 'Sent', 'Received'],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          const Text(
            'Delivery & payment',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _detail('Delivery address', order['address']!,
                  width: compact ? 240 : 280),
              _detail('Transfer amount', '\$${order['amount']!}', width: 130),
              _detail('Transfer code', order['transfer_code']!,
                  width: compact ? 180 : 170),
              _statusDropdown(order, 'payment', ['Paid', 'Unpaid']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value, {required double width}) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDropdown(
    Map<String, String> order,
    String field,
    List<String> values,
  ) {
    final value = order[field]!;
    final color = field == 'payment'
        ? (value == 'Paid' ? const Color(0xFFB9E5D0) : const Color(0xFFE58C7B))
        : (value == 'Sent'
            ? const Color(0xFFA8BBB2)
            : value == 'Received'
                ? const Color(0xFF8996A8)
                : const Color(0xFFE3E3E0));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, size: 17),
          items: values
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              setState(() => order[field] = newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _emptyOrders() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Text(
        'No orders match the selected filters.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
