import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../widgets/dp_widgets.dart';
import 'map_screen.dart';
import 'account_screen.dart';

class DpOrdersScreen extends StatefulWidget {
  const DpOrdersScreen({super.key});

  @override
  State<DpOrdersScreen> createState() => _DpOrdersScreenState();
}

class _DpOrdersScreenState extends State<DpOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrdersProvider>(context, listen: false).startListening();
    });
  }

  Future<void> _pickDate(OrdersProvider provider) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: kPrimary),
        ),
        child: child!,
      ),
    );
    if (picked != null) provider.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrdersProvider>(
      builder: (_, provider, __) {
        final orders = provider.filteredOrders;
        final dateStr =
            '${provider.selectedDate.day.toString().padLeft(2, '0')}/${provider.selectedDate.month.toString().padLeft(2, '0')}/${provider.selectedDate.year}';

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            centerTitle: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              // crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: kPrimary,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Orders',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 110),
                Row(
                  children: [
                    Text("Active "),
                    Switch(
                      value: provider.isActive,
                      onChanged: (val) {
                        provider.toggleSwitch(val);
                      },
                      activeColor: Colors.blue,
                    ),
                  ],
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              // ── Tab + Date row ──
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    _TabChip(
                      label: 'All Delivery',
                      selected: provider.selectedTab == OrderType.ongoing,
                      onTap: () => provider.setTab(OrderType.ongoing),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Completed Delivery',
                      selected: provider.selectedTab == OrderType.Completed,
                      onTap: () => provider.setTab(OrderType.Completed),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _pickDate(provider),
                      child: Row(
                        children: [
                          Text(
                            dateStr,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // ── Order List ──
              Expanded(
                child: orders.isEmpty
                    ? _EmptyOrders()
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: orders.length,
                        itemBuilder: (_, i) {
                          final order = orders[i];
                          final isExpanded =
                              provider.expandedOrderId == order.id;
                          return _OrderCard(
                            order: order,
                            isExpanded: isExpanded,
                            onTap: () => provider.toggleExpand(order.id),
                          );
                        },
                      ),
              ),
            ],
          ),

          // ── Bottom Nav ──
          bottomNavigationBar: _BottomNav(currentIndex: 0),
        );
      },
    );
  }
}

