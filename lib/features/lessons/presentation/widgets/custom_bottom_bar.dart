import 'package:flutter/material.dart';

class CustomBottomBar extends StatelessWidget {
  const CustomBottomBar({super.key});

  Widget _buildIcon({
    required BuildContext context,
    required String iconPath,
    required String tooltip,
    required String routeName,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          if (ModalRoute.of(context)?.settings.name != routeName) {
            Navigator.pushNamed(context, routeName);
          }
        },
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.all(0.0),
            child: FittedBox(fit: BoxFit.contain, child: Image.asset(iconPath)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      elevation: 8,
      color: Theme.of(context).cardColor,
      child: SizedBox(
        height: 60.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/notes.png',
                tooltip: 'Notes',
                routeName: '/notes',
              ),
            ),
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/golden_pages.png',
                tooltip: 'Home',
                routeName: '/home',
              ),
            ),
            Expanded(
              child: _buildIcon(
                context: context,
                iconPath: 'assets/images/icons/stats.png',
                tooltip: 'Starred Questions',
                routeName: '/starred_questions',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
