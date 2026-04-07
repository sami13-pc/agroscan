import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/plant_conversation_policy.dart';
import '../theme/app_theme.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    this.apiService,
  });

  final ApiService? apiService;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ApiService _apiService;

  final List<Map<String, dynamic>> _messages = [];
  final List<dynamic> _chats = [];

  int? _currentChatId;
  bool _creatingChat = false;
  bool _loadingChats = false;
  bool _sending = false;
  bool _checkingOnboarding = false;
  bool _onboardingChecked = false;
  String _userName = 'Usuario';
  String _userEmail = '';

  Uint8List? _imageBytes;
  String? _imageName;
  String? _imageSource;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ApiService();
    _loadChats();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowOnboardingTutorial();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int? _parseId(dynamic rawId) {
    if (rawId is int) return rawId;
    return int.tryParse(rawId.toString());
  }

  void _cacheUserProfile(Map<String, dynamic> me) {
    final name = (me['name'] ?? '').toString().trim();
    final email = (me['email'] ?? '').toString().trim();
    final resolvedName = name.isNotEmpty ? name : _userName;

    if (!mounted) return;
    if (resolvedName == _userName && email == _userEmail) return;

    setState(() {
      _userName = resolvedName;
      _userEmail = email;
    });
  }

  Future<void> _loadChats() async {
    setState(() => _loadingChats = true);

    try {
      final chats = await _apiService.getChats();
      if (!mounted) return;
      setState(() {
        _chats
          ..clear()
          ..addAll(chats);
        if (_chats.isEmpty) {
          _currentChatId = null;
          _messages.clear();
        }
      });

      if (_chats.isNotEmpty) {
        final firstId = _parseId((_chats.first as Map<String, dynamic>)['id']);
        if (firstId != null) {
          await _openChat(firstId);
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cargar el historial.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingChats = false);
      }
    }
  }

  Future<void> _checkAndShowOnboardingTutorial() async {
    if (_checkingOnboarding || _onboardingChecked) return;

    _checkingOnboarding = true;
    try {
      final me = await _apiService.getMe();
      if (!mounted || me == null) return;

      _cacheUserProfile(me);

      if (me['onboarding_seen_at'] != null) return;

      await _runOnboardingTutorial();

      if (!mounted) return;
      await _apiService.completeOnboarding();
    } finally {
      _checkingOnboarding = false;
      _onboardingChecked = true;
    }
  }

  Future<void> _runOnboardingTutorial() async {
    final steps = <Map<String, dynamic>>[
      {
        'title': 'Manual rapido 1 de 4',
        'body':
            'Barra lateral: crea conversaciones nuevas y revisa tu historial.',
        'icon': Icons.dashboard_customize_outlined,
        'tips': <String>[
          'Boton "Nuevo Chat" para iniciar otro chat.',
          'Toca una conversacion para reabrir mensajes anteriores.',
          'Usa "Borrar todo" para limpiar el historial cuando sea necesario.',
        ],
      },
      {
        'title': 'Manual rapido 2 de 4',
        'body': 'Campo de mensaje: escribe tu consulta y envia rapidamente.',
        'icon': Icons.mode_comment_outlined,
        'tips': <String>[
          'Describe sintomas concretos: color, manchas, marchitez o plagas.',
          'El boton de enviar (avion) ejecuta el analisis.',
          'Puedes preguntar tratamiento, riego, luz y temperatura.',
        ],
      },
      {
        'title': 'Manual rapido 3 de 4',
        'body': 'Imagenes: mejora el diagnostico usando foto o galeria.',
        'icon': Icons.add_photo_alternate_outlined,
        'tips': <String>[
          'Icono de imagen: permite tomar foto o elegir de galeria.',
          'Adjunta imagen nitida de la hoja, tallo o raiz afectada.',
          'Puedes quitar la imagen antes de enviar con el icono cerrar.',
        ],
      },
      {
        'title': 'Manual rapido 4 de 4',
        'body': 'Alertas y seguridad: confirma acciones destructivas.',
        'icon': Icons.warning_amber_rounded,
        'tips': <String>[
          'Eliminar chat o historial pide confirmacion.',
          'Las acciones de borrado no se pueden deshacer.',
          'Verifica recomendaciones importantes con un especialista.',
        ],
      },
    ];

    for (var i = 0; i < steps.length; i++) {
      final shouldContinue = await _showTutorialStep(
        title: steps[i]['title']?.toString() ?? 'Instructivo',
        body: steps[i]['body']?.toString() ?? '',
        icon: steps[i]['icon'] as IconData? ?? Icons.info_outline_rounded,
        tips: (steps[i]['tips'] as List?)?.cast<String>() ?? const <String>[],
        isLast: i == steps.length - 1,
      );
      if (!shouldContinue) {
        return;
      }
    }
  }

  Future<bool> _showTutorialStep({
    required String title,
    required String body,
    required IconData icon,
    required List<String> tips,
    required bool isLast,
  }) async {
    final continueFlow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF0D1311),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF1D2C25)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF123B24),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: const Color(0xFF5ED45E)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: const TextStyle(
                  color: Color(0xFFC0CEC7),
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              ...tips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Color(0xFF5ED45E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tip,
                          style: const TextStyle(
                            color: Color(0xFFA8B7AF),
                            fontSize: 13.5,
                            height: 1.32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Saltar instructivo'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF56C44A),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(isLast ? 'Entendido' : 'Siguiente'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return continueFlow ?? false;
  }

  Future<void> _openChat(int chatId) async {
    final raw = await _apiService.getMessages(chatId);
    final List<Map<String, dynamic>> out = [];

    for (final dynamic item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final prompt = (item['prompt'] ?? '').toString();
      final response = (item['response'] ?? '').toString();
      final imageUrl = item['image_url']?.toString();

      if (prompt.isNotEmpty || (imageUrl != null && imageUrl.isNotEmpty)) {
        out.add({
          'sender': 'user',
          'text': prompt,
          'imageUrl': imageUrl,
        });
      }

      if (response.isNotEmpty) {
        out.add({'sender': 'ai', 'text': response});
      }
    }

    if (!mounted) return;
    setState(() {
      _currentChatId = chatId;
      _messages
        ..clear()
        ..addAll(out);
    });
    _scrollToEnd();
  }

  String _buildDefaultTitle({String? seedPrompt}) {
    if (seedPrompt != null && seedPrompt.trim().isNotEmpty) {
      final cleaned = seedPrompt.trim();
      if (cleaned.length <= 42) return cleaned;
      return '${cleaned.substring(0, 42)}...';
    }

    return 'Consulta sobre plantas';
  }

  void _startNewConsultation() {
    if (_sending) return;
    if (!mounted) return;
    setState(() {
      _currentChatId = null;
      _messages.clear();
      _messageController.clear();
      _imageBytes = null;
      _imageName = null;
      _imageSource = null;
    });
  }

  Future<bool> _createNewChat({
    String? title,
    String? seedPrompt,
  }) async {
    if (_creatingChat) return false;

    final finalTitle = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : _buildDefaultTitle(seedPrompt: seedPrompt);

    setState(() => _creatingChat = true);
    final chat = await _apiService.createChat(title: finalTitle);
    if (!mounted) return false;
    setState(() => _creatingChat = false);

    if (chat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo crear el chat.')),
      );
      return false;
    }

    final chatId = _parseId(chat['id']);
    if (chatId == null) return false;

    setState(() {
      _chats.insert(0, chat);
      _currentChatId = chatId;
      _messages.clear();
    });
    return true;
  }

  Future<bool> _confirmDeleteChat(String title) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => _DangerDialog(
            title: 'Eliminar conversacion',
            message:
                'Estas seguro de que deseas eliminar "$title"? Esta accion no se puede deshacer.',
            confirmLabel: 'Eliminar',
          ),
        ) ??
        false;
  }

  Future<bool> _confirmDeleteAllChats(int count) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => _DangerDialog(
            title: 'Borrar todo el historial',
            message:
                'Estas seguro de que deseas eliminar todas las conversaciones? Esto eliminara permanentemente $count ${count == 1 ? 'conversacion' : 'conversaciones'}. Esta accion no se puede deshacer.',
            confirmLabel: 'Eliminar todo',
          ),
        ) ??
        false;
  }

  Future<void> _deleteChat(Map<String, dynamic> chat) async {
    final title = (chat['title'] ?? 'Sin titulo').toString();
    final chatId = _parseId(chat['id']);
    if (chatId == null) return;

    final confirm = await _confirmDeleteChat(title);
    if (!confirm) return;

    final success = await _apiService.deleteChat(chatId);
    if (!success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar el chat.')),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _chats.removeWhere(
          (c) => _parseId((c as Map<String, dynamic>)['id']) == chatId);
      if (_currentChatId == chatId) {
        _currentChatId = null;
        _messages.clear();
      }
    });

    if (_chats.isNotEmpty) {
      final firstId = _parseId((_chats.first as Map<String, dynamic>)['id']);
      if (firstId != null) {
        await _openChat(firstId);
      }
    }
  }

  Future<void> _deleteAllChats() async {
    if (_chats.isEmpty || _loadingChats || _sending) return;
    final total = _chats.length;
    final confirm = await _confirmDeleteAllChats(total);
    if (!confirm) return;

    setState(() => _loadingChats = true);
    bool anyDeleted = false;

    try {
      final snapshot = List<Map<String, dynamic>>.from(
        _chats.whereType<Map<String, dynamic>>(),
      );
      for (final chat in snapshot) {
        final chatId = _parseId(chat['id']);
        if (chatId == null) continue;
        final ok = await _apiService.deleteChat(chatId);
        if (ok) anyDeleted = true;
      }
      if (mounted) {
        setState(() {
          _currentChatId = null;
          _messages.clear();
          _imageBytes = null;
          _imageName = null;
          _imageSource = null;
        });
      }
      await _loadChats();
    } finally {
      if (mounted) {
        setState(() => _loadingChats = false);
      }
    }

    if (!anyDeleted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar el historial.')),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_sending) return;
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: source,
      imageQuality: 92,
      maxWidth: 1600,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;

    setState(() {
      _imageBytes = bytes;
      _imageName = file.name;
      _imageSource = source == ImageSource.camera ? 'camera' : 'gallery';
    });
  }

  Future<void> _showImageSourcePicker() async {
    if (_sending) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF0D1311),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Selecciona una imagen',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: const Color(0xFF121D18),
                  leading: const Icon(Icons.photo_camera_rounded,
                      color: Color(0xFF58D057)),
                  title: const Text(
                    'Tomar foto',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                const SizedBox(height: 8),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: const Color(0xFF121D18),
                  leading: const Icon(Icons.photo_library_rounded,
                      color: Color(0xFF58D057)),
                  title: const Text(
                    'Seleccionar de galeria',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source != null) {
      await _pickImage(source);
    }
  }

  void _clearImageAttachment() {
    setState(() {
      _imageBytes = null;
      _imageName = null;
      _imageSource = null;
    });
  }

  Future<void> _sendMessage() async {
    if (_sending) return;

    final rawText = _messageController.text.trim();
    final hasImage = _imageBytes != null;

    if (rawText.isEmpty && !hasImage) return;

    if (_currentChatId == null) {
      final created = await _createNewChat(
        seedPrompt: rawText.isNotEmpty ? rawText : 'Consulta con imagen',
      );
      if (!created || _currentChatId == null) return;
    }

    final int chatId = _currentChatId!;
    final Uint8List? imageBytes = _imageBytes;
    final String? imageName = _imageName;
    final String? imageSource = _imageSource;
    final promptForUi =
        rawText.isNotEmpty ? rawText : 'Imagen enviada para analisis.';

    setState(() {
      _sending = true;
      _messages.add({
        'sender': 'user',
        'text': promptForUi,
        'imageBytes': imageBytes,
        'imageUrl': null,
      });
      _messageController.clear();
      _imageBytes = null;
      _imageName = null;
      _imageSource = null;
    });
    _scrollToEnd();

    String? aiResponse;

    try {
      final diagnosis = await _apiService.createDiagnosis(
        chatId: chatId,
        prompt: rawText,
        imageBytes: imageBytes,
        imageName: imageName,
        source: hasImage ? (imageSource ?? 'gallery') : null,
      );
      if (diagnosis['error'] == true) {
        final statusCode = diagnosis['status_code'];
        final message = diagnosis['message']?.toString().trim() ?? '';
        final messageLower = message.toLowerCase();
        final looksLikeTimeout = messageLower.contains('timeout') ||
            messageLower.contains('time out');

        if (statusCode == 408 || looksLikeTimeout) {
          aiResponse = null;
        } else {
          aiResponse = message.isNotEmpty
              ? message
              : 'No se pudo analizar la informacion.';
        }
      } else {
        aiResponse = diagnosis['response']?.toString() ??
            'No se obtuvo respuesta del modelo.';
      }
    } catch (e) {
      final errorText = e.toString().toLowerCase();
      final looksLikeTimeout =
          errorText.contains('timeout') || errorText.contains('time out');
      aiResponse =
          looksLikeTimeout ? null : 'No se pudo analizar la informacion.';
    }

    if (aiResponse != null && aiResponse.trim().isNotEmpty) {
      aiResponse = PlantConversationPolicy.postProcessModelResponse(
        response: aiResponse,
        hadImageInput: hasImage,
      );
    }

    if (!mounted) return;
    final shouldRenderAiMessage =
        aiResponse != null && aiResponse.trim().isNotEmpty;
    setState(() {
      _sending = false;
      if (shouldRenderAiMessage) {
        _messages.add({'sender': 'ai', 'text': aiResponse});
      }
    });
    if (shouldRenderAiMessage) {
      _scrollToEnd();
    }
  }

  Future<void> _sendSuggestion(String prompt) async {
    _messageController.text = prompt;
    _messageController.selection =
        TextSelection.collapsed(offset: _messageController.text.length);
    await _sendMessage();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _logout() async {
    await _apiService.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  Widget _buildSidebar({required bool inDrawer}) {
    final initial = _userName.trim().isNotEmpty
        ? _userName.trim().substring(0, 1).toUpperCase()
        : 'U';

    return Container(
      color: const Color(0xFF060A08),
      child: Column(
        children: [
          Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF1A2722)),
              ),
            ),
            child: Row(
              children: [
                const _BrandMark(size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AgroScan IA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                  ),
                ),
                if (!inDrawer)
                  const Icon(
                    Icons.chevron_left_rounded,
                    size: 18,
                    color: Color(0xFF9CB1A7),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_creatingChat || _sending)
                    ? null
                    : () {
                        if (inDrawer) {
                          Navigator.pop(context);
                        }
                        _startNewConsultation();
                      },
                icon: _creatingChat
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.add_rounded,
                        size: 20, color: Colors.black),
                label: const Text('Nuevo Chat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF56C44A),
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.history_toggle_off_rounded,
                  size: 16,
                  color: Color(0xFF82968C),
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'Historial',
                    style: TextStyle(
                      color: Color(0xFF98ACA2),
                      fontSize: 14,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _chats.isEmpty ? null : _deleteAllChats,
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Borrar todo',
                    style: TextStyle(
                      color: Color(0xFFA5B8AE),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loadingChats)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Color(0xFF58D057),
              ),
            ),
          Expanded(
            child: _chats.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        'Sin consultas previas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF74887F),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                    itemCount: _chats.length,
                    itemBuilder: (_, i) {
                      final chat = _chats[i] as Map<String, dynamic>;
                      final chatId = _parseId(chat['id']);
                      final title = (chat['title'] ?? 'Sin titulo').toString();
                      final selected = chatId == _currentChatId;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Material(
                          color: selected
                              ? const Color(0xFF0F2418)
                              : const Color(0xFF070D0A),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: chatId == null
                                ? null
                                : () async {
                                    if (inDrawer) {
                                      Navigator.pop(context);
                                    }
                                    await _openChat(chatId);
                                  },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                    color: selected
                                        ? const Color(0xFF58D057)
                                        : const Color(0xFF678078),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: selected
                                                ? const Color(0xFFDEEEE4)
                                                : const Color(0xFFB8C9C0),
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: Color(0xFFE45454),
                                    ),
                                    tooltip: 'Eliminar chat',
                                    onPressed: () async {
                                      if (inDrawer) {
                                        Navigator.pop(context);
                                      }
                                      await _deleteChat(chat);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF1A2722)),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.forest,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Color(0xFF09120D),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFE5EFEA),
                            ),
                      ),
                      if (_userEmail.isNotEmpty)
                        Text(
                          _userEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFF92A89D),
                                  ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _logout,
                  tooltip: 'Cerrar sesion',
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFF9CB1A7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainPanel({VoidCallback? onMenuTap}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF020706),
            Color(0xFF030B09),
            Color(0xFF020706),
          ],
        ),
      ),
      child: Column(
        children: [
          _DashboardTopBar(
            onMenuTap: onMenuTap,
          ),
          Expanded(
            child: _messages.isEmpty
                ? _DashboardEmptyState(onSuggestionTap: _sendSuggestion)
                : Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) {
                          final m = _messages[i];
                          return MessageBubble(
                            isUser: m['sender'] == 'user',
                            message: m['text']?.toString() ?? '',
                            imageBytes: m['imageBytes'] as Uint8List?,
                            imageUrl: m['imageUrl'] as String?,
                          );
                        },
                      ),
                    ),
                  ),
          ),
          if (_sending)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _GrowingPlantLoadingBubble(),
              ),
            ),
          _ComposerBar(
            controller: _messageController,
            enabled: !_sending,
            hasSelectedImage: _imageBytes != null,
            selectedImageBytes: _imageBytes,
            selectedImageName: _imageName,
            onPickImage: () => _showImageSourcePicker(),
            onClearImage: _clearImageAttachment,
            onSend: () => _sendMessage(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 980;

        return Scaffold(
          backgroundColor: const Color(0xFF020706),
          drawer: isDesktop
              ? null
              : Drawer(
                  width: 292,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  child: SafeArea(
                    child: _buildSidebar(inDrawer: true),
                  ),
                ),
          body: SafeArea(
            child: isDesktop
                ? Row(
                    children: [
                      SizedBox(
                        width: 286,
                        child: _buildSidebar(inDrawer: false),
                      ),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0xFF1A2722),
                      ),
                      Expanded(
                        child: _buildMainPanel(),
                      ),
                    ],
                  )
                : Builder(
                    builder: (drawerContext) {
                      return _buildMainPanel(
                        onMenuTap: () =>
                            Scaffold.of(drawerContext).openDrawer(),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
  final double size;

  const _BrandMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppTheme.forest,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/logo2.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.eco_rounded,
          size: size * 0.58,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _DashboardTopBar extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const _DashboardTopBar({
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF050A08),
        border: Border(
          bottom: BorderSide(color: Color(0xFF17241F)),
        ),
      ),
      child: Row(
        children: [
          if (onMenuTap != null)
            IconButton(
              onPressed: onMenuTap,
              tooltip: 'Abrir menu',
              icon: const Icon(
                Icons.menu_rounded,
                color: Color(0xFFDBE8E2),
              ),
            ),
          const _BrandMark(size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'AgroScan IA',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEAF3EE),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;

  const _DashboardEmptyState({required this.onSuggestionTap});

  @override
  Widget build(BuildContext context) {
    final cards = <Map<String, dynamic>>[
      {
        'title': 'Enfermedades',
        'description': 'Cuales son las enfermedades\nmas comunes en plantas?',
        'prompt': 'Cuales son las enfermedades mas comunes en plantas?',
        'icon': Icons.bug_report_outlined,
      },
      {
        'title': 'Sintomas',
        'description': 'Mi planta tiene hojas amarillas\ny bordes secos',
        'prompt': 'Mi planta tiene hojas amarillas y bordes secos.',
        'icon': Icons.eco_outlined,
      },
      {
        'title': 'Tratamiento',
        'description': 'Como puedo tratar una\ninfeccion por hongos?',
        'prompt': 'Como puedo tratar una infeccion por hongos?',
        'icon': Icons.science_outlined,
      },
      {
        'title': 'Riego',
        'description': 'Con que frecuencia debo\nregar mis plantas?',
        'prompt': 'Con que frecuencia debo regar mis plantas?',
        'icon': Icons.water_drop_outlined,
      },
      {
        'title': 'Luz solar',
        'description': 'Cuanta luz necesita una\nplanta de interior?',
        'prompt': 'Cuanta luz necesita una planta de interior?',
        'icon': Icons.wb_sunny_outlined,
      },
      {
        'title': 'Temperatura',
        'description': 'Cual es la mejor temperatura\npara cultivo?',
        'prompt': 'Cual es la mejor temperatura para mi cultivo?',
        'icon': Icons.thermostat_outlined,
      },
    ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2E1D),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1F3B2B)),
                ),
                child: const Center(
                  child: _BrandMark(size: 50),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Bienvenido a AgroScan IA',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tu asistente inteligente para deteccion de enfermedades\n'
                'en plantas, diagnostico y recomendaciones de tratamiento.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFA9BCB2),
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: cards
                    .map(
                      (card) => _SuggestionCard(
                        title: card['title'] as String,
                        description: card['description'] as String,
                        icon: card['icon'] as IconData,
                        onTap: () => onSuggestionTap(card['prompt'] as String),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _SuggestionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: Material(
        color: const Color(0xFF040A08),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF16241F)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D271A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF57CF59),
                    size: 18,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE8F3ED),
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFA9BCB2),
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComposerBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final bool hasSelectedImage;
  final Uint8List? selectedImageBytes;
  final String? selectedImageName;
  final VoidCallback onPickImage;
  final VoidCallback onClearImage;
  final VoidCallback onSend;

  const _ComposerBar({
    required this.controller,
    required this.enabled,
    required this.hasSelectedImage,
    required this.selectedImageBytes,
    required this.selectedImageName,
    required this.onPickImage,
    required this.onClearImage,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF020706),
        border: Border(
          top: BorderSide(color: Color(0xFF15231E)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSelectedImage && selectedImageBytes != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: _AttachmentPreview(
                    imageBytes: selectedImageBytes!,
                    imageName: selectedImageName,
                    onClear: onClearImage,
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF06100C),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF1A2B24)),
                      ),
                      child: IconButton(
                        onPressed: enabled ? onPickImage : null,
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: const [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Color(0xFF5ED45E),
                            ),
                            Positioned(
                              right: -4,
                              bottom: -3,
                              child: _BrandMark(size: 14),
                            ),
                          ],
                        ),
                        tooltip: 'Adjuntar imagen',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 54),
                        decoration: BoxDecoration(
                          color: const Color(0xFF040B08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF1A2B24)),
                        ),
                        child: TextField(
                          controller: controller,
                          enabled: enabled,
                          maxLines: 4,
                          minLines: 1,
                          style: const TextStyle(color: Colors.white),
                          cursorColor: const Color(0xFF5ED45E),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => onSend(),
                          decoration: const InputDecoration(
                            hintText: 'Pregunta sobre enfermedades...',
                            hintStyle: TextStyle(color: Color(0xFF788A81)),
                            border: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: enabled
                          ? const Color(0xFF56C44A)
                          : const Color(0xFF2A3D31),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: enabled ? onSend : null,
                        child: const Padding(
                          padding: EdgeInsets.all(13),
                          child: Icon(Icons.send_rounded,
                              color: Color(0xFF041209)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'AgroScan IA puede cometer errores. Verifica la informacion importante.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF73867C),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrowingPlantLoadingBubble extends StatefulWidget {
  const _GrowingPlantLoadingBubble();

  @override
  State<_GrowingPlantLoadingBubble> createState() =>
      _GrowingPlantLoadingBubbleState();
}

class _GrowingPlantLoadingBubbleState extends State<_GrowingPlantLoadingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _leaf() {
    return Container(
      width: 9,
      height: 15,
      decoration: BoxDecoration(
        color: const Color(0xFF49B35E),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF08110E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF1C2D26)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final progress = _controller.value;
                    final growth = Curves.easeOut
                        .transform((progress / 0.78).clamp(0.0, 1.0));
                    final sproutOpacity =
                        ((progress - 0.18) / 0.62).clamp(0.0, 1.0).toDouble();
                    final pulse = progress < 0.5
                        ? 0.92 + (progress / 0.5) * 0.12
                        : 1.04 - ((progress - 0.5) / 0.5) * 0.12;

                    return Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          bottom: 0,
                          child: Container(
                            width: 30,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFF8E6537),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Opacity(
                            opacity: (1 - growth).clamp(0.0, 1.0).toDouble(),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6F4625),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 9,
                          child: Container(
                            width: 4,
                            height: 6 + (16 * growth),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2F8F44),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 18 + (13 * growth),
                          child: Opacity(
                            opacity: sproutOpacity,
                            child: Transform.scale(
                              scale: pulse,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Transform.rotate(
                                    angle: -0.45,
                                    child: _leaf(),
                                  ),
                                  const SizedBox(width: 2),
                                  Transform.rotate(
                                    angle: 0.45,
                                    child: _leaf(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'La IA esta cargando informacion...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFC3D3CB),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  final Uint8List imageBytes;
  final String? imageName;
  final VoidCallback onClear;

  const _AttachmentPreview({
    required this.imageBytes,
    this.imageName,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF07110D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1A2C24)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              imageBytes,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              (imageName != null && imageName!.trim().isNotEmpty)
                  ? imageName!
                  : 'Imagen adjunta',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFDCE9E3),
                  ),
            ),
          ),
          IconButton(
            onPressed: onClear,
            icon: const Icon(
              Icons.close_rounded,
              color: Color(0xFFB7CAC1),
            ),
          ),
        ],
      ),
    );
  }
}

class _DangerDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;

  const _DangerDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0A100E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF212A26)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFE84B4B),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB3C2BA),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF2B3732)),
                    backgroundColor: const Color(0xFF121A17),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: Text(confirmLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
