import 'dart:async';
import 'package:flutter/material.dart';

class LiveSessionScreen extends StatefulWidget {
  final String meetingTitle;
  final String meetingId;

  const LiveSessionScreen({
    super.key,
    required this.meetingTitle,
    required this.meetingId,
  });

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  bool _isMicMuted = false;
  bool _isVideoOff = false;
  bool _isScreenSharing = false;
  bool _isChatOpen = false;
  bool _isWhiteboardOpen = false;
  bool _isNotesOpen = false;
  bool _isBreakoutRoomsOpen = false;
  bool _isParticipantListVisible = true;

  int _elapsedSeconds = 0;
  late Timer _timer;

  // Sample participants list
  final List<ParticipantData> _participants = [
    ParticipantData(name: 'John Smith', isHost: true),
    ParticipantData(name: 'Sarah Johnson', isMuted: true),
    ParticipantData(name: 'Michael Brown'),
    ParticipantData(name: 'Emily Davis'),
    ParticipantData(name: 'Robert Wilson'),
  ];

  @override
  void initState() {
    super.initState();
    // Start session timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _toggleMute() {
    setState(() {
      _isMicMuted = !_isMicMuted;
    });
  }

  void _toggleVideo() {
    setState(() {
      _isVideoOff = !_isVideoOff;
    });
  }

  void _toggleScreenShare() {
    setState(() {
      _isScreenSharing = !_isScreenSharing;
    });
  }

  void _toggleChat() {
    setState(() {
      _isChatOpen = !_isChatOpen;
      if (_isChatOpen) {
        _isWhiteboardOpen = false;
        _isNotesOpen = false;
        _isBreakoutRoomsOpen = false;
      }
    });
  }

  void _toggleWhiteboard() {
    setState(() {
      _isWhiteboardOpen = !_isWhiteboardOpen;
      if (_isWhiteboardOpen) {
        _isChatOpen = false;
        _isNotesOpen = false;
        _isBreakoutRoomsOpen = false;
      }
    });
  }

  void _toggleNotes() {
    setState(() {
      _isNotesOpen = !_isNotesOpen;
      if (_isNotesOpen) {
        _isChatOpen = false;
        _isWhiteboardOpen = false;
        _isBreakoutRoomsOpen = false;
      }
    });
  }

  void _toggleBreakoutRooms() {
    setState(() {
      _isBreakoutRoomsOpen = !_isBreakoutRoomsOpen;
      if (_isBreakoutRoomsOpen) {
        _isChatOpen = false;
        _isWhiteboardOpen = false;
        _isNotesOpen = false;
      }
    });
  }

  void _toggleParticipantsList() {
    setState(() {
      _isParticipantListVisible = !_isParticipantListVisible;
    });
  }

