import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/message_model.dart';
import '../../services/chat_service.dart';
import '../../widgets/message_bubble.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import '../../widgets/language_chip_row.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../services/language_service.dart';

class ChatScreen extends StatefulWidget {
  final bool autoListen;
  const ChatScreen({super.key, this.autoListen = false});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  bool isTyping = false;
  final ChatService chatService = ChatService();
  
  // Voice and Speech
  late stt.SpeechToText _speech;
  bool _isListening = false;
  final FlutterTts _flutterTts = FlutterTts();
  int? _speakingIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _speech = stt.SpeechToText();
    _initTts();

    if (widget.autoListen) {
      Future.delayed(const Duration(milliseconds: 1000), () => _listen());
    }
  }

  void _initTts() async {
    try {
      await _flutterTts.setSharedInstance(true);
    } catch (e) {
      print("TTS Init Error: $e");
    }
  }

  Future<void> _speak(String text, int index) async {
    if (_speakingIndex == index) {
      await _flutterTts.stop();
      setState(() => _speakingIndex = null);
      return;
    }

    final langService = Provider.of<LanguageService>(context, listen: false);
    String languageCode = langService.currentLanguage == AppLanguage.urdu || 
                         langService.currentLanguage == AppLanguage.punjabi 
                         ? 'ur-PK' : 'en-US';

    try {
      setState(() => _speakingIndex = index);
      await _flutterTts.setLanguage(languageCode);
      await _flutterTts.speak(text);
      _flutterTts.setCompletionHandler(() {
        if (mounted) setState(() => _speakingIndex = null);
      });
    } catch (e) {
      if (mounted) setState(() => _speakingIndex = null);
    }
  }

  void _listen() async {
    if (!_isListening) {
      final langService = Provider.of<LanguageService>(context, listen: false);
      String localeId = langService.currentLanguage == AppLanguage.english ? 'en-US' : 'ur-PK';

      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: localeId,
          onResult: (val) => setState(() => _controller.text = val.recognizedWords),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _clearChat() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final theme = Theme.of(context);
    final lang = Provider.of<LanguageService>(context, listen: false);

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text(lang.translate('clear_all')),
        content: const Text("Do you want to delete all messages in this conversation?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(lang.translate('cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: Text(lang.translate('delete'), style: const TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );

    if (confirm == true) {
      final batch = FirebaseFirestore.instance.batch();
      final snapshots = await FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .collection('chat_messages').get();

      for (var doc in snapshots.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flutterTts.stop();
    _speech.stop();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    String text = _controller.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _controller.clear();
    setState(() => isTyping = true);

    try {
      final userMsg = Message(text: text, isUser: true, time: DateTime.now());
      await FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .collection('chat_messages').add(userMsg.toMap());

      final langService = Provider.of<LanguageService>(context, listen: false);
      String langCode = langService.currentLanguage == AppLanguage.urdu ? 'ur' : 
                        (langService.currentLanguage == AppLanguage.punjabi ? 'pa' : 'en');

      String reply = await chatService.sendMessage(text, langCode);

      final aiMsg = Message(text: reply, isUser: false, time: DateTime.now());
      await FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .collection('chat_messages').add(aiMsg.toMap());

    } catch (e) {
      print("Chat Error: $e");
    } finally {
      if (mounted) setState(() => isTyping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wheat AI"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
            onPressed: _clearChat,
            tooltip: "Clear Chat",
          )
        ],
      ),
      body: BotanicalBackground(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users').doc(user?.uid)
                    .collection('chat_messages')
                    .orderBy('time', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No messages yet", style: TextStyle(color: Colors.grey)));
                  }
                  
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final msg = Message.fromMap(docs[index].id, docs[index].data() as Map<String, dynamic>);
                      return MessageBubble(
                        message: msg,
                        isSpeaking: _speakingIndex == index,
                        onSpeak: () => _speak(msg.text, index),
                      );
                    },
                  );
                },
              ),
            ),
            if (isTyping)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text("AI is thinking...", style: TextStyle(fontSize: 10, color: Colors.grey)),
              ),
            _buildInputSection(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(ThemeData theme) {
    final langService = Provider.of<LanguageService>(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      color: theme.cardColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LanguageChipRow(languageService: langService),
          Row(
            children: [
              IconButton(icon: Icon(_isListening ? Icons.stop : Icons.mic, color: theme.primaryColor), onPressed: _listen),
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(hintText: langService.translate('ask_about_wheat'), border: InputBorder.none),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: sendMessage),
            ],
          ),
        ],
      ),
    );
  }
}
