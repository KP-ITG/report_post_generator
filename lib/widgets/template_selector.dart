import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TemplateSelector extends StatelessWidget {
  final Function(Color, String) onTemplateSelected;

  const TemplateSelector({Key? key, required this.onTemplateSelected})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Template Background',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildTemplateItem(
                  'Merah Klasik',
                  const Color(0xFF8B0000),
                  'classic',
                ),
                _buildTemplateItem(
                  'Biru Pemerintah',
                  const Color(0xFF1E40AF),
                  'government',
                ),
                _buildTemplateItem(
                  'Hijau Pertanian',
                  const Color(0xFF15803D),
                  'agriculture',
                ),
                _buildTemplateItem(
                  'Ungu Modern',
                  const Color(0xFF7C3AED),
                  'modern',
                ),
                _buildTemplateItem(
                  'Orange Energik',
                  const Color(0xFFEA580C),
                  'energetic',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateItem(String name, Color color, String style) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => onTemplateSelected(color, style),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 50,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.palette, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 4),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
