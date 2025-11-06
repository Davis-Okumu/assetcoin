import 'package:flutter/material.dart';
import '../../controllers/wallet_controller.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/forms/number_input.dart';
import '../../utils/validators.dart';
import '../../themes/colors.dart';

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({Key? key}) : super(key: key);

  @override
  _WithdrawPageState createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final WalletController _walletController = WalletController();

  bool _isLoading = false;

  void _handleWithdraw() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount to withdraw')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _walletController.withdraw(amount);
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Withdrawal successful')));
        _amountController.clear();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Withdrawal failed')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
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
      appBar: AppBar(
        title: const Text('Withdraw Funds'),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Available Balance: \$${_walletController.fiatBalance.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.subtitle1,
              ),
              const SizedBox(height: 20),
              NumberInput(
                controller: _amountController,
                labelText: 'Amount to Withdraw',
                hintText: 'Enter amount in USD',
                validator: Validators.requiredNumber,
              ),
              const SizedBox(height: 30),
              CustomButton(
                text: _isLoading ? 'Processing...' : 'Withdraw',
                onPressed: _isLoading ? null : _handleWithdraw,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
