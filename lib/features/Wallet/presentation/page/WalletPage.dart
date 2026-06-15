import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/core/util/common.dart';
import 'package:versomarket/features/Wallet/presentation/manager/WalletBloc.dart';
import 'package:versomarket/features/Wallet/presentation/manager/WalletEvent.dart';
import 'package:versomarket/features/Wallet/presentation/manager/WalletState.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    final userId = await getCoreUserId();
    if (mounted) {
      context
          .read<WalletBloc>()
          .add(LoadWalletBalanceEvent(userId: userId));
    }
  }

  Future<void> _chargeWallet() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال مبلغ صحيح')),
      );
      return;
    }
    final userId = await getCoreUserId();
    if (mounted) {
      context
          .read<WalletBloc>()
          .add(ChargeWalletEvent(userId: userId, amount: amount));
      _amountController.clear();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('محفظتي'),
        centerTitle: true,
      ),
      body: BlocConsumer<WalletBloc, WalletState>(
        listener: (context, state) {
          if (state is WalletCharged) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'تم شحن المحفظة! الرصيد الجديد: ${state.wallet.balance} ${state.wallet.currency}',
                ),
                backgroundColor: Colors.green,
              ),
            );
            _loadBalance();
          } else if (state is WalletError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Balance Card
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceXL),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.accent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusXL),
                    boxShadow: AppTheme.shadowMD,
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded,
                          color: Colors.white, size: 48),
                      const SizedBox(height: AppTheme.spaceMD),
                      const Text(
                        'رصيد المحفظة',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: AppTheme.spaceSM),
                      if (state is WalletLoading)
                        const CircularProgressIndicator(
                            color: Colors.white)
                      else if (state is WalletLoaded ||
                          state is WalletCharged)
                        Text(
                          '${(state is WalletLoaded ? state.wallet : (state as WalletCharged).wallet).balance.toStringAsFixed(0)} \$',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        const Text(
                          '— \$',
                          style: TextStyle(
                              color: Colors.white, fontSize: 40),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: AppTheme.spaceXL),

                // Charge Section
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceLG),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusLG),
                    boxShadow: AppTheme.shadowSM,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'شحن المحفظة',
                        style: AppTheme.headingMedium,
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: AppTheme.spaceMD),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          hintText: 'أدخل المبلغ',
                          suffixText: '\$',
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMD),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMD),
                            borderSide:
                                const BorderSide(color: AppTheme.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMD),

                      // Quick amount chips
                      Wrap(
                        spacing: 8,
                        children: [1000, 2000, 5000, 10000].map((v) {
                          return ActionChip(
                            label: Text('$v ر'),
                            onPressed: () {
                              _amountController.text = v.toString();
                            },
                            backgroundColor: AppTheme.primarySurface,
                            labelStyle: const TextStyle(
                                color: AppTheme.primary),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: AppTheme.spaceMD),
                      ElevatedButton.icon(
                        onPressed: state is WalletLoading
                            ? null
                            : _chargeWallet,
                        icon: const Icon(Icons.add_card_rounded),
                        label: const Text('شحن الآن'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: AppTheme.spaceMD),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMD),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
