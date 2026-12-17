import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0B10),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AuraPulseFlutterApp());
}

class TabThemeConfig {
  final String label;
  final Color topColor;
  final Color accentColor;
  final IconData icon;

  const TabThemeConfig({
    required this.label,
    required this.topColor,
    required this.accentColor,
    required this.icon,
  });
}

const List<TabThemeConfig> kTabThemes = [
  TabThemeConfig(
    label: 'Álbuns',
    topColor: Color(0xFF360814),
    accentColor: Color(0xFFFF1E42),
    icon: Icons.album_rounded,
  ),
  TabThemeConfig(
    label: 'Playlists',
    topColor: Color(0xFF381116),
    accentColor: Color(0xFFFF7B39),
    icon: Icons.queue_music_rounded,
  ),
  TabThemeConfig(
    label: 'Músicas',
    topColor: Color(0xFF2F0716),
    accentColor: Color(0xFFFF2A5F),
    icon: Icons.music_note_rounded,
  ),
  TabThemeConfig(
    label: 'Equalizador',
    topColor: Color(0xFF320912),
    accentColor: Color(0xFFF6C88F),
    icon: Icons.equalizer_rounded,
  ),
];

class AuraPulseFlutterApp extends StatelessWidget {
  const AuraPulseFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AuraPulse Offline Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF08060A),
      ),
      home: const MainPlayerShell(),
    );
  }
}

class MainPlayerShell extends StatefulWidget {
  const MainPlayerShell({super.key});

  @override
  State<MainPlayerShell> createState() => _MainPlayerShellState();
}

class _MainPlayerShellState extends State<MainPlayerShell> {
  int _selectedIndex = 0;
  bool _isPlaying = true;
  double _bassBoost = 40.0;
  String _selectedPreset = 'Personalizado';
  final List<double> _eqBands = [2.0, 1.0, 0.0, 2.0, 3.0];

  final Map<String, List<double>> _presets = {
    'Personalizado': [0, 0, 0, 0, 0],
    'Rock': [5, 3, -2, 3, 5],
    'Eletrônica': [6, 4, 0, 2, 6],
    'Pop': [-1, 2, 4, 3, -1],
    'Graves': [8, 5, 0, -2, -3],
    'Vocal': [-2, -1, 4, 5, 2],
  };

