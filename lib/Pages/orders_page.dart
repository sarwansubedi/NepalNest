import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../theme/app_colors.dart';
import 'refund_request_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool isLoading = true;
  List<dynamic> orders = [];
  List<dynamic> refunds = [];
  final Set<int> expandedRefunds = {};

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);

    final ordersData = await ApiService.fetchOrders();
    final refundsData = await ApiService.fetchRefunds();

    if (!mounted) return;

    setState(() {
      orders = ordersData;
      refunds = refundsData;
      isLoading = false;
    });
  }

  Map<String, dynamic>? getRefund(int orderId) {
    for (final refund in refunds) {
      if (refund is Map<String, dynamic>) {
        if ((refund["order"] ?? "").toString() == orderId.toString()) {
          return refund;
        }
      }
    }
    return null;
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "processing":
        return Colors.blue;
      case "shipped":
        return Colors.purple;
      case "paid":
      case "approved":
      case "delivered":
        return Colors.green;
      case "failed":
      case "cancelled":
      case "rejected":
        return Colors.red;
      case "refunded":
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  String formatMoney(dynamic value) {
    final number = double.tryParse(value.toString()) ?? 0.0;
    return "\$ ${number.toStringAsFixed(2)}";
  }

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      return "$day/$month/$year";
    } catch (_) {
      return "Unknown";
    }
  }

  void copyTracking(String tracking) {
    Clipboard.setData(ClipboardData(text: tracking));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tracking number copied"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Widget buildChip(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryRed),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget buildInfoRow(String label, String value, {Color? valueColor}) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textGray,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.textDark,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProductItem(Map item) {
    final productName = (item["product_name"] ?? "Product").toString();
    final productImage = (item["product_image"] ?? "").toString();
    final quantity = item["quantity"] ?? 1;
    final price = item["price"] ?? "0.00";
    final subtotal = item["subtotal"] ?? price;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          productImage.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    productImage,
                    width: 62,
                    height: 62,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                )
              : Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Qty: $quantity",
                  style: const TextStyle(
                    color: AppColors.textGray,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Unit Price: ${formatMoney(price)}",
                  style: const TextStyle(
                    color: AppColors.textGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatMoney(subtotal),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.accentGreen,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRefundCard(Map refund) {
    final int refundId = int.tryParse((refund["id"] ?? "0").toString()) ?? 0;
    final bool isExpanded = expandedRefunds.contains(refundId);

    final status = (refund["status"] ?? "").toString();
    final reason = (refund["reason"] ?? "").toString();
    final trackingId = (refund["tracking_id"] ?? "").toString();
    final adminNote = (refund["admin_note"] ?? "").toString();
    final createdAt = (refund["created_at"] ?? "").toString();
    final refundImage = (refund["refund_image"] ?? "").toString();

    return Container(
      margin: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.30)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  expandedRefunds.remove(refundId);
                } else {
                  expandedRefunds.add(refundId);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.assignment_return, color: Colors.orange),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "Refund Request",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  buildChip(status, getStatusColor(status), Icons.info_outline),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildInfoRow("Tracking", trackingId),
                  buildInfoRow(
                    "Submitted",
                    createdAt.isNotEmpty ? formatDate(createdAt) : "Unknown",
                  ),
                  if (reason.isNotEmpty) buildInfoRow("Reason", reason),
                  if (adminNote.isNotEmpty)
                    buildInfoRow(
                      "Admin Note",
                      adminNote,
                      valueColor: AppColors.primaryRed,
                    ),
                  if (refundImage.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        refundImage,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 120,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text("Unable to load refund image"),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildOrderCard(Map order) {
    final orderId = order["id"];
    final tracking = (order["tracking_number"] ?? "").toString();
    final status = (order["status"] ?? "").toString();
    final payment = (order["payment_status"] ?? "").toString();
    final total = order["total_amount"] ?? "0";
    final createdAt = (order["created_at"] ?? "").toString();
    final items = order["items"] as List<dynamic>? ?? [];

    final refund = getRefund(orderId);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping, color: AppColors.primaryRed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tracking,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              InkWell(
                onTap: () => copyTracking(tracking),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.copy,
                    size: 18,
                    color: AppColors.textGray,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              buildChip(status, getStatusColor(status), Icons.inventory_2_outlined),
              buildChip(payment, getStatusColor(payment), Icons.payments_outlined),
            ],
          ),
          const SizedBox(height: 14),
          buildInfoRow(
            "Date",
            createdAt.isNotEmpty ? formatDate(createdAt) : "Unknown",
          ),
          buildInfoRow("Tracking", tracking),
          buildInfoRow(
            "Total",
            formatMoney(total),
            valueColor: AppColors.primaryRed,
          ),
          const SizedBox(height: 14),
          buildSectionTitle("Products", Icons.shopping_bag_outlined),
          ...items.map((item) {
            if (item is Map<String, dynamic>) {
              return buildProductItem(item);
            }
            if (item is Map) {
              return buildProductItem(Map<String, dynamic>.from(item));
            }
            return const SizedBox.shrink();
          }),
          if (refund != null) buildRefundCard(refund),
          if (refund == null &&
              status.toLowerCase() == "delivered" &&
              payment.toLowerCase() == "paid")
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final userId = prefs.getInt("user_id");

                    if (userId == null) return;

                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RefundRequestPage(
                          userId: userId,
                          orderId: orderId,
                          trackingId: tracking,
                        ),
                      ),
                    );

                    if (result == true) {
                      fetchData();
                    }
                  },
                  icon: const Icon(Icons.assignment_return),
                  label: const Text("Request Refund"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 70,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            "No Orders Yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Your purchased items will appear here",
            style: TextStyle(
              color: AppColors.textGray,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryRed,
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchData,
              color: AppColors.primaryRed,
              child: orders.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 180),
                        buildEmptyState(),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return buildOrderCard(order);
                      },
                    ),
            ),
    );
  }
}