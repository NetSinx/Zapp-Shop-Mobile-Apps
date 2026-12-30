import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/cart_service.dart';
import '../utils/error_messages.dart';
import '../widgets/simulated_qr_code.dart';
import 'orders_page.dart';

enum PaymentType { virtualAccount, qris, cod }

class PaymentPage extends StatefulWidget {
  final String customerName;
  final String shippingAddress;
  final PaymentType paymentType;
  final String paymentMethodLabel;

  const PaymentPage({
    super.key,
    required this.customerName,
    required this.shippingAddress,
    required this.paymentType,
    required this.paymentMethodLabel,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const Map<String, String> _vaBankPrefixes = {
    'BCA': '3901',
    'BRI': '8881',
    'BNI': '8808',
    'Mandiri': '8950',
  };

  final Random _random = Random();

  String _selectedBank = 'BCA';
  late String _vaNumber;
  late String _qrisPayload;
  late String _qrisRefId;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _vaNumber = _generateVaNumber(_selectedBank);
    _regenerateQris();
  }

  String _generateVaNumber(String bank) {
    final prefix = _vaBankPrefixes[bank] ?? '8808';
    final buffer = StringBuffer(prefix);
    for (var i = 0; i < 12; i++) {
      buffer.write(_random.nextInt(10));
    }
    return buffer.toString();
  }

  String _formatVaDigits(String raw) {
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  void _regenerateQris() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final randPart = List.generate(8, (_) => _random.nextInt(10)).join();
    _qrisRefId = 'QRIS-ZAPP-$randPart';
    _qrisPayload =
        '00020101021226580014ID.ZAPPSHOP.SIM0215$_qrisRefId-$ts'
        '53038405406${CartService.instance.totalAmount.toStringAsFixed(2)}';
  }

  Future<void> _copyVa() async {
    await Clipboard.setData(ClipboardData(text: _vaNumber));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Nomor VA $_vaNumber berhasil disalin')),
      );
  }

  Future<void> _confirmPayment() async {
    final cart = CartService.instance;
    if (cart.items.isEmpty) return;

    setState(() {
      _isConfirming = true;
    });

    final String methodLabel;
    final String? reference;
    final String status;

    switch (widget.paymentType) {
      case PaymentType.virtualAccount:
        methodLabel = 'Transfer Bank VA ($_selectedBank)';
        reference = 'VA $_selectedBank • ${_formatVaDigits(_vaNumber)}';
        status = 'Lunas';
      case PaymentType.qris:
        methodLabel = 'E-Wallet (QRIS)';
        reference = _qrisRefId;
        status = 'Lunas';
      case PaymentType.cod:
        methodLabel = 'COD (Bayar di Tempat)';
        reference = 'Bayar Tunai di Tempat';
        status = 'Menunggu COD';
    }

    late final OrderRecord order;
    try {
      order = await cart.placeOrder(
        customerName: widget.customerName,
        shippingAddress: widget.shippingAddress,
        paymentMethod: methodLabel,
        paymentReference: reference,
        status: status,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(friendlyErrorMessage(error))),
          );
      }
      return;
    } finally {
      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
      }
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: Colors.green,
            size: 52,
          ),
          title: const Text('Pembayaran Berhasil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Order ID: ${order.orderId}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text('Status: ${order.status}'),
              const SizedBox(height: 4),
              Text('Metode: ${order.paymentMethod}'),
              if (order.paymentReference != null) ...[
                const SizedBox(height: 4),
                Text(
                  order.paymentReference!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Total: ${CartService.formatUsd(order.totalAmount)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Ke Katalog'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const OrdersPage()),
                  (route) => route.isFirst,
                );
              },
              child: const Text('Lihat Histori Belanja'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Total Tagihan
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Tagihan',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CartService.formatUsd(cart.totalAmount),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Chip(
                  label: Text('${cart.totalItems} item'),
                  backgroundColor: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (widget.paymentType == PaymentType.virtualAccount)
            _buildVirtualAccountSection(theme, colorScheme),
          if (widget.paymentType == PaymentType.qris)
            _buildQrisSection(theme, colorScheme),
          if (widget.paymentType == PaymentType.cod)
            _buildCodSection(theme, colorScheme),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _isConfirming ? null : _confirmPayment,
            icon: _isConfirming
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.verified_rounded),
            label: Text(
              _isConfirming ? 'Memproses...' : 'Konfirmasi Pembayaran',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVirtualAccountSection(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Bank Virtual Account',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _vaBankPrefixes.keys.map((bank) {
                return ChoiceChip(
                  label: Text(bank),
                  selected: _selectedBank == bank,
                  onSelected: (_) {
                    setState(() {
                      _selectedBank = bank;
                      _vaNumber = _generateVaNumber(bank);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text(
              'Nomor Virtual Account ($_selectedBank)',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                _formatVaDigits(_vaNumber),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _copyVa,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Salin Nomor VA'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrisSection(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              'Scan QRIS Zapp Shop',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Kode QR unik dibuat otomatis untuk setiap transaksi',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SimulatedQrCode(data: _qrisPayload, size: 210),
            const SizedBox(height: 14),
            Text(
              'ID Transaksi: $_qrisRefId',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCodSection(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(
              Icons.local_shipping_rounded,
              size: 52,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              'COD (Bayar di Tempat)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Siapkan pembayaran tunai sebesar ${CartService.formatUsd(CartService.instance.totalAmount)} saat pesanan tiba di alamat:\n${widget.shippingAddress}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
