import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';

class SmartExerciseImage extends StatefulWidget {
  final String imageName;
  final BoxFit fit;

  const SmartExerciseImage({super.key, required this.imageName, this.fit = BoxFit.contain});

  @override
  State<SmartExerciseImage> createState() => _SmartExerciseImageState();
}

class _SmartExerciseImageState extends State<SmartExerciseImage> {
  File? imageFile;
  bool isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkLocalImage();
  }

  @override
  void didUpdateWidget(SmartExerciseImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageName != widget.imageName) {
      _checkLocalImage();
    }
  }

  Future<void> _checkLocalImage() async {
    final docDir = await getApplicationDocumentsDirectory();
    final file = File('${docDir.path}/exercise_images/${widget.imageName}');

    if (await file.exists() && mounted) {
      setState(() {
        imageFile = file;
        isChecking = false;
      });
    } else if (mounted) {
      setState(() {
        imageFile = null;
        isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isChecking) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
    }

    if (imageFile != null) {
      return Image.file(imageFile!, fit: widget.fit);
    } else {
      final url = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/${widget.imageName}';
      return CachedNetworkImage(
        imageUrl: url,
        fit: widget.fit,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
        errorWidget: (context, url, error) => const Icon(Icons.fitness_center, color: AppColors.textSecondary),
      );
    }
  }
}