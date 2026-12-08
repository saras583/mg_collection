import 'package:flutter/material.dart';
import 'package:mgcollection_app/views/user/screens/theme.dart';
import 'package:mgcollection_app/widget/cutom_buttonwidget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MGWalletScreen extends StatefulWidget {
  const MGWalletScreen({super.key});

  @override
  State<MGWalletScreen> createState() => _MGWalletScreenState();
}

class _MGWalletScreenState extends State<MGWalletScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  double balance = 0.0;
  List<Map<String, dynamic>> transactions = [];
  RealtimeChannel? _walletChannel;

  @override
  void initState() {
    super.initState();
    loadWallet();
    _subscribeToWallet();
  }

  @override
  void dispose() {
    _walletChannel?.unsubscribe();
    super.dispose();
  }

  void _subscribeToWallet() {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    _walletChannel = supabase
        .channel('wallet_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'wallets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            final newBalance =
                (payload.newRecord['balance'] as num?)?.toDouble() ?? 0.0;
            if (!mounted) return;
            setState(() => balance = newBalance);
            _loadTransactions();
          },
        )
        .subscribe();
  }

  Future<void> loadWallet() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() => loading = false);
      return;
    }

    try {
      final wallet = await supabase
          .from('wallets')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (wallet == null) {
        await supabase.from('wallets').insert({
          'user_id': user.id,
          'balance': 0,
        });
        balance = 0.0;
      } else {
        balance = (wallet['balance'] as num?)?.toDouble() ?? 0.0;
      }

      await _loadTransactions();

      if (!mounted) return;
      setState(() => loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _loadTransactions() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final history = await supabase
          .from('wallet_transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        transactions = List<Map<String, dynamic>>.from(history);
      });
    } catch (e) {
      debugPrint('Load transactions error: $e');
    }
  }

  Future<void> addMoney(double amount) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final newBalance = balance + amount;

      await supabase.from('wallets').update({
        'balance': newBalance,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('user_id', user.id);

      await supabase.from('wallet_transactions').insert({
        'user_id': user.id,
        'amount': amount,
        'type': 'credit',
        'title': 'Money Added',
        'description': 'Added to MG Wallet',
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Money added to wallet')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void showAddMoneySheet() {
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Top Up MG Wallet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['500', '1000', '2000', '5000'].map((preset) {
                return ActionChip(
                  label: Text('+ ₹$preset'),
                  onPressed: () {
                    amountController.text = preset;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              label: 'Add Money',
              onPressed: () {
                final amount =
                    double.tryParse(amountController.text.trim()) ?? 0;
                if (amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter valid amount')),
                  );
                  return;
                }
                Navigator.pop(context);
                addMoney(amount);
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    if (type == 'debit') return AppColors.crimson;
    if (type == 'refund') return AppColors.emerald;
    return AppColors.accent;
  }

  IconData _typeIcon(String type) {
    if (type == 'debit') return Icons.arrow_upward_rounded;
    if (type == 'refund') return Icons.replay_rounded;
    return Icons.arrow_downward_rounded;
  }

  String _amountText(Map<String, dynamic> item) {
    final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
    final type = item['type']?.toString() ?? 'credit';
    return type == 'debit'
        ? '- ₹${amount.toStringAsFixed(2)}'
        : '+ ₹${amount.toStringAsFixed(2)}';
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MG Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: loadWallet,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadWallet,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF0F172A),
                          Color(0xFF1E3A8A),
                          AppColors.accent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.28),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'AVAILABLE BALANCE',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'MG PAY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '₹${balance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton.icon(
                          onPressed: showAddMoneySheet,
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Add Money'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${transactions.length} total',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (transactions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: Text(
                          'No transactions yet',
                          style: TextStyle(color: AppColors.mutedText(context)),
                        ),
                      ),
                    ),
                  ...transactions.map((item) {
                    final type = item['type']?.toString() ?? 'credit';
                    final color = _typeColor(type);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border(context)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.2 : 0.03,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(_typeIcon(type), color: color, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title']?.toString() ?? 'Wallet',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item['description'] ?? ''} • ${_formatDate(item['created_at']?.toString())}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedText(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _amountText(item),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
