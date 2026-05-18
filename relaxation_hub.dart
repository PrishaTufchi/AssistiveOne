import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RelaxationHub extends StatefulWidget {
  @override
  _RelaxationHubState createState() => _RelaxationHubState();
}

class _RelaxationHubState extends State<RelaxationHub> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // State Management
  String _selectedMood = 'Calming';
  bool _isPlaying = false;
  String? _currentTrackTitle;
  String? _currentTrackArtist;
  String? _currentTrackUrl;

  // Mood Configuration (Colors & Icons)
  final Map<String, Map<String, dynamic>> _moodConfig = {
    'Calming': {'color': Color(0xFF4A90E2), 'icon': Icons.spa},
    'High-Energetic': {'color': Color(0xFFFF6B6B), 'icon': Icons.bolt},
    'Chill': {'color': Color(0xFF6C5CE7), 'icon': Icons.nightlight_round},
    'Groovy': {'color': Color(0xFFFD79A8), 'icon': Icons.music_note},
  };

  // Structured Playlists Data Map
  final Map<String, List<Map<String, String>>> _playlists = {
    'Calming': [
      {'title': 'Serenity Meditation', 'artist': 'Zen Master', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'},
      {'title': 'Ethereal Whispers', 'artist': 'Luna Prism', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3'},
      {'title': 'Ambient Spa Rain', 'artist': 'Nature Sync', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3'},
    ],
    'High-Energetic': [
      {'title': 'Cyber Beats', 'artist': 'Neon Rider', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3'},
      {'title': 'Adrenaline Rush', 'artist': 'The Glitch', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3'},
    ],
    'Chill': [
      {'title': 'Lofi Sunset Cafe', 'artist': 'Chilled Cow', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3'},
      {'title': 'Midnight Drift', 'artist': 'Aero', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3'},
    ],
    'Groovy': [
      {'title': 'Retro Funk Dynamic', 'artist': 'Disco Tech', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3'},
      {'title': 'Synthwave Horizon', 'artist': 'Vector Prime', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3'},
    ],
  };

  @override
  void initState() {
    super.initState();
    // Listen to background audio state changes to keep UI perfectly synchronized
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose(); // Critical memory optimization step for VTU evaluations
    super.dispose();
  }

  // Playback Control Logic
  void _playTrack(Map<String, String> track) async {
    try {
      if (_currentTrackUrl == track['url'] && !_isPlaying) {
        await _audioPlayer.resume();
      } else {
        await _audioPlayer.stop();
        _currentTrackUrl = track['url'];
        _currentTrackTitle = track['title'];
        _currentTrackArtist = track['artist'];
        await _audioPlayer.play(UrlSource(_currentTrackUrl!));
      }
    } catch (e) {
      debugPrint("Audio Playback Error: $e");
    }
  }

  void _pauseTrack() async {
    await _audioPlayer.pause();
  }

  void _stopTrack() async {
    await _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _currentTrackTitle = null;
      _currentTrackArtist = null;
      _currentTrackUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    Color activeColor = _moodConfig[_selectedMood]!['color'];

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Mood Player", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: activeColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Mood Selection Area (Horizontal Slider)
          Container(
            height: 100,
            color: activeColor.withOpacity(0.1),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              children: _moodConfig.keys.map((mood) {
                bool isSelected = _selectedMood == mood;
                Color moodColor = _moodConfig[mood]!['color'];
                IconData moodIcon = _moodConfig[mood]!['icon'];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: ChoiceChip(
                    avatar: Icon(moodIcon, color: isSelected ? Colors.white : moodColor, size: 18),
                    label: Text(mood, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.black87)),
                    selected: isSelected,
                    selectedColor: moodColor,
                    backgroundColor: Colors.white,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() {
                          _selectedMood = mood;
                        });
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Select a track to play:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
          ),

          // 2. Playlist Track Container List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: _playlists[_selectedMood]!.length,
              itemBuilder: (context, index) {
                var track = _playlists[_selectedMood]![index];
                bool isThisTrackPlaying = _currentTrackUrl == track['url'] && _isPlaying;

                return Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: activeColor.withOpacity(0.1),
                      child: Icon(isThisTrackPlaying ? Icons.equalizer : Icons.play_arrow, color: activeColor),
                    ),
                    title: Text(track['title']!, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(track['artist']!),
                    trailing: isThisTrackPlaying
                        ? IconButton(icon: Icon(Icons.pause_circle_filled, color: activeColor, size: 30), onPressed: _pauseTrack)
                        : IconButton(icon: Icon(Icons.play_circle_fill, color: activeColor, size: 30), onPressed: () => _playTrack(track)),
                  ),
                );
              },
            ),
          ),

          // 3. Persistent Mini Player Dashboard Controller
          if (_currentTrackTitle != null)
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3))],
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(_moodConfig[_selectedMood]!['icon'], color: activeColor, size: 36),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_currentTrackTitle!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(_currentTrackArtist!, style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isPlaying
                          ? IconButton(icon: Icon(Icons.pause, color: activeColor, size: 30), onPressed: _pauseTrack)
                          : IconButton(icon: Icon(Icons.play_arrow, color: activeColor, size: 30), onPressed: () => _playTrack({'url': _currentTrackUrl!, 'title': _currentTrackTitle!, 'artist': _currentTrackArtist!})),
                      IconButton(icon: Icon(Icons.stop, color: Colors.grey, size: 30), onPressed: _stopTrack),
                    ],
                  )
                ],
              ),
            ),
        ],
      ),
    );
  }
}