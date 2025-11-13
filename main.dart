import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';


void main() {
  runApp(const SpotifyApp());
}


enum PlaylistItemType { album, artist, playlist, track }

class PlaylistItem {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final PlaylistItemType type;

  const PlaylistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.type,
  });
}

/// Manages the data for the Home screen, including recently played items and user playlists.
class HomeData with ChangeNotifier {
  final List<PlaylistItem> _recentlyPlayed;
  final List<PlaylistItem> _yourPlaylists;

  HomeData()
      : _recentlyPlayed = <PlaylistItem>[
          const PlaylistItem(
              id: 'rp1',
              title: 'Chill Vibes',
              subtitle: 'Various Artists',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'rp2',
              title: 'Daily Mix 1',
              subtitle: 'Spotify',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'rp3',
              title: 'Artist A',
              subtitle: 'Artist',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.artist),
          const PlaylistItem(
              id: 'rp4',
              title: 'Album X',
              subtitle: 'Artist B',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.album),
          const PlaylistItem(
              id: 'rp5',
              title: 'Workout Jams',
              subtitle: 'Various Artists',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'rp6',
              title: 'Artist C',
              subtitle: 'Artist',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.artist),
        ],
        _yourPlaylists = <PlaylistItem>[
          const PlaylistItem(
              id: 'yp1',
              title: 'My Morning Commute',
              subtitle: '30 songs',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'yp2',
              title: 'Focus Music',
              subtitle: '25 songs',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'yp3',
              title: 'Discover Weekly',
              subtitle: 'New music every week',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
          const PlaylistItem(
              id: 'yp4',
              title: 'Liked Songs',
              subtitle: '120 songs',
              imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
              type: PlaylistItemType.playlist),
        ];

  List<PlaylistItem> get recentlyPlayed => _recentlyPlayed;
  List<PlaylistItem> get yourPlaylists => _yourPlaylists;

  /// Returns a time-based greeting (Good morning, Good afternoon, Good evening).
  String getGreeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
}

/// Manages the state for the now playing bar, including current song, playback status, and progress.
class NowPlayingData with ChangeNotifier {
  PlaylistItem? _currentSong;
  bool _isPlaying;
  double _playbackProgress; // 0.0 to 1.0
  Timer? _progressTimer;

  NowPlayingData()
      : _currentSong = const PlaylistItem(
            id: 'np1',
            title: 'Dance Monkey',
            subtitle: 'Tones And I',
            imageUrl: 'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg',
            type: PlaylistItemType.track),
        _isPlaying = false,
        _playbackProgress = 0.0 {
    _startProgressTimer();
  }

  PlaylistItem? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  double get playbackProgress => _playbackProgress;

  void playPause() {
    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      _startProgressTimer();
    } else {
      _stopProgressTimer();
    }
    notifyListeners();
  }

  void seek(double progress) {
    _playbackProgress = progress;
    notifyListeners();
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    if (_isPlaying) {
      _progressTimer = Timer.periodic(const Duration(milliseconds: 200), (Timer timer) {
        if (_isPlaying) {
          _playbackProgress += 0.001; // Simulate progress
          if (_playbackProgress >= 1.0) {
            _playbackProgress = 0.0; // Reset and loop for simulation
          }
          notifyListeners();
        }
      });
    }
  }

  void _stopProgressTimer() {
    _progressTimer?.cancel();
  }

  @override
  void dispose() {
    _stopProgressTimer();
    super.dispose();
  }

  // Dummy methods for previous/next song functionality
  void playPrevious() {
    _playbackProgress = 0.0;
    // In a real app, logic to select previous song from a queue would go here.
    notifyListeners();
  }

  void playNext() {
    _playbackProgress = 0.0;
    // In a real app, logic to select next song from a queue would go here.
    notifyListeners();
  }
}

class SpotifyApp extends StatelessWidget {
  const SpotifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ // <-- FIX: Removed <SingleChildWidget>
        ChangeNotifierProvider<HomeData>(create: (BuildContext context) => HomeData()),
        ChangeNotifierProvider<NowPlayingData>(create: (BuildContext context) => NowPlayingData()),
      ],
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'Spotify UI Clone',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF121212),
            primaryColor: const Color(0xFF1DB954), // Spotify Green
            colorScheme: const ColorScheme.dark().copyWith(
              primary: const Color(0xFF1DB954),
              secondary: const Color(0xFF1DB954),
              background: const Color(0xFF121212),
              surface: const Color(0xFF1A1A1A), // Card/Container background
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: const Color(0xFF121212),
              selectedItemColor: const Color(0xFF1DB954), // Use Spotify Green for selected item
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: GoogleFonts.montserrat(fontSize: 12),
            ),
            textTheme: TextTheme(
              titleLarge: GoogleFonts.montserrat(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
              titleMedium: GoogleFonts.montserrat(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              bodyMedium: GoogleFonts.montserrat(color: Colors.white70, fontSize: 14),
              bodySmall: GoogleFonts.montserrat(color: Colors.white54, fontSize: 12),
              labelLarge: GoogleFonts.montserrat(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          home: const MainScreen(),
        );
      },
    );
  }
}

