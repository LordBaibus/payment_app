import 'package:flutter/cupertino.dart';
import 'topup.dart';
import 'top_header.dart';
import 'package:hive/hive.dart';

class RFIDPage extends StatefulWidget {
  const RFIDPage({super.key});

  @override
  State<RFIDPage> createState() => _RFIDPageState();
}

class _RFIDPageState extends State<RFIDPage> {
  double totalCredit = 0.0;
  final box = Hive.box("database");

  @override
  void initState() {
    super.initState();
    _loadStoredCredit();
  }

  void _loadStoredCredit() {
    final stored = box.get("totalCredit", defaultValue: 0.0);
    setState(() {
      totalCredit = stored;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: Column(
          children: [
            TopHeader(
              accountName: 'Dodge Challenger',
              totalCredit: totalCredit,
              onTap: () async {
                final result = await Navigator.push<double>(
                  context,
                  CupertinoPageRoute(builder: (_) => const TopUpPage()),
                );

                if (result != null && result > 0) {
                  final newTotal = totalCredit + result;

                  setState(() {
                    totalCredit = newTotal;
                  });

                  box.put("totalCredit", newTotal);
                }
              },
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RFID Accounts',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Accounts',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {},
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: CupertinoColors.systemBlue,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'View other accounts',
                            style: TextStyle(
                              color: CupertinoColors.systemBlue,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // RFID CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CupertinoColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.systemGrey4.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITLE + STAR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Dodge Challenger (NIG 994)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          CupertinoIcons.star_fill,
                          color: CupertinoColors.systemYellow,
                          size: 18,
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Account Number: 213142531345',
                      style: TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // CREDIT + TOP UP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          totalCredit.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          minSize: 0,
                          onPressed: () async {
                            final result = await Navigator.push<double>(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => const TopUpPage(),
                              ),
                            );

                            if (result != null && result > 0) {
                              setState(() {
                                totalCredit += result;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: CupertinoColors.activeBlue,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Top Up',
                              style: TextStyle(
                                color: CupertinoColors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () {}, // does nothing now
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 26),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: CupertinoColors.systemGrey4,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: const [
                      Icon(
                        CupertinoIcons.add,
                        size: 28,
                        color: CupertinoColors.activeBlue,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Add new RFID',
                        style: TextStyle(
                          fontSize: 14,
                          color: CupertinoColors.activeBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
