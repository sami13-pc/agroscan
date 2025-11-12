import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/gemini_service.dart';
import '../services/api_service.dart';
import '../widgets/message_bubble.dart';
import 'login_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GeminiService _geminiService = GeminiService();
  final ApiService _apiService = ApiService();

  // UI model: list of maps with keys:
  // 'sender' -> 'user' | 'ai'
  // 'text' -> String
  // 'imageFile' -> File? (local image before upload)
  // 'imageUrl' -> String? (public URL returned by backend)
  List<Map<String, dynamic>> _messages = [];

  // Chats list from backend (each chat: id, title, timestamps...)
  List<dynamic> _chats = [];
  int? _currentChatId;
  bool _creatingChat = false;
  bool _loadingChats = false;

  File? _selectedImage;
  Uint8List? _imageBytes;
  String? _mimeType;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChats() async {
    setState(() => _loadingChats = true);
    final chats = await _api_service_getChatsSafe();
    setState(() => _chats = chats);
    if (chats.isNotEmpty) {
      await _openChat(chats.first['id']);
    } else {
      await _createNewChat();
    }
    setState(() => _loadingChats = false);
  }

  // safe wrapper calling ApiService.getChats()
  Future<List<dynamic>> _api_service_getChatsSafe() async {
    try {
      return await _apiService.getChats();
    } catch (e) {
      return [];
    }
  }

  Future<void> _openChat(int chatId) async {
    final messages = await _api_service_getMessagesHandled(chatId);
    setState(() {
      _currentChatId = chatId;
      _messages = messages;
    });
    _safeScrollToEnd();
  }

  // Transform raw messages from backend to UI model:
  // backend message expected fields: prompt, response, image_url or image_path
  Future<List<Map<String, dynamic>>> _api_service_getMessagesHandled(int chatId) async {
    final raw = await _apiService.getMessages(chatId);
    final List<Map<String, dynamic>> out = [];
    for (var m in raw) {
      final String prompt = (m['prompt'] ?? '').toString();
      final String response = (m['response'] ?? '').toString();

      // backend may already return image_url (we set that in controller),
      // otherwise build one from image_path and base url
      String? imageUrl;
      if (m['image_url'] != null) {
        imageUrl = m['image_url'];
      } else if (m['image_path'] != null) {
        imageUrl = '${_serverBaseUrl()}/storage/${m['image_path']}';
      }

      if (prompt.isNotEmpty || imageUrl != null) {
        out.add({'sender': 'user', 'text': prompt, 'imageUrl': imageUrl, 'imageFile': null});
      }
      if (response.isNotEmpty) {
        out.add({'sender': 'ai', 'text': response});
      }
    }
    return out;
  }

  // Helper to compute base (without /api)
  String _serverBaseUrl() {
    final b = _apiService.baseUrl;
    if (b.endsWith('/api')) return b.replaceFirst('/api', '');
    return b;
  }

  Future<void> _createNewChat() async {
    if (_creatingChat) return;
    _creatingChat = true;
    final chat = await _apiService.createChat(title: 'Nuevo chat');
    _creatingChat = false;
    if (chat != null) {
      setState(() {
        // prevenir duplicados
        if (!_chats.any((c) => c['id'] == chat['id'])) {
          _chats.insert(0, chat);
        }
        _currentChatId = chat['id'];
        _messages.clear();
      });
      _safeScrollToEnd();
    } else {
      // opcional: mostrar error snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo crear el chat.')),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageBytes = bytes;
        _mimeType = 'image/${pickedFile.path.split('.').last}';
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty && _imageBytes == null) return;

    // ensure chat exists
    if (_currentChatId == null) {
      await _createNewChat();
      // if still null, abort
      if (_currentChatId == null) return;
    }

    // Keep local reference of file to upload (we will clear UI after upload)
    final File? localImage = _selectedImage;

    // Optimistic UI: show user's message immediately
    setState(() {
      _messages.add({'sender': 'user', 'text': text, 'imageFile': localImage, 'imageUrl': null});
      _messageController.clear();
    });
    _safeScrollToEnd();

    // Call Gemini AI
    String responseText;
    try {
      responseText = await _geminiService.analyzePlant(
        question: text,
        imageBytes: _imageBytes,
        mimeType: _mimeType,
      );
    } catch (e) {
      responseText = 'Error al obtener respuesta de la IA: $e';
    }

    // Upload / save to backend (multipart if image)
    Map<String, dynamic>? saved;
    try {
      saved = await _apiService.saveMessage(
        chatId: _currentChatId!,
        prompt: text,
        response: responseText,
        imageFile: localImage,
      );
    } catch (e) {
      saved = null;
    }

    // Update UI: if backend returned image_url, replace local imageFile with imageUrl
    setState(() {
      if (saved != null && saved['image_url'] != null) {
        // find last user message that matches this text and replace imageFile->imageUrl
        for (int i = _messages.length - 1; i >= 0; i--) {
          final m = _messages[i];
          if (m['sender'] == 'user' && m['text'] == text) {
            _messages[i]['imageUrl'] = saved['image_url'];
            _messages[i]['imageFile'] = null;
            break;
          }
        }
      }
      // add AI response
      _messages.add({'sender': 'ai', 'text': responseText});
      // clear selected image vars now that upload is done
      _selectedImage = null;
      _imageBytes = null;
      _mimeType = null;
    });

    // persist in UI and scroll to end
    _safeScrollToEnd();
  }

  // Safe scroll helper
  void _safeScrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll_controller_has_clients()) {
        final max = _scrollController.position.maxScrollExtent;
        _scrollController.animateTo(
          max + 120,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool _scroll_controller_has_clients() {
    return _scrollController.hasClients && _scrollController.position.maxScrollExtent >= 0;
  }

  Future<void> _logout() async {
    await _apiService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
      );
    }
  }

  // UI --------------------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text(
          'Asistente IA de Plantas 🌱',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[600],
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'Nuevo chat',
            onPressed: _createNewChat,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.green),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Tus Chats',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            if (_loadingChats)
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: _chats.length,
                itemBuilder: (context, index) {
                  final chat = _chats[index];
                  return ListTile(
                    title: Text(chat['title'] ?? 'Sin título'),
                    selected: chat['id'] == _currentChatId,
                    onTap: () async {
                      Navigator.of(context).pop(); // close drawer
                      await _openChat(chat['id']);
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await _createNewChat();
                },
                icon: const Icon(Icons.add),
                label: const Text('Nuevo chat'),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return MessageBubble(
                  isUser: msg['sender'] == 'user',
                  message: msg['text'] ?? '',
                  imageFile: msg['imageFile'], // may be File or null
                  imageUrl: msg['imageUrl'],   // may be String or null
                );
              },
            ),
          ),

          // preview selected image (local)
          if (_selectedImage != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(_selectedImage!, height: 150, fit: BoxFit.cover),
              ),
            ),

          // input row
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image, color: Colors.green),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Describe el problema de tu planta...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