// Main screen combining the Home Page, Bottom Nav, and Now Playing bar
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Dummy widget array for different tabs
  static const List<Widget> _widgetOptions = <Widget>[
    HomePage(), // Our main content
    Center(child: Text('Search Content', style: TextStyle(color: Colors.white))),
    Center(child: Text('Your Library Content', style: TextStyle(color: Colors.white))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Main content
          _widgetOptions.elementAt(_selectedIndex),

          // Persistent "Now Playing" bar at the bottom, stacked above main content.
          // This positioned widget will sit above the body content,
          // but just above the BottomNavigationBar, which is managed by the Scaffold.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0, // Position at the bottom of the body area
            child: const NowPlayingBar(),
          ),
        ],
      ),
      // BottomNavigationBar is now a direct child of Scaffold
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_outlined),
            activeIcon: Icon(Icons.library_music),
            label: 'Your Library',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// The main "Home" tab content
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeData homeData = Provider.of<HomeData>(context);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          pinned: true,
          floating: true,
          expandedHeight: 120.0,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              homeData.getGreeting(), // Dynamic greeting
              style: Theme.of(context).textTheme.titleLarge,
            ),
            titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {
                // Handle notifications
              },
            ),
            IconButton(
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () {
                // Handle history
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () {
                // Handle settings
              },
            ),
          ],
        ),

        // Section for "Recently Played"
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 8.0),
            child: Text(
              'Recently played',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 190, // Increased height for cards
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              itemCount: homeData.recentlyPlayed.length,
              itemBuilder: (BuildContext context, int index) {
                return AlbumCard(
                  item: homeData.recentlyPlayed[index],
                );
              },
            ),
          ),
        ),

        // Section for "Your Playlists"
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 8.0),
            child: Text(
              'Your top playlists',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 190, // Increased height for cards
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              itemCount: homeData.yourPlaylists.length,
              itemBuilder: (BuildContext context, int index) {
                return AlbumCard(
                  item: homeData.yourPlaylists[index],
                );
              },
            ),
          ),
        ),

        // Add some empty space at the very bottom to prevent content from being hidden
        // by the combined height of the NowPlayingBar (70) and BottomNavigationBar (approx 56)
        // Total ~126. SizedBox height 130 is adequate.
        const SliverToBoxAdapter(
          child: SizedBox(height: 130),
        ),
      ],
    );
  }
}

// A reusable card for albums or playlists
class AlbumCard extends StatelessWidget {
  final PlaylistItem item;

  const AlbumCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final bool isArtist = item.type == PlaylistItemType.artist;

    return GestureDetector(
      onTap: () {
        // Handle tap: e.g., navigate to album/artist/playlist details
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tapped on ${item.title}')),
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3), // changes position of shadow
                  ),
                ],
                shape: isArtist ? BoxShape.circle : BoxShape.rectangle,
                border: isArtist
                    ? Border.all(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      )
                    : null,
              ),
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(isArtist ? 75 : 10), // Softer corners for non-artists
                child: Image.network(
                  item.imageUrl,
                  height: 130, // Slightly larger image
                  width: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Container(
                      height: 130,
                      width: 150,
                      color: Colors.grey[800],
                      child: Icon(
                          isArtist
                              ? Icons.person
                              : (item.type == PlaylistItemType.album
                                  ? Icons.album
                                  : Icons.queue_music),
                          color: Colors.white70),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: Theme.of(context).textTheme.labelLarge, // Use labelLarge for emphasis
              maxLines: 1, // Single line title
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              item.subtitle,
              style: Theme.of(context).textTheme.bodySmall, // Smaller, less emphasized subtitle
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// The "Now Playing" bar at the bottom
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NowPlayingData>(
      builder: (BuildContext context, NowPlayingData nowPlayingData, Widget? child) {
        final PlaylistItem? currentSong = nowPlayingData.currentSong;
        if (currentSong == null) {
          return const SizedBox.shrink(); // Hide if no song is playing
        }

        return GestureDetector(
          onTap: () {
            // Simulate opening the full player screen
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Opening full player...')),
            );
          },
          child: Container(
            height: 70, // Increased height to accommodate progress bar and controls
            decoration: const BoxDecoration(
              color: Color(0xFF282828), // Consistent with Spotify's dark bottom bar
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LinearProgressIndicator(
                  value: nowPlayingData.playbackProgress,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                  backgroundColor: Colors.grey[700],
                  minHeight: 2, // Thin progress bar
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: <Widget>[
                        // Album Art
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            currentSong.imageUrl,
                            height: 48,
                            width: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                              return Container(
                                height: 48,
                                width: 48,
                                color: Colors.grey[800],
                                child: const Icon(Icons.music_note, color: Colors.white70),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Song Info
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                currentSong.title,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                currentSong.subtitle,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Controls
                        IconButton(
                          icon: const Icon(Icons.favorite_border, color: Colors.white),
                          onPressed: () {
                            // Handle like
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_previous, color: Colors.white),
                          onPressed: () {
                            nowPlayingData.playPrevious();
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            nowPlayingData.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                            color: Theme.of(context).primaryColor,
                            size: 30,
                          ),
                          onPressed: () {
                            nowPlayingData.playPause();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next, color: Colors.white),
                          onPressed: () {
                            nowPlayingData.playNext();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