  void _muteParticipant(int index) {
    setState(() {
      _participants[index].isMuted = !_participants[index].isMuted;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _participants[index].isMuted
              ? '${_participants[index].name} has been muted'
              : '${_participants[index].name} has been unmuted',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _removeParticipant(int index) {
    final name = _participants[index].name;
    setState(() {
      _participants.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name has been removed from the meeting'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.meetingTitle),
            Text(
              'Meeting ID: ${widget.meetingId}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          // Participants toggle button (visible only on mobile)
          if (isMobile)
            IconButton(
              icon: Icon(
                _isParticipantListVisible ? Icons.people : Icons.people_outline,
                color: _isParticipantListVisible ? Colors.blue : Colors.white,
              ),
              onPressed: _toggleParticipantsList,
              tooltip: 'Toggle participants',
            ),
          // Leave Meeting button
          TextButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Leave Meeting'),
                  content: const Text(
                    'Are you sure you want to leave this meeting?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Return to meetings page
                      },
                      child: const Text('Leave'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            label: const Text(
              'Leave',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          // Session timer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer, size: 16),
                const SizedBox(width: 4),
                Text(_formatTime(_elapsedSeconds)),
              ],
            ),
          ),
        ],
      ),
      body: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      bottomNavigationBar: _buildBottomNavigationBar(isMobile),
    );
  }

  Widget _buildMobileLayout() {
    // Check different visibility states for responsive layout
    bool onlyParticipantsVisible =
        _isParticipantListVisible &&
        !(_isChatOpen ||
            _isWhiteboardOpen ||
            _isNotesOpen ||
            _isBreakoutRoomsOpen);

    bool anySidePanelVisible =
        _isChatOpen ||
        _isWhiteboardOpen ||
        _isNotesOpen ||
        _isBreakoutRoomsOpen;

    // If chat or other panel is open, show it in full screen
    if (anySidePanelVisible) {
      return Container(color: Colors.grey[800], child: _buildSidePanel());
    }

    return Column(
      children: [
        // Main video area - only show if participants isn't the only visible panel
        if (!onlyParticipantsVisible)
          Expanded(
            flex: _isParticipantListVisible ? 6 : 10,
            child: Container(
              color: Colors.grey[900],
              child: Stack(
                children: [
                  GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 3 / 4,
                        ),
                    itemCount: _participants.length,
                    itemBuilder: (context, index) {
                      return _buildParticipantVideo(_participants[index]);
                    },
                  ),
                  if (_isScreenSharing)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.screen_share,
                              color: Colors.green,
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Sharing screen',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

        // Participants list
        if (_isParticipantListVisible)
          Expanded(
            flex: onlyParticipantsVisible ? 10 : 4,
            child: Container(
              width: double.infinity,
              color: Colors.grey[850],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade700,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Participants',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade700,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${_participants.length}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 22,
                                color: Colors.white,
                              ),
                              onPressed: _toggleParticipantsList,
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.only(left: 8),
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Participants list
                  Expanded(child: _buildParticipantsList()),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    // Check if a side panel is visible
    bool anySidePanelVisible =
        _isChatOpen ||
        _isWhiteboardOpen ||
        _isNotesOpen ||
        _isBreakoutRoomsOpen;

    // If chat or other panel is open, show it in full screen
    if (anySidePanelVisible) {
      return Container(color: Colors.grey[800], child: _buildSidePanel());
    }

    return Row(
      children: [
        // Main content (video area)
        Expanded(
          flex: 3,
          child: Container(
            color: Colors.grey[900],
            child: Stack(
              children: [
                // Main video grid
                GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 16 / 9,
                  ),
                  itemCount: _participants.length,
                  itemBuilder: (context, index) {
                    return _buildParticipantVideo(_participants[index]);
                  },
                ),

                // Floating controls
                if (_isScreenSharing)
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.screen_share, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'You are sharing your screen',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Side panel removed as we now show it full screen when active

        // Participants list (desktop)
        if (_isParticipantListVisible)
          Container(
            width: 240,
            color: Colors.grey[850],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with count badge
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade700, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Participants',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade700,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_participants.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Scrollable participants list
                Expanded(child: _buildParticipantsList()),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildParticipantsList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: _participants.length,
      itemBuilder: (context, index) {
        final participant = _participants[index];
        return Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade800, width: 0.5),
            ),
            color: index % 2 == 0 ? Colors.grey[800] : Colors.grey[850],
          ),
          child: ListTile(
            dense: false, // Allow more vertical space
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4, // Add some vertical padding
            ),
            leading: CircleAvatar(
              backgroundColor: participant.isHost
                  ? Colors.blue
                  : Colors.grey[700],
              radius: 18, // Larger avatar
              child: Text(
                participant.name.substring(0, 1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ), // Larger text
              ),
            ),
            title: Text(
              participant.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ), // Larger font
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: participant.isHost
                        ? Colors.blue.shade700
                        : Colors.grey[700],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    participant.isHost ? 'Host' : 'Guest',
                    style: TextStyle(
                      color: participant.isHost
                          ? Colors.white
                          : Colors.grey[300],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (participant.isMuted)
                  Container(
                    margin: const EdgeInsets.only(left: 6, top: 2),
                    child: const Icon(
                      Icons.mic_off,
                      color: Colors.red,
                      size: 16,
                    ),
                  ),
              ],
            ),
            trailing: SizedBox(
              width: 80, // Increased width for larger icons
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _muteParticipant(index),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0), // Larger tap target
                        child: Icon(
                          participant.isMuted ? Icons.mic_off : Icons.mic,
                          color: participant.isMuted
                              ? Colors.red
                              : Colors.white,
                          size: 22, // Larger icon
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // More spacing
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _removeParticipant(index),
                      child: const Padding(
                        padding: EdgeInsets.all(6.0), // Larger tap target
                        child: Icon(
                          Icons.person_remove,
                          color: Colors.red,
                          size: 22, // Larger icon
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(bool isMobile) {
    return SafeArea(
      child: Container(
        color: Colors.black,
        height: isMobile ? 70 : 90,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildControlButton(
                icon: _isMicMuted ? Icons.mic_off : Icons.mic,
                label: _isMicMuted ? 'Unmute' : 'Mute',
                color: _isMicMuted ? Colors.red : Colors.white,
                onPressed: _toggleMute,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: _isVideoOff ? Icons.videocam_off : Icons.videocam,
                label: _isVideoOff ? 'Start Video' : 'Stop Video',
                color: _isVideoOff ? Colors.red : Colors.white,
                onPressed: _toggleVideo,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: Icons.screen_share,
                label: 'Share',
                color: _isScreenSharing ? Colors.green : Colors.white,
                onPressed: _toggleScreenShare,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: Icons.chat,
                label: 'Chat',
                color: _isChatOpen ? Colors.blue : Colors.white,
                onPressed: _toggleChat,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: Icons.draw,
                label: 'Board',
                color: _isWhiteboardOpen ? Colors.blue : Colors.white,
                onPressed: _toggleWhiteboard,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: Icons.note_alt,
                label: 'Notes',
                color: _isNotesOpen ? Colors.blue : Colors.white,
                onPressed: _toggleNotes,
                isMobile: isMobile,
              ),
              const SizedBox(width: 8),
              _buildControlButton(
                icon: Icons.grid_view,
                label: 'Rooms',
                color: _isBreakoutRoomsOpen ? Colors.blue : Colors.white,
                onPressed: _toggleBreakoutRooms,
                isMobile: isMobile,
              ),
              // Add some padding at the end to ensure scrollability
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isMobile = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(icon, color: color, size: isMobile ? 22 : 26),
          onPressed: onPressed,
          tooltip: label,
          padding: EdgeInsets.all(isMobile ? 6 : 10),
          constraints: BoxConstraints(
            minWidth: isMobile ? 40 : 48,
            minHeight: isMobile ? 40 : 48,
          ),
        ),
        // Show labels on both mobile and desktop with compact size
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: isMobile ? 10 : 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantVideo(ParticipantData participant) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: participant.isHost
                ? const Icon(Icons.person, color: Colors.white, size: 48)
                : Text(
                    participant.name.substring(0, 1),
                    style: const TextStyle(color: Colors.white, fontSize: 36),
                  ),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                if (participant.isMuted)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(Icons.mic_off, color: Colors.red, size: 16),
                  ),
                Text(
                  participant.name,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        if (participant.isHost)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Host',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSidePanel() {
    if (_isChatOpen) {
      return _buildChatPanel();
    } else if (_isWhiteboardOpen) {
      return _buildWhiteboardPanel();
    } else if (_isNotesOpen) {
      return _buildNotesPanel();
    } else if (_isBreakoutRoomsOpen) {
      return _buildBreakoutRoomsPanel();
    }

    // Default panel (shouldn't reach here)
    return const SizedBox();
  }

  Widget _buildChatPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade700, width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: _toggleChat,
                tooltip: 'Close Chat',
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.grey[900],
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: const [
                _ChatMessage(
                  sender: 'John Smith',
                  message: 'Hello everyone! Welcome to the meeting.',
                  time: '10:01 AM',
                  isHost: true,
                ),
                _ChatMessage(
                  sender: 'Sarah Johnson',
                  message: 'Hi John, thanks for organizing this session.',
                  time: '10:02 AM',
                ),
                _ChatMessage(
                  sender: 'Michael Brown',
                  message: 'Can we go through the agenda once more?',
                  time: '10:03 AM',
                ),
                _ChatMessage(
                  sender: 'John Smith',
                  message:
                      'Sure, we will be covering the following topics today: 1) Project updates, 2) Release schedule, 3) Task assignments for next sprint, and 4) Q&A session.',
                  time: '10:04 AM',
                  isHost: true,
                ),
                _ChatMessage(
                  sender: 'Emily Davis',
                  message:
                      'Looking forward to the discussion on release schedule!',
                  time: '10:05 AM',
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[850],
            border: Border(
              top: BorderSide(color: Colors.grey.shade700, width: 1),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      filled: true,
                      fillColor: Colors.grey[700],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.emoji_emotions_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          // Show emoji picker
                        },
                      ),
                    ),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () {
                      // Send message
                    },
                    iconSize: 22,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWhiteboardPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Whiteboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(color: Colors.grey),
        Expanded(
          child: Container(
            color: Colors.white,
            margin: const EdgeInsets.all(16),
            child: const Center(
              child: Text(
                'Whiteboard Canvas Area',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
        ),
        const Divider(color: Colors.grey),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.brush, color: Colors.white),
                onPressed: () {},
                tooltip: 'Brush',
              ),
              IconButton(
                icon: const Icon(Icons.text_fields, color: Colors.white),
                onPressed: () {},
                tooltip: 'Text',
              ),
              IconButton(
                icon: const Icon(Icons.circle_outlined, color: Colors.white),
                onPressed: () {},
                tooltip: 'Shape',
              ),
              IconButton(
                icon: const Icon(Icons.undo, color: Colors.white),
                onPressed: () {},
                tooltip: 'Undo',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: () {},
                tooltip: 'Clear',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotesPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Meeting Notes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(color: Colors.grey),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                hintText: 'Take notes during the meeting...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                filled: true,
                fillColor: Colors.grey[900],
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ),
        const Divider(color: Colors.grey),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  // Save notes
                },
                icon: const Icon(Icons.save),
                label: const Text('Save Notes'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakoutRoomsPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Breakout Rooms',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Divider(color: Colors.grey),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _BreakoutRoomItem(
                name: 'Room 1',
                participants: ['Sarah Johnson', 'Michael Brown'],
                onJoin: () {},
              ),
              _BreakoutRoomItem(
                name: 'Room 2',
                participants: ['Emily Davis', 'Robert Wilson'],
                onJoin: () {},
              ),
            ],
          ),
        ),
        const Divider(color: Colors.grey),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  // Create new breakout room
                },
                icon: const Icon(Icons.add),
                label: const Text('New Room'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // Close all breakout rooms
                },
                icon: const Icon(Icons.close),
                label: const Text('Close All Rooms'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ParticipantData {
  final String name;
  bool isMuted;
  final bool isHost;

  ParticipantData({
    required this.name,
    this.isMuted = false,
    this.isHost = false,
  });
}

class _ChatMessage extends StatelessWidget {
  final String sender;
  final String message;
  final String time;
  final bool isHost;

  const _ChatMessage({
    required this.sender,
    required this.message,
    required this.time,
    this.isHost = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            backgroundColor: isHost ? Colors.blue : Colors.grey[600],
            radius: 20,
            child: Text(
              sender.substring(0, 1),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Message content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sender and time
                Row(
                  children: [
                    Text(
                      sender,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isHost ? Colors.blue : Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    if (isHost)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Host',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      time,
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Message text
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isHost
                        ? Colors.blue.withOpacity(0.2)
                        : Colors.grey[800],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakoutRoomItem extends StatelessWidget {
  final String name;
  final List<String> participants;
  final VoidCallback onJoin;

  const _BreakoutRoomItem({
    required this.name,
    required this.participants,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[700],
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${participants.length} participants',
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 8),
            ...participants.map(
              (participant) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  participant,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: onJoin,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Join Room'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
