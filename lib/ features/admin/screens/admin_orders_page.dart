import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/ network/api_client.dart';
import '../../../ core/ network/api_configuration.dart';
import '../../../shared/models/borrow_order.dart';
import '../../../shared/services/order_api_service.dart';
import '../widgets/admin_shell.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  static const _orderStatuses = [
    'All',
    'pending_approval',
    'preparing',
    'sent',
    'received',
  ];
  static const _paymentStatuses = ['All', 'unpaid', 'paid', 'rejected'];

  String orderFilter = 'All';
  String paymentFilter = 'All';
  List<BorrowOrder> _orders = [];
  bool _loading = true;
  String? _error;
  final Set<int> _updatingOrders = {};

  List<BorrowOrder> get filteredOrders => _orders.where((order) {
        final matchesOrder =
            orderFilter == 'All' || order.status == orderFilter;
        final paymentStatus = order.paymentStatus ?? 'unpaid';
        final matchesPayment =
            paymentFilter == 'All' || paymentStatus == paymentFilter;
        return matchesOrder && matchesPayment;
      }).toList();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final service = OrderApiService.fromConfiguration();
    if (service == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiConfiguration.configurationError;
      });
      return;
    }

    try {
      final orders = await service.fetchAdminOrders(status: orderFilter);
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ApiException ? error.message : error.toString();
      });
    } finally {
      service.close();
    }
  }

  Future<void> _changeOrderStatus(
    BorrowOrder order,
    String nextStatus,
  ) async {
    final orderId = order.id;
    if (orderId == null || nextStatus == order.status) return;

    if (nextStatus == 'sent') {
      final shouldSend = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const AppText('Mark order as sent?'),
              content: const AppText(
                'The backend will deduct the requested copies from the library stock when this change succeeds.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const AppText('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const AppText('Confirm'),
                ),
              ],
            ),
          ) ??
          false;
      if (!shouldSend || !mounted) return;
    }

    if (nextStatus == 'cancelled' || nextStatus == 'returned') {
      final rejecting = nextStatus == 'cancelled';
      final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: AppText(
                  rejecting ? 'Reject this order?' : 'Mark as returned?'),
              content: AppText(
                rejecting
                    ? 'The order will disappear from the manager list and remain visible to the borrower as rejected.'
                    : 'The order will disappear from both the manager and borrower order lists.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const AppText('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const AppText('Confirm'),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirmed || !mounted) return;
    }

    await _performOrderUpdate(
      orderId: orderId,
      successMessage: nextStatus == 'cancelled'
          ? 'Order rejected and removed from the manager list.'
          : nextStatus == 'returned'
              ? 'Order marked as returned and removed from the lists.'
              : 'Order status updated.',
      removeAfterUpdate: nextStatus == 'cancelled' || nextStatus == 'returned',
      updateRequest: (service) =>
          service.updateOrderStatus(orderId: orderId, status: nextStatus),
      applyUpdate: (current) => current.copyWith(status: nextStatus),
    );
  }

  Future<void> _changePaymentStatus(
    BorrowOrder order,
    String nextStatus,
  ) async {
    final orderId = order.id;
    if (orderId == null || nextStatus == order.paymentStatus) return;

    if (nextStatus == 'rejected') {
      final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const AppText('Reject payment and cancel this order?'),
              content: const AppText(
                'The order will be cancelled. If its books were already deducted from stock, their quantities will be restored.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const AppText('Keep order'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const AppText('Reject payment'),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirmed || !mounted) return;
    }

    await _performOrderUpdate(
      orderId: orderId,
      successMessage: nextStatus == 'rejected'
          ? 'Payment rejected, order cancelled, and deducted stock restored.'
          : 'Payment status updated.',
      removeAfterUpdate: nextStatus == 'rejected',
      updateRequest: (service) => service.updatePaymentStatus(
        orderId: orderId,
        paymentStatus: nextStatus,
      ),
      applyUpdate: (current) => current.copyWith(paymentStatus: nextStatus),
    );
  }

  Future<void> _performOrderUpdate({
    required int orderId,
    required String successMessage,
    bool removeAfterUpdate = false,
    required Future<void> Function(OrderApiService service) updateRequest,
    required BorrowOrder Function(BorrowOrder current) applyUpdate,
  }) async {
    if (_updatingOrders.contains(orderId)) return;
    final service = OrderApiService.fromConfiguration();
    if (service == null) {
      _showMessage(ApiConfiguration.configurationError, isError: true);
      return;
    }

    setState(() => _updatingOrders.add(orderId));
    try {
      await updateRequest(service);
      if (!mounted) return;
      setState(() {
        if (removeAfterUpdate) {
          _orders.removeWhere((item) => item.id == orderId);
        } else {
          final index = _orders.indexWhere((item) => item.id == orderId);
          if (index != -1) _orders[index] = applyUpdate(_orders[index]);
        }
      });
      _showMessage(successMessage);
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException ? error.message : error.toString();
      _showMessage(message, isError: true);
    } finally {
      service.close();
      if (mounted) setState(() => _updatingOrders.remove(orderId));
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: isError ? Text(message) : AppText(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
        ),
      );
  }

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
              const AppText(
                'Borrow Orders',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const AppText(
                'View borrowing requests and payment details from the server.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _filter(
                    'Order Status',
                    orderFilter,
                    _orderStatuses,
                    (value) {
                      setState(() => orderFilter = value);
                      _loadOrders();
                    },
                    labelFor: _orderStatusLabel,
                  ),
                  _filter(
                    'Payment',
                    paymentFilter,
                    _paymentStatuses,
                    (value) => setState(() => paymentFilter = value),
                    labelFor: _paymentStatusLabel,
                  ),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _loadOrders,
                    icon: const Icon(Icons.refresh),
                    label: const AppText('Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_error != null)
                _messageCard(
                  _error!,
                  action: TextButton.icon(
                    onPressed: _loadOrders,
                    icon: const Icon(Icons.refresh),
                    label: const AppText('Try again'),
                  ),
                )
              else if (filteredOrders.isEmpty)
                _messageCard(
                  _orders.isEmpty
                      ? 'No borrowing requests have been found.'
                      : 'No requests match the selected filters.',
                )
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
    ValueChanged<String> onChanged, {
    required String Function(String) labelFor,
  }) {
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
          hint: AppText(label),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child:
                      AppText(labelFor(item), overflow: TextOverflow.ellipsis),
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

  Widget _orderCard(BorrowOrder order) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    final borrower = [
      order.borrowerName ?? 'User #${order.userId ?? '—'}',
      if (order.borrowerPhone != null && order.borrowerPhone!.isNotEmpty)
        order.borrowerPhone!,
    ].join('\n');
    final books = order.items.isEmpty
        ? '—'
        : order.items
            .map((item) =>
                '${item.bookTitle ?? 'Book #${item.bookId}'} × ${item.quantity}')
            .join('\n');
    final returnDates = order.items
        .map((item) => item.returnDate)
        .whereType<DateTime>()
        .map(_formatDate)
        .toSet()
        .join(', ');
    final paymentStatus = order.paymentStatus ?? 'unpaid';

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
          const AppText(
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
              _detail('Order ID', order.id?.toString() ?? '—',
                  width: compact ? 120 : 100),
              _detail('Borrower', borrower, width: compact ? 220 : 190),
              _detail('Books & quantities', books, width: compact ? 260 : 280),
              _detail('Return date(s)', returnDates.isEmpty ? '—' : returnDates,
                  width: compact ? 180 : 170),
              _orderStatusControl(order),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          const AppText(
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
              _detail('Delivery address', order.deliveryLocation ?? '—',
                  width: compact ? 240 : 280),
              _detail('Order total', _formatAmount(order.totalAmount),
                  width: 130),
              _detail(
                'Transfer code',
                order.transactionReference?.isNotEmpty == true
                    ? order.transactionReference!
                    : '—',
                width: compact ? 180 : 170,
              ),
              _detail(
                  'Payment method',
                  AppStrings.translateCurrent(
                    _paymentMethodLabel(order.paymentMethod),
                  ),
                  width: compact ? 160 : 150),
              _paymentStatusControl(order, paymentStatus),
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
          AppText(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 5,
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

  Widget _orderStatusControl(BorrowOrder order) {
    final options = switch (order.status) {
      'preparing' => const ['preparing', 'sent', 'cancelled'],
      'sent' => const ['sent', 'received'],
      'received' => const ['received', 'returned'],
      _ => [order.status],
    };
    if (order.id == null || options.length == 1) {
      return _statusBadge(
        _orderStatusLabel(order.status),
        _orderStatusColor(order.status),
      );
    }
    return _statusDropdown(
      value: order.status,
      options: options,
      labelFor: _orderStatusLabel,
      color: _orderStatusColor(order.status),
      disabled: _updatingOrders.contains(order.id),
      onChanged: (value) => _changeOrderStatus(order, value),
    );
  }

  Widget _paymentStatusControl(BorrowOrder order, String paymentStatus) {
    if (order.id == null) {
      return _statusBadge(
        _paymentStatusLabel(paymentStatus),
        _paymentStatusColor(paymentStatus),
      );
    }
    return _statusDropdown(
      value: paymentStatus,
      options: _paymentStatuses.where((status) => status != 'All').toList(),
      labelFor: _paymentStatusLabel,
      color: _paymentStatusColor(paymentStatus),
      disabled: _updatingOrders.contains(order.id),
      onChanged: (value) => _changePaymentStatus(order, value),
    );
  }

  Widget _statusDropdown({
    required String value,
    required List<String> options,
    required String Function(String) labelFor,
    required Color color,
    required bool disabled,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          items: options
              .map((status) => DropdownMenuItem(
                    value: status,
                    child: AppText(labelFor(status)),
                  ))
              .toList(),
          onChanged: disabled
              ? null
              : (next) {
                  if (next != null) onChanged(next);
                },
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: AppText(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _messageCard(String message, {Widget? action}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          AppText(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (action != null) ...[
            const SizedBox(height: 10),
            action,
          ],
        ],
      ),
    );
  }

  String _orderStatusLabel(String status) => switch (status) {
        'pending_approval' => 'Pending approval',
        'preparing' => 'Preparing',
        'sent' => 'Sent',
        'received' => 'Received',
        'cancelled' => 'Rejected',
        'returned' => 'Returned',
        _ => status,
      };

  String _paymentStatusLabel(String status) => switch (status) {
        'unpaid' => 'Unpaid',
        'paid' => 'Paid',
        'rejected' => 'Rejected',
        _ => status,
      };

  String _paymentMethodLabel(String? method) => switch (method) {
        'sham_cash' => 'Sham Cash',
        'cash' => 'Cash',
        null || '' => '—',
        _ => method,
      };

  Color _orderStatusColor(String status) => switch (status) {
        'sent' || 'received' || 'returned' => AppColors.success,
        'cancelled' => AppColors.error,
        _ => AppColors.accent,
      };

  Color _paymentStatusColor(String status) => switch (status) {
        'paid' => AppColors.success,
        'rejected' => AppColors.error,
        _ => AppColors.accent,
      };

  String _formatAmount(double? amount) =>
      amount == null ? '—' : '\$${amount.toStringAsFixed(2)}';

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
