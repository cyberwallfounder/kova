import 'package:flutter/material.dart';
import 'theme/kova_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KovaApp());
}

class KovaApp extends StatefulWidget {
  const KovaApp({super.key});

  @override
  State<KovaApp> createState() => _KovaAppState();
}

class _KovaAppState extends State<KovaApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();
    _themeController.addListener(_onThemeChanged);
  }

  void _onThemeChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _themeController.removeListener(_onThemeChanged);
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kova',
      debugShowCheckedModeBanner: false,
      theme: KovaTheme.lightTheme,
      darkTheme: KovaTheme.darkTheme,
      themeMode: _themeController.isDark ? ThemeMode.dark : ThemeMode.light,
      home: KovaHomeScreen(themeController: _themeController),
    );
  }
}

class ChatPreview {
  final String handle;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final bool isChannel;

  const ChatPreview({
    required this.handle,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unread = 0,
    this.isChannel = false,
  });
}

class KovaHomeScreen extends StatefulWidget {
  final ThemeController themeController;

  const KovaHomeScreen({super.key, required this.themeController});

  @override
  State<KovaHomeScreen> createState() => _KovaHomeScreenState();
}

class _KovaHomeScreenState extends State<KovaHomeScreen> {
  int _selectedIndex = 0;

  final List<ChatPreview> _dms = const [
    ChatPreview(
      handle: '@aarav',
      name: 'Aarav',
      lastMessage: 'Did you push the build to GitHub yet?',
      time: '11:32 AM',
      unread: 2,
    ),
    ChatPreview(
      handle: '@meera',
      name: 'Meera',
      lastMessage: 'Midnight slate mode looks super clean.',
      time: '10:15 AM',
    ),
  ];

  final List<ChatPreview> _channels = const [
    ChatPreview(
      handle: '@kova_updates',
      name: 'Kova Releases',
      lastMessage: 'v0.1 UI & theme switcher prototype live.',
      time: 'Yesterday',
      isChannel: true,
    ),
    ChatPreview(
      handle: '@dev_log',
      name: 'Build Logs',
      lastMessage: 'Testing release APK artifact on Android.',
      time: 'Friday',
      isChannel: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeController.isDark;
    final items = _selectedIndex == 0 ? _dms : _channels;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 2 ? 'Profile' : 'Kova',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: KovaModeSlider(
                isDark: isDark,
                onToggle: widget.themeController.toggleTheme,
              ),
            ),
          ),
        ],
      ),
      body: _selectedIndex == 2
          ? _buildProfileView(isDark)
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
              itemBuilder: (context, index) {
                final chat = items[index];
                return ListTile(
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: KovaTheme.accent.withValues(alpha: 0.15),
                    child: Icon(
                      chat.isChannel ? Icons.campaign_rounded : Icons.person_rounded,
                      color: KovaTheme.accent,
                    ),
                  ),
                  title: Text(
                    chat.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${chat.handle} · ${chat.lastMessage}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        chat.time,
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (chat.unread > 0) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: KovaTheme.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${chat.unread}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KovaChatRoomScreen(
                          chat: chat,
                          themeController: widget.themeController,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.tag_rounded),
            selectedIcon: Icon(Icons.tag_rounded),
            label: 'Channels',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildProfileView(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: KovaTheme.accent,
                  child: const Text(
                    'K',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kova Builder', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text('@kova_user · Local Mock Mode'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: const Text('Appearance', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(isDark ? 'Midnight Slate Dark' : 'Light Mode'),
            trailing: KovaModeSlider(
              isDark: isDark,
              onToggle: widget.themeController.toggleTheme,
            ),
          ),
        ),
      ],
    );
  }
}

class ChatMessage {
  final String text;
  final bool isMe;

  const ChatMessage({required this.text, required this.isMe});
}

class KovaChatRoomScreen extends StatefulWidget {
  final ChatPreview chat;
  final ThemeController themeController;

  const KovaChatRoomScreen({
    super.key,
    required this.chat,
    required this.themeController,
  });

  @override
  State<KovaChatRoomScreen> createState() => _KovaChatRoomScreenState();
}

class _KovaChatRoomScreenState extends State<KovaChatRoomScreen> {
  final TextEditingController _msgController = TextEditingController();
  late final List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [
      ChatMessage(text: widget.chat.lastMessage, isMe: false),
    ];
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(text: text, isMe: true));
      _msgController.clear();
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeController.isDark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.chat.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text(widget.chat.handle, style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: KovaModeSlider(
                isDark: isDark,
                onToggle: widget.themeController.toggleTheme,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg.isMe;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe
                          ? KovaTheme.accent
                          : (isDark ? KovaTheme.darkBubbleReceived : KovaTheme.lightBubbleReceived),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        color: isMe ? Colors.white : null,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: InputDecoration(
                        hintText: 'Message ${widget.chat.handle}...',
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: KovaTheme.accent,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
