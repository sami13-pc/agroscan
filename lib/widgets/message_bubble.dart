import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MessageBubble extends StatelessWidget {
  final bool isUser;
  final String message;
  final File? imageFile;
  final String? imageUrl;

  const MessageBubble({
    super.key,
    required this.isUser,
    required this.message,
    this.imageFile,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isUser ? Colors.green[200] : Colors.white;
    final borderRadius = isUser
        ? const BorderRadius.only(
      topLeft: Radius.circular(12),
      topRight: Radius.circular(12),
      bottomLeft: Radius.circular(12),
    )
        : const BorderRadius.only(
      topLeft: Radius.circular(12),
      topRight: Radius.circular(12),
      bottomRight: Radius.circular(12),
    );

    return Column(
      crossAxisAlignment: alignment,
      children: [
        if (imageFile != null || (imageUrl != null && imageUrl!.isNotEmpty))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageFile != null
                  ? Image.file(imageFile!, height: 150, fit: BoxFit.cover)
                  : Image.network(imageUrl!, height: 150, fit: BoxFit.cover),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: borderRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(1, 2),
              ),
            ],
          ),
          child: Text(
            message,
            style: GoogleFonts.poppins(),
          ),
        ),
      ],
    );
  }
}
