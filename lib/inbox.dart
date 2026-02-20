import 'package:flutter/cupertino.dart';
import 'top_header.dart';
import 'topup.dart';
import 'app_state.dart';


class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  double totalCredit = 0.0;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: Column(
          children: [
            // Top Header
            TopHeader(
              accountName: 'Dodge Challenger',
              totalCredit: AppState.totalCredit,
              onTap: () async {
                final result = await Navigator.push<double>(
                  context,
                  CupertinoPageRoute(builder: (_) => const TopUpPage()),
                );
                if (result != null && result > 0) {
                  setState(() {
                    totalCredit += result;
                  });
                }
              },
            ),

            // Page Title
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Inbox',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Inbox List
            Expanded(
              child: ListView(
                children: const [
                  _SectionHeader("Updates"),

                  // January 30
                  _DateHeader("January 30, 2026"),
                  _InboxItem(
                    title: "NLEX Live Traffic Situation",
                    subtitle: "Heavy congestion near Balintawak...",
                  ),
                  _InboxItem(
                    title: "Safety Repair Works at San Fernando Interchange",
                    subtitle: "#NLEXMotoristAdvisory...",
                  ),
                  _InboxItem(
                    title: "Construction Works for NLEX-C5 Northlink Segment",
                    subtitle: "#NLEXMotoristAdvisory...",
                  ),
                  _InboxItem(
                    title: "Construction of Sto. Tomas Interchange Project",
                    subtitle: "#NLEXMotoristAdvisory...",
                  ),
                  _InboxItem(
                    title: "NLEX Live Traffic Situation",
                    subtitle: "Moderate flow in Bocaue area...",
                  ),
                  _InboxItem(
                    title: "Pavement Repair Works",
                    subtitle: "#NLEXMotoristAdvisory...",
                  ),

                  // January 29
                  _DateHeader("January 29, 2026"),
                  _InboxItem(
                    title: "NLEX Live Traffic Situation",
                    subtitle: "Slow moving traffic near Valenzuela...",
                  ),
                  _InboxItem(
                    title: "NLEX Live Traffic Situation",
                    subtitle: "Light traffic northbound...",
                  ),
                  _InboxItem(
                    title: "NLEX Live Traffic Situation",
                    subtitle: "Road clearing operations ongoing...",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==============================
// Section Header
// ==============================
class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: CupertinoColors.systemGrey,
          ),
        ),
      ),
    );
  }
}

// ==============================
// Date Header
// ==============================
class _DateHeader extends StatelessWidget {
  final String date;

  const _DateHeader(this.date);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(
        date,
        style: const TextStyle(
          fontSize: 13,
          color: CupertinoColors.systemGrey,
        ),
      ),
    );
  }
}

// ==============================
// Inbox Item
// ==============================
class _InboxItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool unread;

  const _InboxItem({
    required this.title,
    required this.subtitle,
    this.unread = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CupertinoColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.activeBlue,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: CupertinoColors.systemOrange,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
