import 'dart:io';

class PostModel {
  String title;
  String description;
  String location;
  String date;
  String organization;
  List<File> images;
  File? backgroundImage;
  List<String> socialMedia;
  String website;

  PostModel({
    this.title = '',
    this.description = '',
    this.location = '',
    this.date = '',
    this.organization = '',
    this.images = const [],
    this.backgroundImage,
    this.socialMedia = const [],
    this.website = '',
  });

  PostModel copyWith({
    String? title,
    String? description,
    String? location,
    String? date,
    String? organization,
    List<File>? images,
    File? backgroundImage,
    List<String>? socialMedia,
    String? website,
  }) {
    return PostModel(
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      date: date ?? this.date,
      organization: organization ?? this.organization,
      images: images ?? this.images,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      socialMedia: socialMedia ?? this.socialMedia,
      website: website ?? this.website,
    );
  }
}
