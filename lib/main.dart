import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'visualizer_bars.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

// 🔊 LECTEUR GLOBAL
final AudioPlayer globalPlayer = AudioPlayer();
int? globalCurrentSongNum;
bool globalIsPlaying = false;
bool globalIsLooping = false;
Duration globalPosition = Duration.zero;
Duration globalTotal = Duration.zero;

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode
          ? ThemeData.dark().copyWith(
              primaryColor: const Color(0xFF2E7D32),
              scaffoldBackgroundColor: Colors.black,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF2E7D32),
                foregroundColor: Colors.white,
              ),
            )
          : ThemeData(
              primaryColor: const Color(0xFF43A047),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF43A047),
                foregroundColor: Colors.white,
              ),
            ),
      home: SongListPage(
        toggleTheme: () {
          setState(() {
            _isDarkMode = !_isDarkMode;
          });
        },
      ),
    );
  }
}

class SongListPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const SongListPage({super.key, required this.toggleTheme});

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  final List<Map<String, dynamic>> songs = [
    {
      "num": 1,
      "title": "A Dieu soit la gloire",
      "lyrics": "1.\tA Dieu soit la gloire!\n\tPar son amour...",
      "category": "Louange"
    },
    {
      "num": 2,
      "title": "Dis-moi où je dois aller?",
      "lyrics": "Dis-moi où je dois aller...",
      "category": "Prières"
    },
    {
      "num": 3,
      "title": "Suivant le maître",
      "lyrics": "Je veux suivre le maître...",
      "category": "Louange"
    },
  ];

  String _searchText = '';
  String? _selectedCategory;
  final List<String> categories = ["Louange", "Prières"];
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) async {
      if (globalIsPlaying) {
        globalPosition = await globalPlayer.getCurrentPosition() ?? Duration.zero;
        globalTotal = await globalPlayer.getDuration() ?? Duration.zero;
        setState(() {});
      }
    });

    globalPlayer.onPlayerComplete.listen((_) {
      if (globalIsLooping && globalCurrentSongNum != null) {
        playSong(globalCurrentSongNum!);
      } else {
        globalIsPlaying = false;
        globalCurrentSongNum = null;
        globalPosition = Duration.zero;
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredSongs {
    return songs.where((song) {
      final matchesSearch = song['title']
              .toLowerCase()
              .contains(_searchText.toLowerCase()) ||
          song['num'].toString().contains(_searchText);
      final matchesCategory =
          _selectedCategory == null || song['category'] == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void playSong(int num) async {
    if (globalCurrentSongNum == num && globalIsPlaying) {
      await globalPlayer.pause();
      globalIsPlaying = false;
    } else if (globalCurrentSongNum == num && !globalIsPlaying) {
      await globalPlayer.resume();
      globalIsPlaying = true;
    } else {
      globalCurrentSongNum = num;
      await globalPlayer.stop();
      await globalPlayer.play(AssetSource("audios/$num.mp3"));
      globalIsPlaying = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chantons dans la voie"),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.toggleTheme,
          ),
          IconButton(
            icon: Icon(
              Icons.loop,
              color: globalIsLooping ? Colors.greenAccent : Colors.white,
            ),
            onPressed: () {
              setState(() {
                globalIsLooping = !globalIsLooping;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un chant...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
              onChanged: (value) => setState(() => _searchText = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButton<String>(
              value: _selectedCategory,
              hint: const Text("Filtrer par catégorie"),
              isExpanded: true,
              items: [null, ...categories].map((cat) {
                return DropdownMenuItem<String>(
                  value: cat,
                  child: Text(cat ?? "Tous"),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filteredSongs.length,
              itemBuilder: (context, index) {
                final song = filteredSongs[index];
                final isPlaying =
                    globalCurrentSongNum == song["num"] && globalIsPlaying;

                return Card(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[900]
                      : Colors.white,
                  elevation: 3,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.only(left: 16, right: 16),
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[800]
                              : const Color.fromARGB(255, 243, 243, 243),
                      child: Text(
                        song["num"].toString(),
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                    title: Text(
                      song["title"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color:
                            Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                      ),
                    ),
                    trailing: SizedBox(
                      width: 60,
                      child: Row(
                        children: [
                          IconButton(
                            icon: isPlaying
                                ? const VisualizerBars(
                                    isPlaying: true,
                                  )
                                : Icon(
                                    Icons.play_arrow,
                                    color: Colors.green,
                                    size: 30,
                                  ),
                            onPressed: () => playSong(song["num"]),
                          ),
                        ],
                      ),
                    ),
                    onTap: () {
                      // Change la musique automatiquement si on clique
                      playSong(song["num"]);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SongDetailPage(
                            song: song,
                            allSongs: filteredSongs,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------- PAGE DETAILS ------------------------
class SongDetailPage extends StatefulWidget {
  final Map<String, dynamic> song;
  final List<Map<String, dynamic>> allSongs;
  const SongDetailPage(
      {super.key, required this.song, required this.allSongs});

  @override
  State<SongDetailPage> createState() => _SongDetailPageState();
}

class _SongDetailPageState extends State<SongDetailPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void togglePlay() async {
    final num = widget.song['num'];
    if (globalCurrentSongNum == num && globalIsPlaying) {
      await globalPlayer.pause();
      globalIsPlaying = false;
    } else if (globalCurrentSongNum == num && !globalIsPlaying) {
      await globalPlayer.resume();
      globalIsPlaying = true;
    } else {
      globalCurrentSongNum = num;
      await globalPlayer.stop();
      await globalPlayer.play(AssetSource("audios/$num.mp3"));
      globalIsPlaying = true;
    }
    setState(() {});
  }

  void navigateSong(int step) {
    final index = widget.allSongs.indexWhere((s) => s['num'] == widget.song['num']);
    int newIndex = (index + step) % widget.allSongs.length;
    if (newIndex < 0) newIndex = widget.allSongs.length - 1;

    globalPlayer.stop();
    globalIsPlaying = false;
    globalCurrentSongNum = null;
    globalPosition = Duration.zero;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SongDetailPage(
          song: widget.allSongs[newIndex],
          allSongs: widget.allSongs,
        ),
      ),
    );
  }

  RichText buildLyrics(String lyrics) {
    final parts = lyrics.splitMapJoin(RegExp(r'(Refrain:)'));
    List<TextSpan> spans = [];

    for (int i = 0; i < parts.length; i++) {
      if (parts[i] == "Refrain:") {
        spans.add(TextSpan(
          text: "Refrain:",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ));
      } else {
        spans.add(TextSpan(
          text: parts[i],
          style: const TextStyle(color: Colors.white),
        ));
      }
    }

    return RichText(
      text: TextSpan(style: const TextStyle(fontSize: 18), children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    final num = widget.song['num'];
    final isPlaying = globalCurrentSongNum == num && globalIsPlaying;

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.song['num']}. ${widget.song['title']}"),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.dark
                ? [Colors.grey[900]!, Color(0xFF2E7D32)]
                : [Colors.white, const Color(0xFF2E7D32)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${widget.song['num']}. ${widget.song['title']}",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 25),
                Expanded(
                  child: SingleChildScrollView(
                    child: buildLyrics(widget.song['lyrics']),
                  ),
                ),
                const SizedBox(height: 25),
                // ------------------- MUSIQUE EN BAS --------------------
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: isPlaying
                      ? const VisualizerBars(isPlaying: true, barColor: Colors.white)
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 35, color: Colors.white),
                      onPressed: () => navigateSong(-1),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: Icon(
                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        size: 40,
                        color: Colors.white,
                      ),
                      onPressed: togglePlay,
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 35, color: Colors.white),
                      onPressed: () => navigateSong(1),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${globalPosition.inMinutes.remainder(60).toString().padLeft(2, '0')}:${globalPosition.inSeconds.remainder(60).toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.white),
                    ),
                    Text(
                      "${globalTotal.inMinutes.remainder(60).toString().padLeft(2, '0')}:${globalTotal.inSeconds.remainder(60).toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                Slider(
                  value: globalPosition.inMilliseconds.toDouble(),
                  max: (globalTotal.inMilliseconds > 0 ? globalTotal.inMilliseconds.toDouble() : 1),
                  onChanged: (value) async {
                    await globalPlayer.seek(Duration(milliseconds: value.toInt()));
                    setState(() {
                      globalPosition = Duration(milliseconds: value.toInt());
                    });
                  },
                  activeColor: Colors.white,
                  inactiveColor: Colors.white54,
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
