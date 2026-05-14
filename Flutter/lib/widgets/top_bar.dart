import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/zoom_pan_provider.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF333333),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          // Menu button
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              // Toggle left drawer
              Scaffold.of(context).openDrawer();
            },
          ),

          // Title
          const Expanded(
            child: Text(
              'Vidyutik Urja Prabaha',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Zoom controls
          Consumer<ZoomPanNotifier>(
            builder: (context, zoomPanNotifier, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.zoom_in, color: Colors.white),
                    onPressed: () => zoomPanNotifier.zoomIn(),
                    tooltip: 'Zoom In',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '${(zoomPanNotifier.zoomLevel * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.zoom_out, color: Colors.white),
                    onPressed: () => zoomPanNotifier.zoomOut(),
                    tooltip: 'Zoom Out',
                  ),
                  IconButton(
                    icon: const Icon(Icons.restart_alt, color: Colors.white),
                    onPressed: () => zoomPanNotifier.resetZoom(),
                    tooltip: 'Reset Zoom',
                  ),
                ],
              );
            },
          ),

          // Settings button
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              // Show settings menu
            },
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
