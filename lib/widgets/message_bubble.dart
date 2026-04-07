import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class MessageBubble extends StatelessWidget {
  final bool isUser;
  final String message;
  final Uint8List? imageBytes;
  final String? imageUrl;

  const MessageBubble({
    super.key,
    required this.isUser,
    required this.message,
    this.imageBytes,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double maxBubbleWidth = screenWidth < 600 ? screenWidth * 0.78 : 520;
    final Color bubbleColor =
        isUser ? const Color(0xFF56C44A) : const Color(0xFF09110D);
    final Color textColor = isUser ? const Color(0xFF031208) : Colors.white;
    final Alignment rowAlignment =
        isUser ? Alignment.centerRight : Alignment.centerLeft;
    final TextStyle baseTextStyle = TextStyle(
      color: textColor,
      height: 1.35,
      fontWeight: FontWeight.w500,
      fontSize: 16,
    );

    return Align(
      alignment: rowAlignment,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (imageBytes != null ||
                (imageUrl != null && imageUrl!.isNotEmpty))
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1B2A23)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: imageBytes != null
                      ? Image.memory(imageBytes!,
                          height: 170, fit: BoxFit.cover)
                      : Image.network(imageUrl!,
                          height: 170, fit: BoxFit.cover),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: bubbleColor,
                border: Border.all(
                  color: isUser
                      ? const Color(0xFF67D65A)
                      : const Color(0xFF1B2A23),
                ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: isUser
                  ? Text(
                      message,
                      style: baseTextStyle,
                    )
                  : MarkdownBody(
                      data: message,
                      selectable: false,
                      shrinkWrap: true,
                      softLineBreak: true,
                      styleSheet: MarkdownStyleSheet(
                        p: baseTextStyle,
                        textAlign: WrapAlignment.start,
                        h1: baseTextStyle.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        h2: baseTextStyle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                        h3: baseTextStyle.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        strong: baseTextStyle.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        em: baseTextStyle.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                        listBullet: baseTextStyle,
                        blockquote: baseTextStyle.copyWith(
                          color: const Color(0xFFB9C9C0),
                        ),
                        code: baseTextStyle.copyWith(
                          fontFamily: 'monospace',
                          backgroundColor: const Color(0xFF13211A),
                        ),
                        codeblockDecoration: BoxDecoration(
                          color: const Color(0xFF0D1712),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF1B2A23)),
                        ),
                        horizontalRuleDecoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFF1B2A23)),
                          ),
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
