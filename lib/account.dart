import 'package:flutter/cupertino.dart';
import 'auth.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Column(
                  children: const [
                    Icon(
                      CupertinoIcons.person_alt_circle_fill,
                      size: 90,
                      color: CupertinoColors.systemGrey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Lord Baibus',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'lordbaibus@gmail.com',
                      style: TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              _sectionTitle('My Purchases'),
              _card(
                child: _rowItem(
                  icon: CupertinoIcons.shield,
                  title: 'Insurance',
                  onTap: () {},
                ),
              ),
              _sectionTitle('Other Settings'),
              _card(
                child: Column(
                  children: [
                    _rowItem(
                      icon: CupertinoIcons.person,
                      title: 'My Account Information',
                      subtitle: 'View and edit your profile information',
                      onTap: () {},
                    ),
                    _divider(),
                    _rowItem(
                      icon: CupertinoIcons.lock_shield,
                      title: 'Login & Security',
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const LoginSecurity(),
                          ),
                        );
                      },
                    ),

                    _divider(),
                    _rowItem(
                      icon: CupertinoIcons.creditcard,
                      title: 'My Credit / Debit Cards',
                      subtitle:
                      'Add, view, or delete your different credit / debit cards',
                      onTap: () {},
                    ),
                    _divider(),
                    _rowItem(
                      icon: CupertinoIcons.tag,
                      title: 'My Promo Code',
                      subtitle:
                      'Unlock exclusive perks with this personalized promo code!',
                      onTap: () {},
                    ),
                    _divider(),
                    _rowItem(
                      icon: CupertinoIcons.bell,
                      title: 'Notifications',
                      subtitle:
                      'Manage the notifications you receive from MPT DriveHub',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              _sectionTitle('Legal'),
              _card(
                child: Column(
                  children: [
                    _rowItem(
                      icon: CupertinoIcons.book,
                      title: 'Terms and conditions',
                      onTap: () {},
                    ),
                    _divider(),
                    _rowItem(
                      icon: CupertinoIcons.book,
                      title: 'Privacy notice',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _card(
                child: _rowItem(
                  icon: CupertinoIcons.square_arrow_right,
                  title: 'Log out',
                  onTap: () {
                    showCupertinoDialog(
                      context: context,
                      builder: (context) => CupertinoAlertDialog(
                        title: const Text("Log Out"),
                        content: const Text("Are you sure you want to log out?"),
                        actions: [
                          CupertinoDialogAction(
                            child: const Text("Cancel"),
                            onPressed: () {
                              Navigator.pop(context); // just close dialog
                            },
                          ),
                          CupertinoDialogAction(
                            isDestructiveAction: true,
                            child: const Text("Log Out"),
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                CupertinoPageRoute(builder: (_) => const Login()),
                                    (route) => false, // remove ALL previous pages
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //HELPERS

  static Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: CupertinoColors.systemBlue,
        ),
      ),
    );
  }

  static Widget _card({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: CupertinoColors.systemGrey4,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  static Widget _rowItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      pressedOpacity: 0.4,
      onPressed: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: CupertinoColors.activeBlue,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.black,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 18,
            color: CupertinoColors.systemGrey,
          ),
        ],
      ),
    );
  }
  static Widget _divider() {
    return const Padding(
      padding: EdgeInsets.only(left: 52),
      child: SizedBox(
        height: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey4,
          ),
        ),
      ),
    );
  }
}
