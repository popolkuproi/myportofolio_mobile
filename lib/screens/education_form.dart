import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();
  final _institutionUrlController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _descriptionController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    _institutionUrlController.dispose();
    super.dispose();
  }

  String? _validateYear(String? value, {int? minYear}) {
    final year = int.tryParse(value?.trim() ?? '');
    final currentYear = DateTime.now().year;
    if (year == null ||
        year < 1950 ||
        (minYear == null && year > currentYear)) {
      return 'Masukkan tahun mulai antara 1950 dan $currentYear.';
    }
    if (minYear != null && year < minYear) {
      return 'Tahun selesai tidak boleh sebelum tahun mulai.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context) || !mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isSubmitting = true);
    try {
      final created = await context.read<ApiClient>().createEducation(
        Education(
          institution: _institutionController.text.trim(),
          degree: _degreeController.text.trim(),
          description: _descriptionController.text.trim(),
          startYear: int.parse(_startYearController.text.trim()),
          endYear: _endYearController.text.trim().isEmpty
              ? null
              : int.parse(_endYearController.text.trim()),
          institutionUrl: _institutionUrlController.text.trim(),
        ),
        token: token,
      );
      if (!mounted) return;
      final openList = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Edukasi berhasil ditambahkan!'),
          content: Text('${created.institution} tersimpan di server.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Lihat Daftar'),
            ),
          ],
        ),
      );
      if (openList == true && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(builder: (_) => const EducationListScreen()),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan edukasi (${error.statusCode}).'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat terhubung ke backend. Periksa URL dan CORS.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Institusi Pendidikan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama institusi tidak boleh kosong.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _degreeController,
                decoration: const InputDecoration(
                  labelText: 'Jenjang / Gelar Pendidikan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Jenjang atau gelar pendidikan tidak boleh kosong.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Pendidikan',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Deskripsi pendidikan tidak boleh kosong.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _startYearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tahun Mulai',
                  border: OutlineInputBorder(),
                ),
                validator: _validateYear,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _endYearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tahun Selesai (opsional)',
                  helperText: 'Kosongkan jika masih berlangsung.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  return _validateYear(
                    value,
                    minYear: int.tryParse(_startYearController.text.trim()),
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _institutionUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL Institusi (opsional)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final url = value?.trim() ?? '';
                  if (url.isEmpty) return null;
                  final uri = Uri.tryParse(url);
                  if (uri == null ||
                      !{'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
                      uri.host.isEmpty) {
                    return 'Masukkan URL dengan skema http atau https.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const CircularProgressIndicator()
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
