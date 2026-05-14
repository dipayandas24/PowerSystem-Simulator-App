import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class BottomStatusBar extends StatelessWidget {
  const BottomStatusBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF222222),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Status: Ready',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.expand_less, color: Colors.white),
            iconSize: 20,
            onPressed: () {
              Provider.of<AppNotifier>(context, listen: false)
                  .toggleBottomSheet();
            },
          ),
        ],
      ),
    );
  }
}
