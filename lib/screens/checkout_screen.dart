import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../utils/app_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/custom_button.dart';
import '../widgets/price_row.dart';
import '../widgets/product_image.dart';
import 'order_confirmation_screen.dart';

/// Collects the delivery details, shows the order summary and places the
/// order. Payment is always "Cash on Delivery" (demo), so no card details are
/// ever asked.
///
/// [fromCart] is true when the items come from the cart (the cart is emptied
/// after the order) and false for "Buy Now" (the cart is left untouched).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.items,
    required this.fromCart,
  });

  final List<CartItem> items;
  final bool fromCart;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController =
      TextEditingController(text: AuthService.instance.currentUser?.name);
  final TextEditingController _phoneController =
      TextEditingController(text: AuthService.instance.currentUser?.phone);
  final TextEditingController _addressController = TextEditingController();
  bool _isPlacing = false;

  double get _subtotal =>
      widget.items.fold(0.0, (sum, item) => sum + item.total);

  double get _deliveryFee => CartService.deliveryFeeFor(_subtotal);

  double get _total => _subtotal + _deliveryFee;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      showAppSnack(context, 'Please fix the highlighted fields');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isPlacing = true);

    // A short pause so the user sees the "processing" spinner.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final Order order = OrderService.instance.placeOrder(
      items: widget.items,
      name: _nameController.text,
      phone: _phoneController.text,
      address: _addressController.text,
    );

    if (widget.fromCart) {
      CartService.instance.clear();
    }

    // Open the confirmation and remove every screen above the main screen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(order: order),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            const _SectionTitle('Delivery details'),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: appInputDecoration(
                label: 'Full name',
                icon: Icons.person_outline_rounded,
              ),
              validator: (value) {
                final String text = (value ?? '').trim();
                if (text.isEmpty) return 'Please enter your name';
                if (text.length < 3) return 'Name is too short';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: appInputDecoration(
                label: 'Phone number',
                icon: Icons.phone_outlined,
              ),
              validator: (value) {
                final String digits =
                    (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
                if (digits.isEmpty) return 'Please enter your phone number';
                if (!RegExp(r'^\+?\d{10,14}$').hasMatch(digits)) {
                  return 'Enter a valid phone number (10-14 digits)';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressController,
              minLines: 3,
              maxLines: 3,
              keyboardType: TextInputType.streetAddress,
              textCapitalization: TextCapitalization.sentences,
              decoration: appInputDecoration(
                label: 'Delivery address',
                hint: 'House no, street, area, city',
                icon: Icons.location_on_outlined,
              ),
              validator: (value) {
                final String text = (value ?? '').trim();
                if (text.isEmpty) return 'Please enter your delivery address';
                if (text.length < 10) {
                  return 'Please enter a complete address';
                }
                return null;
              },
            ),

            const _SectionTitle('Payment method'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.orange, width: 1.4),
              ),
              child: const Row(
                children: [
                  Icon(Icons.payments_outlined, color: AppColors.orange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cash on Delivery',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Pay when your order arrives. This is a demo app, '
                          'so no payment details are collected.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.check_circle_rounded, color: AppColors.orange),
                ],
              ),
            ),

            const _SectionTitle('Order summary'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  for (final item in widget.items) ...[
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: ProductImage(
                              url: item.product.imageUrl,
                              category: item.product.category,
                              padding: const EdgeInsets.all(3),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              Text(
                                'Qty ${item.quantity} x '
                                '${formatPrice(item.product.price)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatPrice(item.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Divider(),
                  const SizedBox(height: 8),
                  PriceRow(label: 'Subtotal', value: formatPrice(_subtotal)),
                  PriceRow(
                    label: 'Delivery fee',
                    value: _deliveryFee == 0
                        ? 'FREE'
                        : formatPrice(_deliveryFee),
                    valueColor: _deliveryFee == 0 ? AppColors.success : null,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Divider(),
                  ),
                  PriceRow(
                    label: 'Total',
                    value: formatPrice(_total),
                    bold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: CustomButton(
            label: 'Place Order  ·  ${formatPrice(_total)}',
            icon: Icons.check_circle_outline_rounded,
            expanded: true,
            isLoading: _isPlacing,
            onPressed: _placeOrder,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