// ─── Tab Chip ────────────────────────────────────────────────────
class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? kPrimary : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black54,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─── Empty State
class _EmptyOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'No New Orders',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Order Card (collapsed + expanded)
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool isExpanded;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          // ── Collapsed header ──
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child:
                        //order number
                        Text(
                          'Order No.\n#${order.orderNumber}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  ),
                  StatusChip(status: order.status),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded content ──
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pickup center
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    iconColor: kPrimary,
                    title: order.pickupCenter,
                    subtitle: order.pickupAddress,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _IconBtn(
                          icon: Icons.call_outlined,
                          onTap: () => _call(order.customerPhone),
                        ),
                        const SizedBox(width: 8),
                        _IconBtn(
                          icon: Icons.navigation_outlined,
                          color: kPrimary,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DpMapScreen(order: order),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Customer
                  _InfoRow(
                    icon: Icons.person_outline,
                    iconColor: Colors.orange,
                    title: order.customerName,
                    trailing: _IconBtn(
                      icon: Icons.call_outlined,
                      onTap: () => _call(order.customerPhone),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Items
                  ...order.items.map((item) => _ItemRow(item: item)),
                  const SizedBox(height: 8),

                  // Delivery address
                  _InfoRow(
                    icon: Icons.home_outlined,
                    iconColor: Colors.red,
                    title: 'Delivery',
                    subtitle: order.deliveryAddress,
                    trailing: _IconBtn(
                      icon: Icons.navigation_outlined,
                      color: kPrimary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DpMapScreen(order: order),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Amount + paid
                  Row(
                    children: [
                      Text(
                        '₹ ${order.amount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (order.isPaid)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00B86B).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.check_circle,
                                size: 12,
                                color: Color(0xFF00B86B),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Paid',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF00B86B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Delivery by + time left
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kPrimaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Delivery Pickup By',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                _formatDeliveryBy(order.deliveryBy),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 12,
                        //     vertical: 6,
                        //   ),
                        //   decoration: BoxDecoration(
                        //     color: Colors.white,
                        //     borderRadius: BorderRadius.circular(8),
                        //     border: Border.all(color: Colors.grey.shade200),
                        //   ),
                        //   child: Column(
                        //     children: [
                        //       const Text(
                        //         'TIME LEFT',
                        //         style: TextStyle(
                        //           fontSize: 9,
                        //           color: Colors.black45,
                        //         ),
                        //       ),
                        //       Text(
                        //         _timeLeft(order.deliveryBy),
                        //         style: const TextStyle(
                        //           fontSize: 13,
                        //           fontWeight: FontWeight.bold,
                        //           color: kPrimary,
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Update status + Confirm pickup
                  Row(
                    children: [Expanded(child: _StatusDropdown(order: order))],
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Provider.of<OrdersProvider>(
                          context,
                          listen: false,
                        ).confirmPickup(order.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Update',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDeliveryBy(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now).inDays;
    final prefix = diff >= 1 ? 'Tomorrow' : 'Today';
    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} PM';
    final day =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    return '$prefix\n$time, $day';
  }

  String _timeLeft(DateTime dt) {
    final diff = dt.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return '${h.toString().padLeft(1, '0')}:${m.toString().padLeft(2, '0')} Hrs';
  }

  void _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

// ─── Status Dropdown ──────────────────────────────────────────────
class _StatusDropdown extends StatelessWidget {
  final OrderModel order;
  const _StatusDropdown({required this.order});

  @override
  Widget build(BuildContext context) {
    final nextStatuses = OrderStatusFlow.next(order.status);

    // If no next state → show text instead of dropdown
    if (nextStatuses.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          OrderStatusFlow.label(order.status),
          style: const TextStyle(fontSize: 13),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          hint: Text(
            OrderStatusFlow.label(order.status),
            style: const TextStyle(fontSize: 13),
          ),
          items: nextStatuses.map((status) {
            return DropdownMenuItem(
              value: status,
              child: Text(
                OrderStatusFlow.label(status),
                style: const TextStyle(fontSize: 13),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              Provider.of<OrdersProvider>(
                context,
                listen: false,
              ).updateStatus(order.id, val);
            }
          },
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItem item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Item image
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kPrimaryLight,
              borderRadius: BorderRadius.circular(8),
              image: item.imageUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(item.imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: item.imageUrl.isEmpty
                ? const Icon(Icons.fastfood, color: kPrimary, size: 22)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${item.weight}  Qty: ${item.qty}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconBtn({
    required this.icon,
    this.color = Colors.black54,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// ─── Status Chip ──────────────────────────────────────────────────
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case 'pickup_pending':
        bg = Colors.orange.shade50;
        text = Colors.orange;
        label = 'Pickup Pendingggg';
        break;
      case 'picked_up':
        bg = kPrimaryLight;
        text = kPrimary;
        label = 'Picked Up';
        break;
      case 'out_for_delivery':
        bg = Colors.blue.shade50;
        text = Colors.blue;
        label = 'Out for Delivery';
        break;
      case 'delivered':
        bg = const Color(0xFF00B86B).withOpacity(0.1);
        text = const Color(0xFF00B86B);
        label = 'Delivered';
        break;
      case 'failed':
        bg = Colors.red.shade50;
        text = Colors.red;
        label = 'Delivery Failed';
        break;
      case 'rescheduled':
        bg = Colors.purple.shade50;
        text = Colors.purple;
        label = 'Rescheduled';
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: text,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Bottom Nav ────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: kPrimary,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Account',
        ),
      ],
      onTap: (i) {
        if (i == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DpAccountScreen()),
          );
        }
      },
    );
  }
}
