import 'package:flutter/material.dart';
import 'live_session_screen.dart';
import 'session_library_screen.dart';

class MeetingsPage extends StatefulWidget {
  const MeetingsPage({super.key});

  @override
  State<MeetingsPage> createState() => _MeetingsPageState();
}

class _MeetingsPageState extends State<MeetingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meetings'),
        backgroundColor: const Color(0xFF5F299E),
        foregroundColor: Colors.white,
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Today'),
            Tab(text: 'Past'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Session Library',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SessionLibraryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Controls Row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Join Meeting Button
                Expanded(
                  child: Material(
                    color: const Color(0xFF5F299E),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        _showJoinMeetingDialog(context);
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.login, color: Colors.white, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'Join Meeting',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Start Instant Meeting Button
                Expanded(
                  child: Material(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        _startInstantMeeting(context);
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.video_call,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Start Meeting',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Upcoming Meetings
                _buildMeetingsList([
                  _MeetingData(
                    title: 'Flutter Course Review',
                    date: 'Aug 28, 2025',
                    time: '10:00 AM - 11:30 AM',
                    participants: 8,
                  ),
                  _MeetingData(
                    title: 'React Native Workshop',
                    date: 'Aug 30, 2025',
                    time: '02:00 PM - 03:30 PM',
                    participants: 12,
                  ),
                  _MeetingData(
                    title: 'Student Feedback Session',
                    date: 'Sep 02, 2025',
                    time: '11:00 AM - 12:00 PM',
                    participants: 15,
                  ),
                ], isUpcoming: true),

                // Today's Meetings
                _buildMeetingsList([
                  _MeetingData(
                    title: 'Project Updates',
                    date: 'Today',
                    time: '09:30 AM - 10:30 AM',
                    participants: 5,
                    isActive: false,
                  ),
                  _MeetingData(
                    title: 'UI/UX Design Review',
                    date: 'Today',
                    time: '02:30 PM - 03:30 PM',
                    participants: 6,
                    isActive: true,
                  ),
                  _MeetingData(
                    title: 'Student Q&A Session',
                    date: 'Today',
                    time: '04:00 PM - 05:00 PM',
                    participants: 20,
                    isActive: false,
                  ),
                ], isToday: true),

                // Past Meetings
                _buildMeetingsList([
                  _MeetingData(
                    title: 'Course Introduction',
                    date: 'Aug 20, 2025',
                    time: '10:00 AM - 11:30 AM',
                    participants: 18,
                  ),
                  _MeetingData(
                    title: 'JavaScript Basics',
                    date: 'Aug 18, 2025',
                    time: '02:00 PM - 03:30 PM',
                    participants: 14,
                  ),
                  _MeetingData(
                    title: 'Database Design',
                    date: 'Aug 15, 2025',
                    time: '11:00 AM - 12:30 PM',
                    participants: 10,
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF5F299E),
        child: const Icon(Icons.add),
        onPressed: () {
          // Show dialog to create a new scheduled meeting
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Schedule New Meeting'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Meeting Title',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Time',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Meeting Duration (minutes)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: const Icon(Icons.timer),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Enable auto-recording'),
                    value: false,
                    onChanged: (value) {},
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    title: const Text('Enable attendance tracking'),
                    value: true,
                    onChanged: (value) {},
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5F299E),
                  ),
                  onPressed: () {
                    // Create meeting logic
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('New meeting scheduled successfully'),
                      ),
                    );
                  },
                  child: const Text('Schedule'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showJoinMeetingDialog(BuildContext context) {
    final meetingIdController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: meetingIdController,
              decoration: InputDecoration(
                hintText: 'Enter meeting ID',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.tag),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5F299E),
            ),
            onPressed: () {
              Navigator.pop(context);
              if (meetingIdController.text.isNotEmpty) {
                // Join meeting with ID
                _joinMeetingWithId(context, meetingIdController.text);
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _startInstantMeeting(BuildContext context) {
    final meetingTitleController = TextEditingController(
      text: 'Instant Meeting',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start Instant Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: meetingTitleController,
              decoration: InputDecoration(
                labelText: 'Meeting Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              Navigator.pop(context);

              // Generate a random meeting ID
              final meetingId =
                  'MI-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

              // Navigate to live session screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LiveSessionScreen(
                    meetingTitle: meetingTitleController.text,
                    meetingId: meetingId,
                  ),
                ),
              );
            },
            child: const Text('Start Meeting'),
          ),
        ],
      ),
    );
  }

  void _showEditMeetingDialog(BuildContext context, _MeetingData meeting) {
    final meetingTitleController = TextEditingController(text: meeting.title);
    final dateController = TextEditingController(text: meeting.date);
    final timeController = TextEditingController(text: meeting.time);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: meetingTitleController,
              decoration: InputDecoration(
                labelText: 'Meeting Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: dateController,
              decoration: InputDecoration(
                labelText: 'Date',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: timeController,
              decoration: InputDecoration(
                labelText: 'Time',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: const Icon(Icons.access_time),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5F299E),
            ),
            onPressed: () {
              // Update meeting logic
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meeting updated successfully')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _startMeeting(BuildContext context, _MeetingData meeting) {
    // Generate a meeting ID based on the title
    final meetingId =
        'MI-${meeting.title.replaceAll(' ', '-')}-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    // Navigate to live session screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LiveSessionScreen(
          meetingTitle: meeting.title,
          meetingId: meetingId,
        ),
      ),
    );
  }

  void _joinMeeting(BuildContext context, _MeetingData meeting) {
    // Generate a meeting ID based on the title
    final meetingId =
        'MI-${meeting.title.replaceAll(' ', '-')}-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    // Navigate to live session screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LiveSessionScreen(
          meetingTitle: meeting.title,
          meetingId: meetingId,
        ),
      ),
    );
  }

  void _joinMeetingWithId(BuildContext context, String meetingId) {
    // Here you would validate the meeting ID and get the meeting title
    // For demo purposes, we'll create a placeholder
    final meetingTitle = 'Meeting $meetingId';

    // Navigate to live session screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            LiveSessionScreen(meetingTitle: meetingTitle, meetingId: meetingId),
      ),
    );
  }

  Widget _buildMeetingsList(
    List<_MeetingData> meetings, {
    bool isUpcoming = false,
    bool isToday = false,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: meetings.length,
      itemBuilder: (context, index) {
        final meeting = meetings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.videocam, color: Color(0xFF5F299E)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        meeting.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (isToday && meeting.isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      meeting.date,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      meeting.time,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.people, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      '${meeting.participants} participants',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (isUpcoming || (isToday && !meeting.isActive))
                      OutlinedButton(
                        onPressed: () {
                          // Edit meeting
                          _showEditMeetingDialog(context, meeting);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF5F299E)),
                        ),
                        child: const Text(
                          'Edit',
                          style: TextStyle(color: Color(0xFF5F299E)),
                        ),
                      ),
                    const SizedBox(width: 8),
                    if (isUpcoming || (isToday && !meeting.isActive))
                      ElevatedButton(
                        onPressed: () {
                          // Start meeting
                          _startMeeting(context, meeting);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5F299E),
                        ),
                        child: const Text('Start'),
                      )
                    else if (isToday && meeting.isActive)
                      ElevatedButton(
                        onPressed: () {
                          // Join the active meeting
                          _joinMeeting(context, meeting);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Join Now'),
                      )
                    else
                      OutlinedButton(
                        onPressed: () {
                          // View recording or details
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const SessionLibraryScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF5F299E)),
                        ),
                        child: const Text(
                          'View Details',
                          style: TextStyle(color: Color(0xFF5F299E)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MeetingData {
  final String title;
  final String date;
  final String time;
  final int participants;
  final bool isActive;

  _MeetingData({
    required this.title,
    required this.date,
    required this.time,
    required this.participants,
    this.isActive = false,
  });
}
