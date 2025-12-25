import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shop_app/models/Comments.dart';

class ProductComments extends StatefulWidget {
  const ProductComments({
    required this.productId,
    required this.addComment,
    required this.comments,
    super.key,
  });

  final String productId;
  final FutureOr<void> Function(String productId, String comment) addComment;
  final List<ProductComment> comments;

  @override
  State<ProductComments> createState() => _ProductCommentsState();
}

class _ProductCommentsState extends State<ProductComments> {
  final _formKey = GlobalKey<FormState>(debugLabel: '_ProductCommentsState');
  final _controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Leave a message',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your message to continue';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF8E24AA),
                  ),

                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await widget.addComment(
                        widget.productId,
                        _controller.text,
                      );
                      _controller.clear();
                    }
                  },
                  child: Row(
                    children: const [
                      Icon(Icons.send),
                      SizedBox(width: 4),
                      Text('SEND'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (var comment in widget.comments)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Text(
              '${comment.name}: ${comment.comment}',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
