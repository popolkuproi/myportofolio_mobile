import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(education.institution)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (education.id != null) Text('ID: ${education.id}'),
        Text(
          education.institution,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text('Jenjang: ${education.degree}'),
        const SizedBox(height: 12),
        Text('Deskripsi: ${education.description}'),
        const SizedBox(height: 12),
        Text('Tahun mulai: ${education.startYear}'),
        const SizedBox(height: 12),
        Text(
          'Tahun selesai: ${education.endYear?.toString() ?? 'Masih berlangsung'}',
        ),
        const SizedBox(height: 12),
        Text('Tautan institusi: ${education.institutionUrl}'),
        const SizedBox(height: 12),
        Text('Jumlah bintang: ${education.starCount}'),
        const SizedBox(height: 12),
        Text('Saya memberi bintang: ${education.isStarred ? 'Ya' : 'Tidak'}'),
      ],
    ),
  );
}
