import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/post_model.dart';

class PostPreviewWidget extends StatelessWidget {
  final PostModel post;
  final double width;
  final double height;

  const PostPreviewWidget({
    Key? key,
    required this.post,
    this.width = 1080,
    this.height = 1350,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: Colors.grey[100]),
      child: Stack(
        children: [
          // Background image or default background
          Positioned.fill(
            child: post.backgroundImage != null
                ? Image.file(post.backgroundImage!, fit: BoxFit.cover)
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF8B0000),
                          const Color(0xFF8B0000).withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
          ),

          // Overlay for better text readability
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.25)),
          ),

          // Background pattern (similar to the government report design)
          Positioned.fill(
            child: CustomPaint(painter: BackgroundPatternPainter()),
          ),

          // Main content with proper spacing
          Positioned(
            top: 30,
            left: 25,
            right: 25,
            bottom: 30,
            child: Column(
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 20),

                // Title
                _buildTitle(),
                const SizedBox(height: 15),

                // Description
                _buildDescription(),

                // Images (if any)
                if (post.images.isNotEmpty) ...[
                  const SizedBox(height: 15),
                  Expanded(child: _buildImagesGrid()),
                ] else ...[
                  const Spacer(),
                ],

                const SizedBox(height: 15),

                // Footer
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            post.organization,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF8B0000),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'LAPORAN KEGIATAN',
            style: GoogleFonts.poppins(
              fontSize: 9.8,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          if (post.date.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              post.date,
              style: GoogleFonts.poppins(fontSize: 8.4, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        post.title,
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF8B0000),
          height: 1.2,
        ),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        post.description,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Colors.grey[800],
          height: 1.3,
        ),
        textAlign: TextAlign.justify,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildImagesGrid() {
    final imageCount = post.images.length;
    if (imageCount == 0) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: imageCount == 1
              ? 1
              : imageCount == 2
              ? 2
              : imageCount == 3
              ? 3
              : 2,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: imageCount == 1 ? 1.2 : 1.0,
        ),
        itemCount: imageCount > 6 ? 6 : imageCount,
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(post.images[index], fit: BoxFit.cover),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Website info
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.language, color: Colors.blue, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    post.website.isNotEmpty ? post.website : 'website.go.id',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // Location
          if (post.location.isNotEmpty) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.location_on, color: Colors.red, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      post.location,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw decorative lines
    for (int i = 0; i < 20; i++) {
      final y = (size.height / 20) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw diagonal pattern
    final diagonalPaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = -20; i < 40; i++) {
      final startX = i * 50.0;
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + size.height, size.height),
        diagonalPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
