import 'package:flutter/material.dart';
import 'sos_dialer.dart';
import 'voice_assistant.dart';
import 'exercise_timer.dart';
import 'relaxation_hub.dart';

class Dashboard extends StatelessWidget {
  // A cohesive modern color palette that matches your goal
  static const Color primaryTeal = Color(0xFF008080); // Base color
  static const Color primaryBlue = Color(0xFF007BFF); // Accent color
  static const Color textWhite = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Key for background visual dominance
      appBar: AppBar(
        title: Text("Welcome to AssistiveOne", style: TextStyle(fontWeight: FontWeight.bold, color: textWhite)),
        backgroundColor: Colors.transparent, // Transparent to show background
        elevation: 0,
        actions: [
          CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.person, color: textWhite)),
          SizedBox(width: 20)
        ],
      ),
      body: Container(
        // Background Gradient
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primaryTeal, primaryBlue.withOpacity(0.8)],
          ),
        ),
        child: Stack(
          // Background geometry blobs
          children: [
            Positioned(
              top: -100,
              right: -50,
              child: _buildBackgroundShape(250, primaryBlue.withOpacity(0.3)),
            ),
            Positioned(
              bottom: 10,
              left: -50,
              child: _buildBackgroundShape(200, primaryTeal.withOpacity(0.2)),
            ),
            
            // Main content logic
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Phase 1 Header/Greeting
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hi Prisha,", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textWhite)),
                        SizedBox(height: 5),
                        Text("Your simplified control hub is ready.", style: TextStyle(fontSize: 16, color: Colors.white70)),
                      ],
                    ),
                  ),
                  
                  // Phase 2 The GridView
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: GridView.count(
                        crossAxisCount: 2, // 2 large cards per row
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.85, // Adjusts card height ratio
                        children: [
                          _buildAttractiveCard(
                            context,
                            "Emergency SOS",
                            "One-touch dial & contacts",
                            Icons.phone_in_talk,
                            [Color(0xFFFF416C), Color(0xFFFF4B2B)], // Red gradient
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => SosDialer())),
                          ),
                          _buildAttractiveCard(
                            context,
                            "Voice Assistant",
                            "Type to Speak & help",
                            Icons.record_voice_over,
                            [Color(0xFF43CEA2), Color(0xFF185A9D)], // Green/Blue gradient
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => VoiceAssistant())),
                          ),
                          _buildAttractiveCard(
                            context,
                            "Therapy Timer",
                            "Track reps & exercises",
                            Icons.history,
                            [Color(0xFFFC4A1A), Color(0xFFF7B733)], // Orange gradient
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => ExerciseTimer())),
                          ),
                          _buildAttractiveCard(
                            context,
                            "Relaxation Hub",
                            "Soothing music & audio",
                            Icons.music_note,
                            [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // Purple gradient
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => RelaxationHub())),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Step 2 Helper Widget: Circular Background Decoration
  Widget _buildBackgroundShape(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  // Step 3 Helper Widget: The Premium/Attractive Card
  Widget _buildAttractiveCard(
      context, String title, String subtitle, IconData icon, List<Color> colors, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        shadowColor: colors[0].withOpacity(0.5), // Colored shadows for modern look
        clipBehavior: Clip.antiAlias, // Important for maintaining smooth corners with internal widgets
        child: Container(
          // Step 1: Card Gradients
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Stack(
            children: [
              // Subtle background geometric detail on the card itself
              Positioned(top: -10, right: -10, child: Icon(icon, size: 80, color: Colors.white10)),
              
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // step 4 Elevated Icon Display
                    CircleAvatar(
                      backgroundColor: Colors.white30,
                      radius: 28,
                      child: Icon(icon, size: 30, color: textWhite),
                    ),
                    Spacer(),
                    Text(
                      title,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textWhite),
                    ),
                    SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.white70, fontStyle: FontStyle.italic),
                      maxLines: 1, // Prevents subtitle layout breaking
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}