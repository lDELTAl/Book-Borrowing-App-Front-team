import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/ network/api_client.dart';
import '../../../ core/ network/api_configuration.dart';
import '../../../shared/models/borrow_order.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../../../shared/models/book.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/services/inventory_service.dart';
import '../../../shared/services/order_api_service.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  static final ValueNotifier<List<Map<String, dynamic>>> ordersNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static final ValueNotifier<List<Map<String, dynamic>>>
      submittedOrdersNotifier = ValueNotifier<List<Map<String, dynamic>>>([]);

  static bool addBook(Book book) {
    final inventory = InventoryService.instance;
    final orders = List<Map<String, dynamic>>.from(ordersNotifier.value);
    final existingIndex = orders.indexWhere(
      (order) => (order['book'] as Book).id == book.id,
    );
    final currentQuantity =
        existingIndex == -1 ? 0 : orders[existingIndex]['quantity'] as int;
    if (currentQuantity + 1 > inventory.availableQuantity(book)) return false;

    if (existingIndex == -1) {
      orders.insert(0, {'book': book, 'quantity': 1});
    } else {
      final existingOrder = Map<String, dynamic>.from(orders[existingIndex]);
      existingOrder['quantity'] = (existingOrder['quantity'] as int) + 1;
      orders[existingIndex] = existingOrder;
    }

    ordersNotifier.value = orders;
    return true;
  }

  static Future<BorrowOrder> submitOrder({
    required String address,
    required String transferCode,
  }) async {
    if (ordersNotifier.value.isEmpty) {
      throw const ApiException('The borrowing cart is empty.');
    }

    final service = OrderApiService.fromConfiguration();
    if (service == null) {
      throw ApiException(ApiConfiguration.configurationError);
    }

    final order = BorrowOrder(
      items: ordersNotifier.value.map((entry) {
        final book = entry['book'] as Book;
        final returnDate =
            DateTime.tryParse(entry['return_date'] as String? ?? '');
        return OrderItem(
          bookId: book.id,
          quantity: entry['quantity'] as int,
          bookTitle: book.title,
          returnDate: returnDate,
          unitPrice: book.price,
        );
      }).toList(),
      status: 'pending',
    );

    try {
      final submitted = await service.createOrder(
        order: order,
        deliveryLocation: address,
        paymentMethod: 'sham_cash',
        transactionReference: transferCode,
      );
      submittedOrdersNotifier.value = [
        submitted.toJson(),
        ...submittedOrdersNotifier.value,
      ];
      ordersNotifier.value = [];
      return submitted;
    } finally {
      service.close();
    }
  }

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  final _addressController = TextEditingController();
  bool _loadingOrders = true;
  String? _ordersError;
  final Set<int> _updatingOrderIds = {};

  @override
  void initState() {
    super.initState();
    MyOrdersPage.submittedOrdersNotifier.value = [];
    _loadSubmittedOrders();
  }

  Future<void> _loadSubmittedOrders() async {
    final service = OrderApiService.fromConfiguration();
    if (service == null) {
      if (mounted) {
        setState(() {
          _ordersError = ApiConfiguration.configurationError;
          _loadingOrders = false;
        });
      }
      return;
    }

    try {
      final orders = await service.fetchMyOrders();
      if (!mounted) return;
      MyOrdersPage.submittedOrdersNotifier.value =
          orders.map((order) => order.toJson()).toList();
      setState(() {
        _ordersError = null;
        _loadingOrders = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _ordersError = error is ApiException ? error.message : error.toString();
        _loadingOrders = false;
      });
    } finally {
      service.close();
    }
  }

  Future<void> _confirmReceipt(int orderId) async {
    final service = OrderApiService.fromConfiguration();
    if (service == null) return;
    setState(() => _updatingOrderIds.add(orderId));
    try {
      await service.updateBorrowerOrderStatus(
          orderId: orderId, status: 'received');
      await _loadSubmittedOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: AppText('Receipt confirmed.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  AppText(error is ApiException ? error.message : '$error')),
        );
      }
    } finally {
      service.close();
      if (mounted) setState(() => _updatingOrderIds.remove(orderId));
    }
  }

  Future<void> _showOrderDetails(int orderId) async {
    final service = OrderApiService.fromConfiguration();
    if (service == null) return;
    try {
      final order = await service.fetchOrder(orderId);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: AppText('Order #${order.id} details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText('Status: ${_orderStatusLabel(order.status)}'),
              AppText('Payment: ${order.paymentStatus ?? 'unpaid'}'),
              if (order.deliveryLocation?.isNotEmpty == true)
                AppText('Delivery: ${order.deliveryLocation}'),
              const SizedBox(height: 8),
              ...order.items.map((item) => AppText(
                    '${item.bookTitle ?? 'Book #${item.bookId}'} × ${item.quantity}',
                  )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const AppText('Close'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  AppText(error is ApiException ? error.message : '$error')),
        );
      }
    } finally {
      service.close();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickReturnDate(int index) async {
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day + 1);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: firstDate,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 30)),
      helpText: 'Choose return date',
      confirmText: 'Select',
      cancelText: 'Cancel',
    );
    if (selectedDate == null) return;
    final date =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
    final orders =
        List<Map<String, dynamic>>.from(MyOrdersPage.ordersNotifier.value);
    final order = Map<String, dynamic>.from(orders[index]);
    order['return_date'] = date;
    orders[index] = order;
    MyOrdersPage.ordersNotifier.value = orders;
  }

  void _changeQuantity(int index, int change) {
    final orders = List<Map<String, dynamic>>.from(
      MyOrdersPage.ordersNotifier.value,
    );
    final order = Map<String, dynamic>.from(orders[index]);
    final newQuantity = (order['quantity'] as int) + change;

    if (change > 0 &&
        newQuantity >
            InventoryService.instance
                .availableQuantity(order['book'] as Book)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: AppText('No more copies are available')),
      );
      return;
    }

    if (newQuantity <= 0) {
      orders.removeAt(index);
    } else {
      order['quantity'] = newQuantity;
      orders[index] = order;
    }

    MyOrdersPage.ordersNotifier.value = orders;
  }

  void _removeOrder(int index) {
    final orders = List<Map<String, dynamic>>.from(
      MyOrdersPage.ordersNotifier.value,
    );
    orders.removeAt(index);
    MyOrdersPage.ordersNotifier.value = orders;
  }

  double _total(List<Map<String, dynamic>> orders) {
    return orders.fold(0, (sum, order) {
      final book = order['book'] as Book;
      final quantity = order['quantity'] as int;
      return sum + (book.price * quantity);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const AppText(
          'My Orders',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: MyOrdersPage.ordersNotifier,
        builder: (context, orders, _) {
          return ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: MyOrdersPage.submittedOrdersNotifier,
            builder: (context, submittedOrders, _) {
              return _buildOrdersBody(orders, submittedOrders);
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) => _onNavigationTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: const Color(0xFF537A6E),
        unselectedItemColor: const Color(0xFF2D3136),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: AppStrings.translateCurrent('Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.search),
            activeIcon: const Icon(Icons.search),
            label: AppStrings.translateCurrent('Explore'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_bag_outlined),
            activeIcon: const Icon(Icons.shopping_bag),
            label: AppStrings.translateCurrent('My Orders'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: AppStrings.translateCurrent('Profile'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_outline),
            activeIcon: const Icon(Icons.favorite),
            label: AppStrings.translateCurrent('Favorites'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersBody(
    List<Map<String, dynamic>> orders,
    List<Map<String, dynamic>> submittedOrders,
  ) {
    if (orders.isEmpty && submittedOrders.isEmpty) {
      if (_loadingOrders) {
        return const Center(child: CircularProgressIndicator());
      }
      if (_ordersError != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(_ordersError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _loadingOrders = true;
                      _ordersError = null;
                    });
                    _loadSubmittedOrders();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const AppText('Try again'),
                ),
              ],
            ),
          ),
        );
      }
      return _buildEmptyState();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (orders.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                'Borrowing cart',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppText(
                '${orders.length} ${orders.length == 1 ? 'book' : 'books'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(
            orders.length,
            (index) => _buildOrderCard(orders[index], index),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                MyOrdersPage.ordersNotifier.value = [];
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const AppText('Clear orders'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildAddressCard(),
          const SizedBox(height: 12),
          _buildSummaryCard(orders),
        ],
        if (submittedOrders.isNotEmpty) ...[
          if (orders.isNotEmpty) const SizedBox(height: 28),
          const AppText(
            'Submitted orders',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...submittedOrders.map(_buildSubmittedOrderCard),
        ],
      ],
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order, int index) {
    final book = order['book'] as Book;
    final quantity = order['quantity'] as int;
    final returnDate = order['return_date'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 74,
              height: 96,
              child: _buildBookImage(book),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _pickReturnDate(index),
                  icon: const Icon(Icons.calendar_month_outlined, size: 16),
                  label: AppText(returnDate ?? 'Choose return date'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    textStyle: const TextStyle(fontSize: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      '\$${(book.price * quantity).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildQuantityControl(index, quantity),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeOrder(index),
            icon: const Icon(Icons.delete_outline),
            color: Colors.white70,
            tooltip: AppStrings.translateCurrent('Remove book'),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedOrderCard(Map<String, dynamic> order) {
    final items = (order['items'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final orderId = order['id']?.toString();
    final status = (order['status'] ?? 'pending').toString();
    final paymentStatus = (order['payment_status'] ?? 'unpaid').toString();
    final total = order['total_amount'];
    final address = order['delivery_location']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                orderId == null ? 'Borrowing request' : 'Order #$orderId',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (total != null)
                AppText(
                  '\$${double.tryParse(total.toString())?.toStringAsFixed(2) ?? total}',
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map((item) {
            final title = item['book_title']?.toString() ??
                'Book #${item['book_id'] ?? ''}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.menu_book_outlined,
                      size: 18, color: AppColors.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppText(
                      '$title · Qty ${item['quantity'] ?? 0}'
                      '${item['return_date'] == null ? '' : ' · Return ${item['return_date']}'}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (address != null && address.isNotEmpty) ...[
            const Divider(height: 20),
            AppText('Delivery: $address',
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _statusChip(
                text: 'Order: ${_orderStatusLabel(status)}',
                color:
                    status == 'cancelled' ? AppColors.error : AppColors.accent,
              ),
              _statusChip(
                text: 'Payment: $paymentStatus',
                color: paymentStatus.toLowerCase() == 'paid'
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
            ],
          ),
          if (orderId != null) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              TextButton.icon(
                onPressed: () => _showOrderDetails(int.parse(orderId)),
                icon: const Icon(Icons.info_outline, size: 18),
                label: const AppText('Details'),
              ),
              if (status == 'sent')
                FilledButton.tonalIcon(
                  onPressed: _updatingOrderIds.contains(int.parse(orderId))
                      ? null
                      : () => _confirmReceipt(int.parse(orderId)),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const AppText('Confirm receipt'),
                ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _statusChip({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _orderStatusLabel(String status) => switch (status) {
        'preparing' => 'Preparing',
        'sent' => 'Sent',
        'received' => 'Received',
        'cancelled' => 'Rejected',
        'returned' => 'Returned',
        _ => status,
      };

  Widget _buildQuantityControl(int index, int quantity) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          _quantityButton(
            icon: Icons.remove,
            onPressed: () => _changeQuantity(index, -1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: AppText(
              '$quantity',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _quantityButton(
            icon: Icons.add,
            onPressed: () => _changeQuantity(index, 1),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Delivery address',
            style: TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _addressController,
            decoration: InputDecoration(
              hintText: AppStrings.translateCurrent('Enter your address'),
              prefixIcon: const Icon(Icons.location_on_outlined),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(List<Map<String, dynamic>> orders) {
    final total = _total(orders);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Order summary',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                'Estimated total',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppText(
                '\$${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final address = _addressController.text.trim();
                final missingDate =
                    orders.any((order) => order['return_date'] == null);
                if (address.isEmpty || missingDate) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: AppText(address.isEmpty
                            ? 'Please enter your address'
                            : 'Please choose a return date for every book')),
                  );
                  return;
                }
                AppRouter.push(
                  context,
                  AppRouter.payment,
                  arguments: {'total': total, 'address': address},
                );
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const AppText('Continue with order'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: AppColors.secondary,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            const AppText(
              'No orders yet',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const AppText(
              'Books you add for borrowing will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookImage(Book book) {
    final path = book.imageUrl;
    if (path == null || path.isEmpty) {
      return _fallbackBookCover(book);
    }
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackBookCover(book),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallbackBookCover(book),
    );
  }

  Widget _fallbackBookCover(Book book) {
    return Container(
      color: book.shelfColor,
      child: const Center(
        child: Icon(
          Icons.menu_book_rounded,
          color: Colors.white,
          size: 34,
        ),
      ),
    );
  }

  void _onNavigationTap(BuildContext context, int index) {
    if (index == 0 || index == 1) {
      AppRouter.replaceAndClear(context, AppRouter.userHome);
    } else if (index == 3) {
      AppRouter.replace(context, AppRouter.profile);
    } else if (index == 4) {
      AppRouter.replace(context, AppRouter.favorites);
    }
  }
}
