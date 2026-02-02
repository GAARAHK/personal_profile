import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:file_selector/file_selector.dart'; // Replaced by cross-platform util
import 'package:personal_profile/theme/app_theme.dart';
import 'package:personal_profile/widgets/photo_frame.dart';
import 'package:personal_profile/utils/background_manager.dart';
import 'package:personal_profile/widgets/ancient_border.dart';
import 'package:personal_profile/widgets/particle_overlay.dart';
import 'package:personal_profile/widgets/carousel_flow.dart';
import 'package:cross_file/cross_file.dart';
import 'package:cross_file_image/cross_file_image.dart';
import 'package:personal_profile/utils/file_saver.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  XFile? _avatarImage;
  XFile? _customBgImage;
  final List<XFile> _galleryImages = [];
  final TextEditingController _nameController = TextEditingController(text: "你的名字");
  final TextEditingController _titleController = TextEditingController(text: "名片展示by洗九月");
  final TextEditingController _introController = TextEditingController(
      text: "这里可以写下你的故事...\n山高水长，江湖路远。");
  final ImagePicker _picker = ImagePicker();
  
  BackgroundStyle _currentBackground = BackgroundStyle.ricePaper;
  bool _useFadeEffect = true;
  ParticleType? _particleType = ParticleType.petal;

  final GlobalKey _globalKey = GlobalKey();

  Future<void> _captureAndSaveScreenshot() async {
    try {
      RenderRepaintBoundary? boundary = _globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      
      ui.Image image = await boundary.toImage(pixelRatio: 1.5);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      await saveFile('profile_gu_feng.png', pngBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('截图保存请求已发送')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('截图保存失败: $e')),
        );
      }
    }
  }

  Future<void> _pickAvatar() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarImage = pickedFile;
      });
    }
  }

  Future<void> _pickGalleryImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _galleryImages.addAll(pickedFiles);
      });
    }
  }

  Future<void> _pickBackgroundImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _customBgImage = pickedFile;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgConfig = BackgroundConfig.getConfig(_currentBackground);

    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "screenshot_btn",
            backgroundColor: bgConfig.themeColor,
            elevation: 4,
            tooltip: "截图保存",
            onPressed: _captureAndSaveScreenshot,
            child: const Icon(Icons.camera_alt, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "settings_btn",
            backgroundColor: bgConfig.themeColor,
            tooltip: "设置",
            elevation: 4,
            child: const Icon(Icons.palette, color: Colors.white),
            onPressed: () => _showSettingsDialog(context),
          ),
        ],
      ),
      body: RepaintBoundary(
        key: _globalKey,
        child: Stack(
        children: [
          // Dynamic Background (Gradient)
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(seconds: 1),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bgConfig.colors,
                ),
              ),
            ),
          ),
          
          // Custom Background Image Overlay
          if (_customBgImage != null)
             Positioned.fill(
               child: Opacity(
                 opacity: 0.3,
                 child: Image(image: XFileImage(_customBgImage!), fit: BoxFit.cover),
               ),
             ),
          
          SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch, // Ensure fill height
              children: [
                // Left Column: Avatar + Name + Intro
                SizedBox(
                  width: 380, // Increased width from 320 to 380
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleController,
                          style: AppTheme.themeData.textTheme.titleMedium?.copyWith(
                             color: bgConfig.themeColor.withValues(alpha: 0.8),
                             fontWeight: FontWeight.bold,
                             fontStyle: FontStyle.italic,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Avatar Name Plate
                        AncientBorder(
                           showCornerDecor: false,
                           borderColor: bgConfig.themeColor,
                           child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                              decoration: BoxDecoration(
                                 // Use adaptive surface color based on the customized background
                                 color: AppTheme.getAdaptiveSurface(bgConfig.colors.first),
                                 borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: _pickAvatar,
                                    child: Hero(
                                      tag: 'avatar',
                                      child: Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: bgConfig.themeColor, width: 3),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.inkBlack.withValues(alpha: 0.2),
                                              blurRadius: 12,
                                              offset: const Offset(2, 4),
                                            ),
                                          ],
                                          image: _avatarImage != null
                                              ? DecorationImage(
                                                  image: XFileImage(_avatarImage!),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        child: _avatarImage == null
                                            ? Icon(Icons.person, size: 40, color: bgConfig.themeColor)
                                            : null,
                                      ),
                                    ),
                                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center, // Center vertically
                                      children: [
                                        TextField(
                                          controller: _nameController,
                                          // Force single line as requested
                                          maxLines: 1,
                                          style: AppTheme.bodyTextStyle.copyWith(
                                            fontSize: 24, // Reduced font size to fit longer names
                                            fontWeight: FontWeight.bold,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            hintText: "姓名",
                                            isDense: true,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ).animate().slideX(begin: 0.2, end: 0, duration: 600.ms),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                           ),
                        ),
                        
                        // Vertical Space - Fixed distance
                        const SizedBox(height: 24), 

                        // Intro Text - Expanded to fill height
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                   Icon(Icons.history_edu, color: bgConfig.themeColor),
                                   const SizedBox(width: 8),
                                   Text("个人志", style: AppTheme.themeData.textTheme.titleMedium?.copyWith(
                                     color: bgConfig.themeColor,
                                   )),
                                ],
                              ).animate().fadeIn(delay: 200.ms),
                              const SizedBox(height: 8),
                              Expanded(
                                child: AncientBorder(
                                  showCornerDecor: true,
                                  borderColor: bgConfig.themeColor,
                                  child: Container(
                                     color: AppTheme.getAdaptiveSurface(bgConfig.colors.first),
                                     padding: const EdgeInsets.all(4),
                                     child: TextField(
                                       controller: _introController,
                                       maxLines: null,
                                       expands: true,
                                       textAlignVertical: TextAlignVertical.top,
                                       style: AppTheme.bodyTextStyle.copyWith(fontSize: 16, height: 1.6),
                                       decoration: const InputDecoration(
                                         border: InputBorder.none,
                                         hintText: "书写生平...",
                                         contentPadding: EdgeInsets.all(12),
                                       ),
                                     ),
                                  ),
                                ).animate(target: _useFadeEffect ? 1 : 0).fadeIn(delay: 400.ms).moveY(begin: 20, end: 0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Right Column: 3D Carousel
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 24, 24, 24),
                    child: ThreeDCarousel(
                      images: _galleryImages,
                      onAddImage: _pickGalleryImages,
                      themeColor: bgConfig.themeColor,
                    ).animate(target: _useFadeEffect ? 1 : 0).fadeIn(delay: 300.ms),
                  ),
                ),
              ],
            ),
          ),

          if (_particleType != null)
            Positioned.fill(
              child: IgnorePointer(
                ignoring: true,
                child: ParticleOverlay(type: _particleType!),
              ),
            ),
        ],
      ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    final bgConfig = BackgroundConfig.getConfig(_currentBackground);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bgConfig.colors.first.withValues(alpha: 0.95), // Adapt to theme
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: bgConfig.themeColor, width: 2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("背景风格", style: AppTheme.themeData.textTheme.titleMedium?.copyWith(color: bgConfig.themeColor)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                   // Settings Tile to pick Custom Image
                   Padding(
                     padding: const EdgeInsets.only(right: 10),
                     child: ActionChip(
                       avatar: const Icon(Icons.add_photo_alternate, size: 16),
                       label: const Text("自定义背景图"),
                       onPressed: () {
                          _pickBackgroundImage();
                          Navigator.pop(context);
                       },
                       backgroundColor: Colors.white,
                     ),
                   ),
                   ...BackgroundConfig.presets.map((config) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(config.name),
                        selected: _currentBackground == config.style,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _currentBackground = config.style;
                              // Optional: Reset custom image when picking a preset if desired?
                              // Or keep it as overlay. Let's keep it. User can clear it maybe?
                              // For simplicity, let's say selecting a preset keeps the hue but if they want to clear image...
                              // Ideally add a "Clear Image" button if image exists.
                            });
                            Navigator.pop(context);
                          }
                        },
                        selectedColor: config.themeColor.withValues(alpha: 0.2),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _currentBackground == config.style ? config.themeColor : AppTheme.inkBlack,
                        ),
                      ),
                    );
                  }),
                  if (_customBgImage != null)
                    Padding(
                     padding: const EdgeInsets.only(right: 10),
                     child: ActionChip(
                       avatar: const Icon(Icons.close, size: 16),
                       label: const Text("清除背景图"),
                       onPressed: () {
                          setState(() => _customBgImage = null);
                          Navigator.pop(context);
                       },
                       backgroundColor: Colors.white,
                     ),
                   ),
               ],
              ),
            ),
            const SizedBox(height: 20),
            Text("动画效果", style: AppTheme.themeData.textTheme.titleMedium?.copyWith(color: bgConfig.themeColor)),
            // Switch for Particles
            ListTile(
               contentPadding: EdgeInsets.zero,
               title: Text("启用粒子特效 (雪花/花瓣)", style: TextStyle(color: AppTheme.inkBlack)),
               trailing: DropdownButton<ParticleType>(
                 value: _particleType,
                 hint: const Text("无"),
                 dropdownColor: bgConfig.colors.first,
                 items: const [
                   DropdownMenuItem(value: null, child: Text("关闭")),
                   DropdownMenuItem(value: ParticleType.snow, child: Text("落雪")),
                   DropdownMenuItem(value: ParticleType.petal, child: Text("落花")),
                 ],
                 onChanged: (val) {
                   setState(() => _particleType = val);
                   Navigator.pop(context);
                 },
               ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("启用入场动画", style: TextStyle(color: AppTheme.inkBlack)),
                Switch(
                  value: _useFadeEffect,
                  activeThumbColor: bgConfig.themeColor,
                  onChanged: (value) {
                    setState(() => _useFadeEffect = value);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
