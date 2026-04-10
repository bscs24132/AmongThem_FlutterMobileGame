import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const FileTransferGame());
}

class FileTransferGame extends StatelessWidget {
  const FileTransferGame({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'File Transfer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const FileTransferScreen(),
    );
  }
}

class FileTransferScreen extends StatefulWidget {
  const FileTransferScreen({Key? key}) : super(key: key);

  @override
  State<FileTransferScreen> createState() => _FileTransferScreenState();
}

class _FileTransferScreenState extends State<FileTransferScreen>
    with TickerProviderStateMixin {
  bool isDownloading = false;
  bool isUploading = false;
  bool downloadComplete = false;
  bool gameCompleted = false;
  bool showDownloadBox = false;
  bool showUploadBox = false;
  double downloadProgress = 0.0;
  double uploadProgress = 0.0;

  AnimationController? _downloadController;
  AnimationController? _uploadController;
  Animation<double>? _downloadAnimation;
  Animation<double>? _uploadAnimation;
  final Random random = Random();

  @override
  void dispose() {
    _downloadController?.dispose();
    _uploadController?.dispose();
    super.dispose();
  }

  void _showDownloadBox() {
    setState(() {
      showDownloadBox = true;
      showUploadBox = false;
    });
  }

  void _showUploadBox() {
    if (!downloadComplete) return;

    setState(() {
      showUploadBox = true;
      showDownloadBox = false;
    });
  }

  void _hideBoxes() {
    setState(() {
      showDownloadBox = false;
      showUploadBox = false;
    });
  }

  void _startDownload() {
    if (isDownloading || downloadComplete) return;

    final duration = 2 + random.nextDouble() * 2; // 2-4 seconds

    setState(() {
      isDownloading = true;
      downloadProgress = 0.0;
    });

    _downloadController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (duration * 1000).toInt()),
    );

    _downloadAnimation =
    Tween<double>(begin: 0.0, end: 1.0).animate(_downloadController!)
      ..addListener(() {
        setState(() {
          downloadProgress = _downloadAnimation!.value;
        });
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            isDownloading = false;
            downloadComplete = true;
            downloadProgress = 1.0;
            showDownloadBox = false;
          });
        }
      });

    _downloadController!.forward();
  }

  void _startUpload() {
    if (!downloadComplete || isUploading) return;

    final duration = 2 + random.nextDouble() * 2; // 2-4 seconds

    setState(() {
      isUploading = true;
      uploadProgress = 0.0;
    });

    _uploadController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (duration * 1000).toInt()),
    );

    _uploadAnimation =
    Tween<double>(begin: 0.0, end: 1.0).animate(_uploadController!)
      ..addListener(() {
        setState(() {
          uploadProgress = _uploadAnimation!.value;
        });
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            isUploading = false;
            gameCompleted = true;
            uploadProgress = 1.0;
            showUploadBox = false;
          });
        }
      });

    _uploadController!.forward();
  }

  @override
  Widget build(BuildContext context) {
    // LANDSCAPE MODE: Optimized for 800x450
    return Scaffold(
        appBar: AppBar(
          title: const Text(
            'FILE TRANSFER',
            style: TextStyle(
              color: Color(0xFFe6e6e6),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 13,
            ),
          ),
          backgroundColor: const Color(0xFF16213e),
          elevation: 0,
          centerTitle: true,
          toolbarHeight: 36,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF1a1a2e),
                const Color(0xFF16213e),
                const Color(0xFF0f3460),
              ],
            ),
          ),
          child: gameCompleted
              ? _buildCompletionScreen()
              : Stack(
            children: [
              Row(
                children: [
                  // Left side - Instructions
                  SizedBox(
                    width: 120,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: _buildInstructions(),
                    ),
                  ),
                  // Right side - Main game area
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // File icon
                          Icon(
                            Icons.insert_drive_file,
                            size: 50,
                            color: downloadComplete
                                ? Color(0xFF00ff00)
                                : Color(0xFF4a4a4a),
                          ),
                          const SizedBox(height: 16),

                          // Download and Upload boxes
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildTaskBox(
                                title: 'DOWNLOAD',
                                icon: Icons.download,
                                isComplete: downloadComplete,
                                onTap: _showDownloadBox,
                                color: Color(0xFF0D47A1),
                              ),
                              const SizedBox(width: 24),
                              _buildTaskBox(
                                title: 'UPLOAD',
                                icon: Icons.upload,
                                isComplete: gameCompleted,
                                onTap: _showUploadBox,
                                color: downloadComplete
                                    ? Color(0xFF1B5E20)
                                    : Color(0xFF4a4a4a),
                                isEnabled: downloadComplete,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Download Box Overlay
              if (showDownloadBox) _buildDownloadBox(),

              // Upload Box Overlay
              if (showUploadBox) _buildUploadBox(),
            ],
          ),
        ),
    );
  }

  Widget _buildTaskBox({
    required String title,
    required IconData icon,
    required bool isComplete,
    required VoidCallback onTap,
    required Color color,
    bool isEnabled = true,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Color(0xFF4a4a4a),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: Color(0xFFe6e6e6),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: Color(0xFFe6e6e6),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            if (isComplete) ...[
              const SizedBox(height: 4),
              Icon(
                Icons.check_circle,
                color: Color(0xFF00ff00),
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadBox() {
    return GestureDetector(
      onTap: _hideBoxes,
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2d4059),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF4a4a4a),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DOWNLOAD FILE',
                    style: TextStyle(
                      color: Color(0xFFe6e6e6),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: isDownloading || downloadComplete
                        ? null
                        : _startDownload,
                    icon: Icon(
                      downloadComplete ? Icons.check : Icons.download,
                      color: Color(0xFFe6e6e6),
                      size: 18,
                    ),
                    label: Text(
                      downloadComplete ? 'Downloaded' : 'Start Download',
                      style: TextStyle(fontSize: 13, color: Color(0xFFe6e6e6)),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      backgroundColor: downloadComplete
                          ? Color(0xFF1B5E20)
                          : Color(0xFF0D47A1),
                      disabledBackgroundColor: Color(0xFF4a4a4a),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (isDownloading) ...[
                    SizedBox(
                      width: 200,
                      child: LinearProgressIndicator(
                        value: downloadProgress,
                        minHeight: 5,
                        backgroundColor: Color(0xFF4a4a4a),
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF0D47A1)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Downloading... ${(downloadProgress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFe6e6e6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _hideBoxes,
                    child: Text(
                      'CLOSE',
                      style: TextStyle(
                        color: Color(0xFFe6e6e6),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadBox() {
    return GestureDetector(
      onTap: _hideBoxes,
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2d4059),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF4a4a4a),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'UPLOAD FILE',
                    style: TextStyle(
                      color: Color(0xFFe6e6e6),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed:
                    (!downloadComplete || isUploading || gameCompleted)
                        ? null
                        : _startUpload,
                    icon: Icon(Icons.upload,
                        color: Color(0xFFe6e6e6), size: 18),
                    label: Text(
                      isUploading ? 'Uploading...' : 'Start Upload',
                      style: TextStyle(fontSize: 13, color: Color(0xFFe6e6e6)),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      backgroundColor: Color(0xFF1B5E20),
                      disabledBackgroundColor: Color(0xFF4a4a4a),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (isUploading) ...[
                    SizedBox(
                      width: 200,
                      child: LinearProgressIndicator(
                        value: uploadProgress,
                        minHeight: 5,
                        backgroundColor: Color(0xFF4a4a4a),
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF1B5E20)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Uploading... ${(uploadProgress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFe6e6e6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _hideBoxes,
                    child: Text(
                      'CLOSE',
                      style: TextStyle(
                        color: Color(0xFFe6e6e6),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2d4059).withOpacity(0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFe6e6e6).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'COMPLETE FILE TRANSFER',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFFe6e6e6),
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Download then upload',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFFe6e6e6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF00ff00),
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'TRANSFER COMPLETE!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00ff00),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'File successfully transferred',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFe6e6e6),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF006400),
              padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'CONTINUE',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}