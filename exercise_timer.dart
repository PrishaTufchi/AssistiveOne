import 'dart:async';
import 'package:flutter/material.dart';

class ExerciseTimer extends StatefulWidget {
  @override
  _ExerciseTimerState createState() => _ExerciseTimerState();
}

class _ExerciseTimerState extends State<ExerciseTimer> {
  Timer? _timer;
  bool _isRunning = false;
  int _secondsElapsed = 0;
  int _repCount = 0;
  
  // Default exercise configuration selection
  int _selectedExerciseIndex = 0;

  // Senior-Friendly Exercise List with default target rep-pacing (seconds per rep)
  final List<Map<String, dynamic>> _exercises = [
    {
      'name': 'Chair Stands',
      'desc': 'Slowly stand up from a chair, hold for a second, and sit back down. Strengthens legs and balance.',
      'paceSeconds': 4,
      'icon': Icons.chair,
      'color': Colors.deepOrange,
    },
    {
      'name': 'Wall Push-Ups',
      'desc': 'Face a wall a step away, place hands flat, lean in slowly and push back. Safe upper-body strength.',
      'paceSeconds': 4,
      'icon': Icons.accessibility_new,
      'color': Colors.teal,
    },
    {
      'name': 'Seated Arm Raises',
      'desc': 'Sit straight and raise both arms up to the sides, then lower them gently. Improves shoulder mobility.',
      'paceSeconds': 3,
      'icon': Icons.airline_seat_recline_normal,
      'color': Colors.blue,
    },
    {
      'name': 'Ankle Circles',
      'desc': 'Lift one foot slightly off the floor and rotate your ankle in smooth circles. Great for joint flexibility.',
      'paceSeconds': 2,
      'icon': Icons.directions_walk,
      'color': Colors.purple,
    },
  ];

  void _startTimer() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
    });

    int pace = _exercises[_selectedExerciseIndex]['paceSeconds'];

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _secondsElapsed++;
        // Calculate a completed repetition based on the rhythmic exercise pacing
        if (_secondsElapsed % pace == 0) {
          _repCount++;
        }
      });
    });
  }

  void _stopTimer() {
    if (!_isRunning) return;

    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTracker() {
    _stopTimer();
    setState(() {
      _secondsElapsed = 0;
      _repCount = 0;
    });
  }

  // Format seconds into a clean, easy-to-read MM:SS format
  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel(); // Memory leak guard standard for VTU evaluation
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var currentExercise = _exercises[_selectedExerciseIndex];
    Color themeColor = currentExercise['color'];

    return Scaffold(
      backgroundColor: Color(0xFFF7F9FC),
      appBar: AppBar(
        title: Text("Therapy Tracker", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: themeColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Horizontal Exercise Selector Carousel
          Container(
            height: 90,
            color: themeColor.withOpacity(0.05),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                bool isSelected = _selectedExerciseIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: ElevatedButton.icon(
                    icon: Icon(_exercises[index]['icon'], color: isSelected ? Colors.white : _exercises[index]['color']),
                    label: Text(_exercises[index]['name'], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected ? _exercises[index]['color'] : Colors.white,
                      foregroundColor: isSelected ? Colors.white : Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: isSelected ? 4 : 1,
                    ),
                    onPressed: _isRunning ? null : () { // Prevent changing exercise mid-routine
                      setState(() {
                        _selectedExerciseIndex = index;
                        _resetTracker();
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // 2. Clear Instruction Panel Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("How to perform:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey[600])),
                  SizedBox(height: 6),
                  Text(currentExercise['desc'], style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.4)),
                ],
              ),
            ),
          ),

          Spacer(),

          // 3. Central Dynamic Counter Display (Massive Visibility Numbers)
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: _isRunning ? themeColor : Colors.grey.shade300, width: 8),
              boxShadow: [BoxShadow(color: themeColor.withOpacity(0.15), blurRadius: 20, spreadRadius: 5)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "REPS DONE",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[500], letterSpacing: 1.5),
                ),
                Text(
                  "$_repCount",
                  style: TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: themeColor),
                ),
                SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer, size: 18, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      _formatTime(_secondsElapsed),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.grey[700]),
                    ),
                  ],
                )
              ],
            ),
          ),

          Spacer(),

          // 4. Large-Format Action Controller Buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
            child: Row(
              children: [
                // START BUTTON
                Expanded(
                  child: SizedBox(
                    height: 65,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.play_arrow, size: 30),
                      label: Text("START", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        elevation: _isRunning ? 0 : 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _isRunning ? null : _startTimer,
                    ),
                  ),
                ),
                SizedBox(width: 16),
                // STOP BUTTON
                Expanded(
                  child: SizedBox(
                    height: 65,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.stop, size: 30),
                      label: Text("STOP", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: _isRunning ? 4 : 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _isRunning ? _stopTimer : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Clear reset option if an active routine is stopped
          if (!_isRunning && _secondsElapsed > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: TextButton.icon(
                icon: Icon(Icons.refresh, color: Colors.blueGrey),
                label: Text("Reset Counters", style: TextStyle(color: Colors.blueGrey, fontSize: 16, fontWeight: FontWeight.w600)),
                onPressed: _resetTracker,
              ),
            )
        ],
      ),
    );
  }
}