import 'package:flutter/material.dart';
import 'package:mgcollection_app/views/user/screens/theme.dart';
import 'package:mgcollection_app/widget/cutom_buttonwidget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Checkoutpage extends StatefulWidget {
  final Map<String, dynamic> product;

  const Checkoutpage({
    super.key,
    required this.product,
  });

  @override
  State<Checkoutpage> createState() => _CheckoutpageState();
}

class _CheckoutpageState extends State<Checkoutpage> {
  String selectedPayment = "Cash on Delivery";
  bool placingOrder = false;

  double get price {
    final value = widget.product['price'];
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  int get quantity {
    final value = widget.product['quantity'];
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 1;
    return 1;
  }

  String get productName => widget.product['name']?.toString() ?? 'Product';
  String get productImage => widget.product['image']?.toString() ?? '';

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final double subtotal = price * quantity;
    const double shipping = 40;
    final double totalPrice = subtotal + shipping;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Contact & Delivery',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    infoRow(
                      context,
                      icon: Icons.email_outlined,
                      title: 'mail@gmail.com',
                      subtitle: 'Email',
                    ),
                    const SizedBox(height: 14),
                    infoRow(
                      context,
                      icon: Icons.phone_outlined,
                      title: '+91 9876543210',
                      subtitle: 'Phone',
                    ),
                    const SizedBox(height: 14),
                    infoRow(
                      context,
                      icon: Icons.location_on_outlined,
                      title: 'Kinfra, Calicut',
                      subtitle: 'Address',
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/images/locationimage.png',
                        fit: BoxFit.cover,
                        height: 145,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          height: 145,
                          width: double.infinity,
                          color: AppColors.mutedSurface(context),
                          child: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.mutedText(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => showPaymentOptions(context),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.mutedSurface(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.payment_rounded,
                                  color: isDark
                                      ? AppColors.accentLight
                                      : AppColors.accent,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  selectedPayment,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.mutedText(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.mutedSurface(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              productImage,
                              height: 82,
                              width: 82,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 82,
                                width: 82,
                                color: Theme.of(context).cardColor,
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  color: AppColors.mutedText(context),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  productName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Quantity: $quantity',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.mutedText(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '₹${price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.accentLight
                                        : AppColors.accent,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    priceRow(
                      context,
                      'Subtotal',
                      '₹${subtotal.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 10),
                    priceRow(
                      context,
                      'Shipping',
                      '₹${shipping.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 10),
                    priceRow(context, 'Delivery', 'Tomorrow'),
                    Divider(height: 28, color: AppColors.border(context)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Cost',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          '₹${totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mutedSurface(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.local_offer_outlined,
                                size: 20,
                                color: isDark
                                    ? AppColors.accentLight
                                    : AppColors.accent,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Apply Coupon',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    CustomButton(
                      label: 'Pay with $selectedPayment',
                      loading: placingOrder,
                      onPressed: placingOrder
                          ? null
                          : () => placeOrder(selectedPayment),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border(context)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  void showPaymentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Select Payment Method',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              paymentTile(
                icon: Icons.money_rounded,
                title: 'Cash on Delivery',
              ),
              paymentTile(
                icon: Icons.account_balance_wallet_rounded,
                title: 'MGCollection Wallet',
              ),
              paymentTile(
                icon: Icons.payment_rounded,
                title: 'UPI / Google Pay',
              ),
              paymentTile(
                icon: Icons.credit_card_rounded,
                title: 'Card Payment',
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget paymentTile({
    required IconData icon,
    required String title,
  }) {
    final isSelected = selectedPayment == title;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon, color: isSelected ? AppColors.accent : null),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.emerald)
          : null,
      onTap: () {
        setState(() => selectedPayment = title);
        Navigator.pop(context);
      },
    );
  }

  Future<void> placeOrder(String method) async {
    setState(() => placingOrder = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      await Supabase.instance.client.from('orders').insert({
        'user_id': user.id,
        'product_id': widget.product['id'],
        'product_name': productName,
        'price': price,
        'quantity': quantity,
        'payment_method': method,
        'status': 'Pending',
        'image': productImage,
        'total_price': price * quantity + 40,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => placingOrder = false);
    }
  }
}

Widget priceRow(BuildContext context, String title, String price) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: TextStyle(color: AppColors.mutedText(context), fontSize: 14),
      ),
      Text(
        price,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ],
  );
}

Widget infoRow(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
}) {
  final isDark = AppColors.isDark(context);
  return Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.mutedSurface(context),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.accentLight : AppColors.accent,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
