import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:education_group_chat/features/chat/providers/chat_provider.dart';
import 'package:education_group_chat/features/settings/providers/settings_provider.dart';
import 'package:education_group_chat/core/constants/constants.dart';
import 'package:education_group_chat/features/chat/screens/chat_screen.dart';
import 'package:education_group_chat/features/settings/screens/settings_screen.dart';
import 'package:education_group_chat/features/auth/screens/lock_screen.dart';
import 'package:education_group_chat/features/exam/screens/subject_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';

  final List<String> bannerImages = [
    'assets/images/banner1.png',
    'assets/images/banner2.png',
  ];

  String _getBengaliNumber(int number) {
    const englishToBengali = {
      '0': '০', '1': '১', '2': '২', '3': '৩', '4': '৪',
      '5': '৫', '6': '৬', '7': '৭', '8': '৮', '9': '৯'
    };
    return number.toString().split('').map((c) => englishToBengali[c] ?? c).join('');
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'All': return Icons.all_inclusive;
      case 'Math': return Icons.calculate;
      case 'Physics': return Icons.lightbulb_outline;
      case 'Chemistry': return Icons.science;
      case 'Higher Math': return Icons.functions;
      case 'MCQ Exam': return Icons.quiz;
      case 'Final Exam': return Icons.school;
      default: return Icons.category;
    }
  }

  Future<void> _launchYoutubeUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  // Helper method to extract video ID for thumbnail
  String _extractVideoId(String url) {
    final regExp = RegExp(
      r'.*(?:youtu.be\/|v\/|u\/\w\/|embed\/|watch\?v=|\&v=)([^#\&\?]*).*',
      caseSensitive: false,
      multiLine: false,
    );
    final match = regExp.firstMatch(url);
    if (match != null && match.groupCount >= 1) {
      return match.group(1) ?? '';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final categories = ['All', ...VideoLink.subjectVideos.keys.toList()];
    
    List<String> displayVideos = [];
    if (selectedCategory == 'All') {
      for (var videos in VideoLink.subjectVideos.values) {
        displayVideos.addAll(videos);
      }
    } else {
      displayVideos = VideoLink.subjectVideos[selectedCategory] ?? [];
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          AppText.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 2,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                onPressed: () {
                  if (settingsProvider.isChatLockEnabled && !settingsProvider.isUnlockedForSession) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LockScreen()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ChatScreen()),
                    );
                  }
                },
              ),
              if (chatProvider.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${chatProvider.unreadCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            
            // Image Slider
            CarouselSlider(
              options: CarouselOptions(
                height: 110.0,
                autoPlay: true,
                enlargeCenterPage: true,
                autoPlayInterval: const Duration(seconds: 4),
                viewportFraction: 0.9,
              ),
              items: bannerImages.map((imagePath) {
                return Builder(
                  builder: (BuildContext context) {
                    return Container(
                      width: MediaQuery.of(context).size.width,
                      margin: const EdgeInsets.symmetric(horizontal: 5.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: AppColors.primaryColor.withOpacity(0.2),
                        image: DecorationImage(
                          image: AssetImage(imagePath),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),

            // Score Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryColor, AppColors.primaryColor.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: const [
                        Text('Score', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        SizedBox(height: 4),
                        Text('9/10', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(width: 1, height: 40, color: Colors.white30),
                    Column(
                      children: const [
                        Text('Result', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        SizedBox(height: 4),
                        Text('A+', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(width: 1, height: 40, color: Colors.white30),
                    Column(
                      children: const [
                        Text('Next Exam', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        SizedBox(height: 4),
                        Text('Soon', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Categories (Wrap for 2 rows)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 12.0,
                runSpacing: 12.0,
                children: categories.map((category) {
                  final isSelected = selectedCategory == category;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      if (category == 'MCQ Exam') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SubjectSelectionScreen(examType: 'MCQ'),
                          ),
                        );
                        return;
                      }
                      if (category == 'Final Exam') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SubjectSelectionScreen(examType: 'Final'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? AppColors.primaryColor : Colors.grey[300]!),
                        boxShadow: isSelected ? [
                          BoxShadow(color: AppColors.primaryColor.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))
                        ] : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getCategoryIcon(category),
                            color: isSelected ? Colors.white : AppColors.primaryColor,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Video List Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                selectedCategory == 'All' ? 'সকল ক্লাস' : '$selectedCategory ক্লাস',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 12),

            // Video List (using shrinkWrap since it's inside SingleChildScrollView)
            if (displayVideos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: Text(
                    'ক্লাস খুব তাড়াতাড়ি আসবে',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey),
                  ),
                ),
              )
            else
              ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: displayVideos.length,
                itemBuilder: (context, index) {
                  final videoUrl = displayVideos[index];
                  final videoId = _extractVideoId(videoUrl);
                  final thumbnailUrl = 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
                  final title = 'ক্লাস ${_getBengaliNumber(index + 1)}';

                  return Card(
                    elevation: 6,
                    shadowColor: Colors.grey.withOpacity(0.5),
                    margin: const EdgeInsets.only(bottom: 20.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.grey[300]!, width: 2),
                    ),
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        // Open in YouTube app directly
                        _launchYoutubeUrl(videoUrl);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.network(
                                thumbnailUrl,
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 140,
                                    width: double.infinity,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.video_library, size: 50, color: Colors.grey),
                                  );
                                },
                              ),
                              Container(
                                height: 140,
                                width: double.infinity,
                                color: Colors.black.withOpacity(0.2), // Dark overlay
                              ),
                              const Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 60,
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.open_in_new, size: 20, color: AppColors.primaryColor),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
