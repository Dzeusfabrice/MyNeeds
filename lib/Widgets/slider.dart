import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myneeds/AppTools/appColor.dart';

class ImageSlider extends StatefulWidget {
  const ImageSlider({Key? key}) : super(key: key);

  @override
  State<ImageSlider> createState() => _ImageSliderState();
}

class _ImageSliderState extends State<ImageSlider> {
  final List<Map<String, String>> slides = [
    {
      'image': 'assets/images/téléchargement4.jpeg',
      'title': 'Gérez vos finances simplement 💰',
      'subtitle': 'Visualisez vos revenus et dépenses en un coup d’œil.',
    },
    {
      'image':'assets/images/téléchargement1.jpeg',
      'title': 'Prévoyez vos Besoins 🎯',
      'subtitle': 'Créez un budget clair et atteignez vos priorités.',
    },
    {
      'image': 'assets/images/DGN.jpg',
      'title': 'Contrôlez vos dépenses 💳',
      'subtitle': 'Recevez des alertes avant de dépasser votre budget.',
    },
     {
      'image': 'assets/images/téléchargement1.jpeg',
      'title': 'Contrôlez ou va votre argent',
      'subtitle': 'Visualisez vos revenus et dépenses en un coup d’œil.',
    },
    {
      'image': 'assets/images/téléchargement2.jpeg',
      'title': 'Fixez vos objectifs 🎯',
      'subtitle': 'Créez un budget clair et atteignez vos priorités.',
    },
    {
      'image': 'assets/images/téléchargement3.jpeg',
      'title': 'Contrôlez vos dépenses 💳',
      'subtitle': 'Recevez des alertes avant de dépasser votre budget.',
    },
     {
      'image': 'assets/images/téléchargement4.jpeg',
      'title': 'Gérez vos finances simplement 💰',
      'subtitle': 'Visualisez vos revenus et dépenses en un coup d’œil.',
    },
    {
      'image': 'assets/images/téléchargement5.jpeg',
      'title': 'Fixez vos objectifs 🎯',
      'subtitle': 'Créez un budget clair et atteignez vos priorités.',
    },
    {
      'image': 'assets/images/téléchargement.jpeg',
      'title': 'Contrôlez vos dépenses 💳',
      'subtitle': 'Recevez des alertes avant de dépasser votre budget.',
    },
  ];

  late final PageController _pageController;
  int _current = 0;
  Timer? _autoPlay;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);

    // 🔄 Défilement automatique
    _autoPlay = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final next = (_current + 1) % slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // === SLIDER ===
        SizedBox(
          height: 170.h,
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, index) {
              final slide = slides[index];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 🖼️ Image
                      Image.asset(
                        slide['image']!,
                        fit: BoxFit.cover,
                      ),

                      // 🌈 Dégradé sombre pour lisibilité du texte
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),

                      // ✍️ Texte (titre + sous-titre)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slide['title']!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              slide['subtitle']!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13.sp,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // === INDICATEURS ===
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: slides.asMap().entries.map((entry) {
            final bool isActive = _current == entry.key;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: isActive ? 18 : 6,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primary
                    : Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
