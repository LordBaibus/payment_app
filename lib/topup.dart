import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'app_state.dart';
import 'package:hive/hive.dart';


class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});

  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  final String apiKey =
      "xnd_development_DSG7HbBeJKpUjiRguG9LxTH6qr5okg26rIdfAN5HbHgqNn9BpseBeLTWCR006O8";
  final TextEditingController _amountController = TextEditingController();

  double topupAmount = 0;
  bool _isProcessing = false;
  Timer? _pollingTimer;

  // ======================
  // Payment Logic
  // ======================
  Future<void> payNow() async {
    if (_isProcessing) return;

    if (topupAmount <= 0) {
      _showErrorDialog("Invalid Amount", "Please enter a top up amount greater than 0.");
      return;
    }

    setState(() => _isProcessing = true);

    _showProcessingDialog();

    try {
      final invoiceData = await _createInvoice(topupAmount);
      if (!mounted) return;

      _startStatusPolling(invoiceData['id']);

      await Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (_) => PaymentPage(
            paymentLink: invoiceData['invoice_url'],
            onPageLoaded: () {
              if (Navigator.of(context, rootNavigator: true).canPop()) {
                Navigator.of(context, rootNavigator: true).pop(); // closes waiting dialog
              }
            },
          ),
        ),
      );


      // Stop polling after returning from payment
      _pollingTimer?.cancel();
      _pollingTimer = null;

    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<Map<String, dynamic>> _createInvoice(double amount) async {
    final url = "https://api.xendit.co/v2/invoices";
    final auth = 'Basic ${base64Encode(utf8.encode("$apiKey:"))}';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Authorization": auth,
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "external_id": "rfid-topup-${DateTime.now().millisecondsSinceEpoch}",
        "amount": amount.toInt(),
      }),
    );

    return jsonDecode(response.body);
  }

  void _startStatusPolling(String invoiceId) {
    final auth = 'Basic ${base64Encode(utf8.encode("$apiKey:"))}';

    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final response = await http.get(
        Uri.parse("https://api.xendit.co/v2/invoices/$invoiceId"),
        headers: {
          "Authorization": auth,
          "Content-Type": "application/json",
        },
      );
      final data = jsonDecode(response.body);

      if (data["status"] == "PAID") {
        timer.cancel();
        _pollingTimer = null;

        if (!mounted) return;

        final box = Hive.box("database");

        double currentCredit = box.get("totalCredit", defaultValue: 0.0);

        double newTotal = currentCredit + topupAmount;

        box.put("totalCredit", newTotal);

        if (Navigator.canPop(context)) Navigator.pop(context); // close payment
        if (Navigator.canPop(context)) Navigator.pop(context, topupAmount); // return amount

      }
    });
  }

  void _setAmount(double amount) {
    setState(() {
      topupAmount = amount;
      _amountController.text = amount.toStringAsFixed(0);
    });
  }

  bool get _isValidAmount => topupAmount > 0 && !_isProcessing;

  void _showErrorDialog(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showProcessingDialog() {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const CupertinoAlertDialog(
        title: CupertinoActivityIndicator(),
        content: Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('Waiting for the Payment Page'),
        ),
      ),
    );
  }

  // ======================
  // UI
  // ======================
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => Navigator.pop(context),
        ),
        middle: const Text('Top Up RFID'),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select account to top up',
                style: TextStyle(fontSize: 14, color: CupertinoColors.systemGrey),
              ),
              const SizedBox(height: 8),
              _accountSelector(),
              const SizedBox(height: 20),
              const Text(
                'Top up amount',
                style: TextStyle(fontSize: 14, color: CupertinoColors.systemGrey),
              ),
              const SizedBox(height: 8),
              _amountInputField(),
              const SizedBox(height: 16),
              _presetAmountButtons(),
              const Spacer(),
              _nextButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accountSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Dodge Challenger'),
          Icon(CupertinoIcons.chevron_down),
        ],
      ),
    );
  }

  Widget _amountInputField() {
    return CupertinoTextField(
      controller: _amountController,
      placeholder: 'Enter Amount',
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      padding: const EdgeInsets.all(14),
      onChanged: (value) {
        setState(() {
          topupAmount = double.tryParse(value) ?? 0.0;
        });
      },
    );
  }

  Widget _presetAmountButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _presetButton(200),
        _presetButton(500),
        _presetButton(1000),
      ],
    );
  }

  Widget _presetButton(double amount) {
    return GestureDetector(
      onTap: () => _setAmount(amount),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: CupertinoColors.activeBlue),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          amount.toStringAsFixed(2),
          style: const TextStyle(
            color: CupertinoColors.activeBlue,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _nextButton() {
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton(
        color: CupertinoColors.activeBlue,
        borderRadius: BorderRadius.circular(12),
        onPressed: payNow,
        child: const Text(
          'Next',
          style: TextStyle(
            color: CupertinoColors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ======================
// Payment Page
// ======================
class PaymentPage extends StatefulWidget {
  final String paymentLink;
  final VoidCallback onPageLoaded; // 🔴 ADD THIS

  const PaymentPage({
    super.key,
    required this.paymentLink,
    required this.onPageLoaded,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            widget.onPageLoaded(); // 🔴 Tell parent to close dialog
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentLink));
  }


  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text("Payment"),
      ),
      child: SafeArea(
        child: WebViewWidget(controller: controller),
      ),
    );
  }
}
