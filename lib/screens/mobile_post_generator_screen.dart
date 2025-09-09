import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../widgets/post_editor_widget.dart';
import '../widgets/post_preview_widget.dart';
import '../utils/image_utils.dart';

class MobilePostGeneratorScreen extends StatefulWidget {
  const MobilePostGeneratorScreen({Key? key}) : super(key: key);

  @override
  State<MobilePostGeneratorScreen> createState() =>
      _MobilePostGeneratorScreenState();
}

class _MobilePostGeneratorScreenState extends State<MobilePostGeneratorScreen>
    with SingleTickerProviderStateMixin {
  PostModel _currentPost = PostModel(
    organization: 'Dinas Pertanian Kab. Garut',
    title: 'KUNJUNGAN KEPALA BPPSDMP KEMENTAN RI',
    description:
        'Kepala BPPSDMP Kementan RI Kunjungi Gudang Pupuk Lini III Garut. '
        'Dorong Penguatan Sektor Pertanian Melalui Diskusi dengan Petani.',
    location: 'Banyuresmi, Garut',
    date: '7/9/2025',
    website: 'disperta.garutkab.go.id',
  );

  late TabController _tabController;
  final GlobalKey _previewKey = GlobalKey();
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post IG Generator'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.edit), text: 'Editor'),
            Tab(icon: Icon(Icons.preview), text: 'Preview'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _resetPost,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Editor Tab
          PostEditorWidget(
            post: _currentPost,
            onPostChanged: (post) {
              setState(() {
                _currentPost = post;
              });
            },
          ),

          // Preview Tab
          SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: RepaintBoundary(
                    key: _previewKey,
                    child: PostPreviewWidget(
                      post: _currentPost,
                      width: 1080,
                      height: 1350,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateImage,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Icon(Icons.download),
                      label: Text(
                        _isGenerating ? 'Menyimpan...' : 'Simpan ke Galeri',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _tabController.animateTo(_tabController.index == 0 ? 1 : 0);
        },
        child: Icon(_tabController.index == 0 ? Icons.preview : Icons.edit),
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
        date:
            '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
        website: 'disperta.garutkab.go.id',
      );
    });
  }

  void _generateImage() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      // Switch to preview tab if not already there
      if (_tabController.index != 1) {
        _tabController.animateTo(1);
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Ensure the widget is fully rendered
      await Future.delayed(const Duration(milliseconds: 300));

      print('Starting image capture...');
      final imageFile = await ImageUtils.captureFromBoundary(_previewKey);

      if (imageFile != null) {
        print('Image captured successfully');
        final saved = await ImageUtils.saveImageToGallery(imageFile);

        if (saved) {
          _showSuccessDialog(
            'Gambar berhasil disimpan!\nLokasi: ${imageFile.path}',
          );
        } else {
          _showErrorDialog('Gagal menyimpan gambar ke galeri.');
        }
      } else {
        _showErrorDialog(
          'Gagal mengambil screenshot. Pastikan preview sudah ditampilkan.',
        );
      }
    } catch (e) {
      print('Error in _generateImage: $e');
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
