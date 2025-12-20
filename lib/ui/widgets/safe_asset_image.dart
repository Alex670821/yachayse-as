import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Paleta moderna usada en el resto de la app
const Color primaryIndigo = Color(0xFF4B3FE4);
const Color accentLavender = Color(0xFFD6B4FC);
const Color background = Color(0xFFF8F9FE);

class SafeAssetImage extends StatelessWidget {
  final String assetPath;
  final String fallbackAssetPath;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget? errorWidget;

  const SafeAssetImage({
    Key? key,
    required this.assetPath,
    this.fallbackAssetPath = 'assets/images/sin_senal.png',
    this.width,
    this.height,
    this.fit,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _assetExists(assetPath),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            width: width,
            height: height,
            child: Center(
              child: CircularProgressIndicator(
                color: accentLavender,
                strokeWidth: 3.5,
                backgroundColor: primaryIndigo.withOpacity(0.13),
              ),
            ),
          );
        }

        final bool assetExists = snapshot.data ?? false;
        final String imageToUse = assetExists ? assetPath : fallbackAssetPath;

        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: accentLavender.withOpacity(0.16),
                blurRadius: 16,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              imageToUse,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (context, error, stackTrace) {
                print('Error loading image: $imageToUse - $error');
                return errorWidget ??
                    Container(
                      width: width,
                      height: height,
                      decoration: BoxDecoration(
                        color: accentLavender.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.image_not_supported,
                        color: primaryIndigo.withOpacity(0.7),
                        size: 38,
                      ),
                    );
              },
            ),
          ),
        );
      },
    );
  }

  Future<bool> _assetExists(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      print('Asset not found: $assetPath - $e');
      return false;
    }
  }
}
