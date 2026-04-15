import 'package:flutter/material.dart';

class ReviewDialog extends StatefulWidget {
  final Function(double, String) onSubmit;
  const ReviewDialog({super.key, required this.onSubmit});

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  double _rating = 5.0;
  final TextEditingController _reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Rate & Review"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("How was the event?"),
          Slider(
            value: _rating,
            min: 1.0,
            max: 5.0,
            divisions: 4,
            label: _rating.toString(),
            onChanged: (value) => setState(() => _rating = value),
          ),
          TextField(
            controller: _reviewController,
            decoration: const InputDecoration(hintText: "Write your review..."),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () => widget.onSubmit(_rating, _reviewController.text.trim()),
          child: const Text("Submit"),
        ),
      ],
    );
  }
}
