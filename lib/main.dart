import 'package:flutter/material.dart';

void main() {
  runApp(const TokiLiteApp());
}

class TokiLiteApp extends StatelessWidget {
  const TokiLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toki Lite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFC107), // पीला (Amber/Yellow)
          primary: const Color(0xFFFFC107),
          surface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFC107),
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List> rooms = const [
    {'title': 'दोस्ती और मस्ती 💛', 'host': 'प्रवीण', 'users': '12'},
    {'title': 'हिंदी शायरी और गाने 🎵', 'host': 'राहुल', 'users': '8'},
    {'title': 'क्रिकेट चर्चा लाइव 🏏', 'host': 'अमित', 'users': '25'},
    {'title': 'सिंगरौली अड्डा 🔥', 'host': 'विवेक', 'users': '15'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Toki Lite',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return Card(
            color: const Color(0xFFFFF8E1), // हल्का पीला-सफेद कार्ड
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFFFE082), width: 1.5),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: const CircleAvatar(
                radius: 26,
                backgroundColor: Color(0xFFFFC107),
                child: Icon(Icons.mic, color: Colors.black87, size: 28),
              ),
              title: Text(
                room['title']!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'होस्ट: ${room['host']} • ${room['users']} लोग लाइव',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LiveRoomPage(roomTitle: room['title']!),
                    ),
                  );
                },
                child: const Text('जुड़ें', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFFC107),
        foregroundColor: Colors.black87,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LiveRoomPage(roomTitle: 'मेरा नया लाइव रूम'),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('रूम बनाएँ', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class LiveRoomPage extends StatefulWidget {
  final String roomTitle;
  const LiveRoomPage({super.key, required this.roomTitle});

  @override
  State<LiveRoomPage> createState() => _LiveRoomPageState();
}

class _LiveRoomPageState extends State<LiveRoomPage> {
  final TextEditingController _chatController = TextEditingController();
  final List<String> _messages = [
    'सिस्टम: Toki Lite लाइव रूम में आपका स्वागत है! 💛',
    'राहुल: 👋 Hi सबको!',
  ];
  bool _isMicOn = false;

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add('मैं: ${text.trim()}');
    });
    _chatController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.roomTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.card_giftcard),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('गिफ्टिंग फीचर अगले स्टेप में जुड़ेगा!')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 8 माइक सीटों वाला ग्रिड
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFFFF8E1),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: 8,
              itemBuilder: (context, index) {
                final isHost = index == 0;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: isHost ? const Color(0xFFFFC107) : Colors.white,
                      child: Icon(
                        isHost ? Icons.person : Icons.mic_none,
                        color: isHost ? Colors.black87 : Colors.amber[800],
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isHost ? 'होस्ट' : 'सीट ${index + 1}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                );
              },
            ),
          ),

          // लाइव चैट लिस्ट
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: Text(_messages[index], style: const TextStyle(fontSize: 14)),
                );
              },
            ),
          ),

          // नीचे चैट इनपुट, 👋 Hi और माइक बटन
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFFFE082))),
            ),
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: _isMicOn ? const Color(0xFFFFC107) : Colors.grey[200],
                  ),
                  icon: Icon(
                    _isMicOn ? Icons.mic : Icons.mic_off,
                    color: Colors.black87,
                  ),
                  onPressed: () {
                    setState(() {
                      _isMicOn = !_isMicOn;
                    });
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: InputDecoration(
                      hintText: 'मैसेज लिखें...',
                      filled: true,
                      fillColor: const Color(0xFFFFF8E1),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => _sendMessage('👋 Hi!'),
                  child: const Text('👋 Hi', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFFFFA000)),
                  onPressed: () => _sendMessage(_chatController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