  @override
  Widget build(BuildContext context) {
    final activeTheme = kTabThemes[_selectedIndex];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.45, 0.88],
            colors: [
              activeTheme.topColor,
              activeTheme.topColor.withOpacity(0.4),
              const Color(0xFF08060A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    _buildAlbumsView(activeTheme),
                    _buildPlaylistsView(activeTheme),
                    _buildTracksLyricsView(activeTheme),
                    _buildEqualizerView(activeTheme),
                  ],
                ),
              ),
              _buildMiniPlayer(activeTheme),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumsView(TabThemeConfig theme) {
    final albums = [
      {'title': 'Cybernetic Dreams', 'artist': 'Kairo & The Midnight', 'count': '12 Músicas'},
      {'title': 'Noites em Curitiba', 'artist': 'Nuvem Sonora', 'count': '8 Músicas'},
      {'title': 'Frequência Máxima', 'artist': 'BassLab Brasil', 'count': '36 Músicas'},
      {'title': 'Horizonte Rubi', 'artist': 'Vortex Audio', 'count': '15 Músicas'},
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Biblioteca Offline', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Buscar álbuns, músicas ou pastas...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white.withOpacity(0.07),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.80,
              ),
              itemCount: albums.length,
              itemBuilder: (context, idx) {
                final item = albums[idx];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(
                              colors: [theme.accentColor, const Color(0xFF2A060D)],
                            ),
                          ),
                          child: Stack(
                            children: [
                              const Center(child: Icon(Icons.album_rounded, size: 48, color: Colors.white30)),
                              Positioned(
                                right: 8,
                                bottom: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.75),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    item['count']!,
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFF6C88F)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(item['title']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(item['artist']!, maxLines: 1, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.6))),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistsView(TabThemeConfig theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Playlists Personalizadas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: theme.accentColor, foregroundColor: Colors.black),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Nova'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.accentColor.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(colors: [theme.accentColor, const Color(0xFF4C0519)]),
                  ),
                  child: const Icon(Icons.queue_music_rounded, size: 36, color: Colors.white),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Favoritas Noturnas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Criada em 17 Dez • 14 Músicas Offline', style: TextStyle(fontSize: 12, color: Colors.white60)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTracksLyricsView(TabThemeConfig theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Músicas & Letras', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          tileColor: theme.accentColor.withOpacity(0.16),
          leading: Icon(Icons.lyrics_rounded, color: theme.accentColor),
          title: const Text('Neon Horizon (Analog Mix)', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('“Luzes de neon refletem no asfalto molhado...”'),
        ),
      ],
    );
  }

  Widget _buildEqualizerView(TabThemeConfig theme) {
    final freqs = ['60Hz', '230Hz', '910Hz', '3.6kHz', '14kHz'];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _presets.keys.map((preset) {
                final active = _selectedPreset == preset;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(preset),
                    selected: active,
                    selectedColor: const Color(0xFFFF1E42),
                    onSelected: (_) {
                      setState(() {
                        _selectedPreset = preset;
                        final vals = _presets[preset]!;
                        for (int i = 0; i < 5; i++) {
                          _eqBands[i] = vals[i];
                        }
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                return Column(
                  children: [
                    Text('${_eqBands[index].toInt()}dB', style: const TextStyle(fontSize: 11, color: Color(0xFFF6C88F), fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 130,
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Slider(
                          value: _eqBands[index],
                          min: -12,
                          max: 12,
                          activeColor: const Color(0xFFFF1E42),
                          onChanged: (v) {
                            setState(() {
                              _selectedPreset = 'Personalizado';
                              _eqBands[index] = v;
                            });
                          },
                        ),
                      ),
                    ),
                    Text(freqs[index], style: const TextStyle(fontSize: 11, color: Colors.white70)),
                  ],
                );
              }),
            ),
          ),
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _bassBoost = (_bassBoost - details.delta.dy * 0.6).clamp(0.0, 100.0);
              });
            },
            child: SizedBox(
              width: 170,
              height: 170,
              child: CustomPaint(
                painter: RainbowKnobPainter(percentage: _bassBoost / 100.0),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('BASS BOOST', style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: Colors.white60)),
                      Text('${_bassBoost.toInt()}%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer(TabThemeConfig theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF150C11),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: theme.accentColor,
            ),
            child: const Icon(Icons.music_note_rounded, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Neon Horizon (Analog Mix)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('Kairo & The Midnight', style: TextStyle(fontSize: 11, color: Colors.white60)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _isPlaying = !_isPlaying),
            icon: Icon(_isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 34, color: theme.accentColor),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (idx) => setState(() => _selectedIndex = idx),
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF08060A),
      selectedItemColor: kTabThemes[_selectedIndex].accentColor,
      unselectedItemColor: Colors.white54,
      items: kTabThemes
          .map((t) => BottomNavigationBarItem(icon: Icon(t.icon), label: t.label))
          .toList(),
    );
  }
}

class RainbowKnobPainter extends CustomPainter {
  final double percentage;
  RainbowKnobPainter({required this.percentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 18) / 2;

    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawCircle(center, radius, bgPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final rainbowPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFFF1E42),
          Color(0xFFFF7B39),
          Color(0xFFF6C88F),
          Color(0xFFE11D48),
          Color(0xFFFF1E42),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 14;

    canvas.drawArc(
      rect,
      math.pi * 0.75,
      math.pi * 1.5 * percentage,
      false,
      rainbowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RainbowKnobPainter oldDelegate) =>
      oldDelegate.percentage != percentage;
}
