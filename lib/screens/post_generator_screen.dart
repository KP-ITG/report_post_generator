import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/post_model.dart';
import '../widgets/post_editor_widget.dart';
import '../widgets/post_preview_widget.dart';
import '../utils/image_utils.dart';

class PostGeneratorScreen extends StatefulWidget {
  const PostGeneratorScreen({Key? key}) : super(key: key);

  @override
  State<PostGeneratorScreen> createState() => _PostGeneratorScreenState();
}

class _PostGeneratorScreenState extends State<PostGeneratorScreen> {
  PostModel _currentPost = PostModel(
    organization: 'Dinas Pertanian Kab. Garut',
    title: 'KUNJUNGAN KEPALA BPPSDMP KEMENTAN RI',
    description: 'Kepala BPPSDMP Kementan RI Kunjungi Gudang Pupuk Lini III Garut. '
        'Dorong Penguatan Sektor Pertanian Melalui Diskusi dengan Petani.',
    location: 'Banyuresmi, Garut',
    date: '7/9/2025',
    website: 'disperta.garutkab.go.id',
  );

  final GlobalKey _previewKey = GlobalKey();
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    // Mobile layout - single column
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post IG Generator'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _resetPost,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Preview Section
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Preview Postingan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: RepaintBoundary(
                      key: _previewKey,
                      child: PostPreviewWidget(
                        post: _currentPost,
                        width: MediaQuery.of(context).size.width - 60,
                        height: (MediaQuery.of(context).size.width - 60) * 1.25, // 1080:1350 ratio
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateImage,
                      icon: _isGenerating 
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download),
                      label: Text(_isGenerating ? 'Menyimpan...' : 'Simpan Gambar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Divider
            Container(
              height: 8,
              color: Colors.grey[100],
            ),
            
            // Editor Section
            PostEditorWidget(
              post: _currentPost,
              onPostChanged: (post) {
                setState(() {
                  _currentPost = post;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _resetPost() {
    setState(() {
      _currentPost = PostModel(
        organization: 'Dinas Pertanian Kab. Garut',
        title: '',
        description: '',
        location: '',
        date: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
        website: 'disperta.garutkab.go.id',
      );
    });
  }

  void _generateImage() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final imageFile = await ImageUtils.captureFromBoundary(_previewKey);
      
      if (imageFile != null) {
        final saved = await ImageUtils.saveImageToGallery(imageFile);
        
        if (saved) {
          _showSuccessDialog('Gambar berhasil disimpan ke galeri!');
        } else {
          _showErrorDialog('Gagal menyimpan gambar ke galeri.');
        }
      } else {
        _showErrorDialog('Gagal mengambil screenshot.');
      }
    } catch (e) {
      _showErrorDialog('Terjadi kesalahan: $e');
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Berhasil'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
