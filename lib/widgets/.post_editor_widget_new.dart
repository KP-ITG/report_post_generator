import 'dart:io';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../utils/image_utils.dart';

class PostEditorWidget extends StatefulWidget {
  final PostModel post;
  final Function(PostModel) onPostChanged;

  const PostEditorWidget({
    Key? key,
    required this.post,
    required this.onPostChanged,
  }) : super(key: key);

  @override
  State<PostEditorWidget> createState() => _PostEditorWidgetState();
}

class _PostEditorWidgetState extends State<PostEditorWidget> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  late TextEditingController _organizationController;
  late TextEditingController _websiteController;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post.title);
    _descriptionController = TextEditingController(
      text: widget.post.description,
    );
    _locationController = TextEditingController(text: widget.post.location);
    _organizationController = TextEditingController(
      text: widget.post.organization,
    );
    _websiteController = TextEditingController(text: widget.post.website);

    if (widget.post.date.isNotEmpty) {
      try {
        // Assuming date format is DD/MM/YYYY
        final parts = widget.post.date.split('/');
        if (parts.length == 3) {
          _selectedDate = DateTime(
            int.parse(parts[2]), // year
            int.parse(parts[1]), // month
            int.parse(parts[0]), // day
          );
        }
      } catch (e) {
        _selectedDate = DateTime.now();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _organizationController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _updatePost() {
    final updatedPost = widget.post.copyWith(
      title: _titleController.text,
      description: _descriptionController.text,
      location: _locationController.text,
      organization: _organizationController.text,
      website: _websiteController.text,
      date: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
    );
    widget.onPostChanged(updatedPost);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Informasi Organisasi'),
          _buildTextField(
            controller: _organizationController,
            label: 'Nama Organisasi',
            hint: 'Contoh: Dinas Pertanian Kab. Garut',
            onChanged: (value) => _updatePost(),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _websiteController,
            label: 'Website',
            hint: 'Contoh: disperta.garutkab.go.id',
            onChanged: (value) => _updatePost(),
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('Detail Kegiatan'),
          _buildTextField(
            controller: _titleController,
            label: 'Judul Kegiatan',
            hint: 'Masukkan judul kegiatan',
            maxLines: 2,
            onChanged: (value) => _updatePost(),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _descriptionController,
            label: 'Deskripsi',
            hint: 'Deskripsikan kegiatan secara detail',
            maxLines: 4,
            onChanged: (value) => _updatePost(),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _locationController,
            label: 'Lokasi',
            hint: 'Contoh: Banyuresmi, Garut',
            onChanged: (value) => _updatePost(),
          ),

          const SizedBox(height: 12),
          _buildDatePicker(),

          const SizedBox(height: 24),
          _buildSectionTitle('Gambar'),
          _buildImageSection(),

          const SizedBox(height: 24),
          _buildSectionTitle('Background'),
          _buildBackgroundSection(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onChanged: onChanged,
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      title: const Text('Tanggal Kegiatan'),
      subtitle: Text(
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
        style: const TextStyle(fontSize: 16),
      ),
      trailing: const Icon(Icons.calendar_today),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (date != null) {
          setState(() {
            _selectedDate = date;
          });
          _updatePost();
        }
      },
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('Tambah Gambar'),
            ),
            const SizedBox(width: 12),
            if (widget.post.images.isNotEmpty)
              ElevatedButton.icon(
                onPressed: _clearImages,
                icon: const Icon(Icons.clear),
                label: const Text('Hapus Semua'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.post.images.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.post.images.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          widget.post.images[index],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildBackgroundSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: _pickBackgroundImage,
              icon: const Icon(Icons.image),
              label: const Text('Pilih Background'),
            ),
            const SizedBox(width: 12),
            if (widget.post.backgroundImage != null)
              ElevatedButton.icon(
                onPressed: _clearBackgroundImage,
                icon: const Icon(Icons.clear),
                label: const Text('Hapus'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.post.backgroundImage != null)
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                widget.post.backgroundImage!,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }

  void _pickImages() async {
    final images = await ImageUtils.pickMultipleImages();
    if (images.isNotEmpty) {
      final updatedPost = widget.post.copyWith(
        images: [...widget.post.images, ...images],
      );
      widget.onPostChanged(updatedPost);
    }
  }

  void _removeImage(int index) {
    final images = List<File>.from(widget.post.images);
    images.removeAt(index);
    final updatedPost = widget.post.copyWith(images: images);
    widget.onPostChanged(updatedPost);
  }

  void _clearImages() {
    final updatedPost = widget.post.copyWith(images: []);
    widget.onPostChanged(updatedPost);
  }

  void _pickBackgroundImage() async {
    final image = await ImageUtils.pickImageFromGallery();
    if (image != null) {
      final updatedPost = widget.post.copyWith(backgroundImage: image);
      widget.onPostChanged(updatedPost);
    }
  }

  void _clearBackgroundImage() {
    final updatedPost = widget.post.copyWith(backgroundImage: null);
    widget.onPostChanged(updatedPost);
  }
}
