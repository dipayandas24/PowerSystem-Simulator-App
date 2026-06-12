import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:intl/intl.dart';

class LoadLayoutDialog extends StatefulWidget {
  final Map<String, String> layouts;

  const LoadLayoutDialog({
    super.key,
    required this.layouts,
  });

  @override
  State<LoadLayoutDialog> createState() =>
      _LoadLayoutDialogState();
}

class _LoadLayoutDialogState
    extends State<LoadLayoutDialog> {
  final Set<String> selectedLayouts =
      {};

  String? activeLayout;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const SizedBox(width: 8),
          const Text(
            'Load Layout',
          ),
          const Spacer(),

          if (selectedLayouts.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  {
                    'delete':
                        selectedLayouts.toList(),
                  },
                );
              },
            ),
        ],
      ),
      content: SizedBox(
        width: 400,
        height: 350,
        child: ListView.builder(
          itemCount:
              widget.layouts.length,
          itemBuilder: (context, index) {
            final String layout =
              widget.layouts.keys
                  .elementAt(index);

            final String? timestamp =
              widget.layouts[layout];

            final formattedDate =
                timestamp == null ||
                        timestamp.isEmpty
                    ? 'Unknown'
                    : DateFormat(
                        'dd.MM.yy, HH:mm',
                      ).format(
                        DateTime.parse(
                          timestamp,
                        ),
                      );

            return Card(
              margin:
                  const EdgeInsets.only(
                bottom: 8,
              ),
              child: ListTile(
                leading: Checkbox(
                  value: selectedLayouts.contains(layout),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedLayouts.add(layout);
                      } else {
                        selectedLayouts.remove(layout);
                      }
                    });
                  },
                ),
                title: Row(
                  children: [
                    Icon(
                      Icons.account_tree_rounded,
                      color: AppTheme.primaryColor,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        layout,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                subtitle: Padding(
                  padding: const EdgeInsets.only(
                    top: 4,
                  ),
                  child: Text(
                    formattedDate,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ),
                trailing: Radio<
                    String>(
                  value: layout,
                  groupValue:
                      activeLayout,
                  onChanged:
                      (value) {
                    setState(() {
                      activeLayout =
                          value;
                    });
                  },
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
            );
          },
          child: const Text(
            'Cancel',
          ),
        ),
        ElevatedButton.icon(
          icon:
              const Icon(Icons.upload),
          label:
              const Text('Load'),
          onPressed:
              activeLayout == null
                  ? null
                  : () {
                      Navigator.pop(
                        context,
                        {
                          'load':
                              activeLayout,
                        },
                      );
                    },
        ),
      ],
    );
  }
}