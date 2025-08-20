import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnalysisDetailScreen extends StatelessWidget {
  final Map<String, dynamic> analysis;
  const AnalysisDetailScreen({super.key, required this.analysis});

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date).toLocal();
      return DateFormat('d MMMM yyyy, HH:mm', 'tr_TR').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  Map<String, dynamic>? _findImageByType(
    List<Map<String, dynamic>> images,
    String profileType,
  ) {
    for (final image in images) {
      if (image['profile_type'] == profileType) {
        return image;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> images =
        (analysis['images'] as List?)?.whereType<Map<String, dynamic>>().toList() ??
            <Map<String, dynamic>>[];
    final String analysisText =
        analysis['analysis_text'] ?? 'Analiz metni bulunamadı.';

    final Map<String, dynamic>? frontImage =
        _findImageByType(images, 'front');
    final Map<String, dynamic>? sideImage =
        _findImageByType(images, 'side');

    final String? frontUrl = frontImage != null ? frontImage['image_url'] : null;
    final String? sideUrl = sideImage != null ? sideImage['image_url'] : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Analiz Detayı #${analysis['id']}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Analiz Tarihi: ${_formatDate(analysis['created_at'])}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            const Text(
              'Kullanılan Fotoğraflar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (frontImage == null && sideImage == null)
              const Text('Bu analiz için kaydedilmiş fotoğraf bulunamadı.')
            else
              Row(
                children: [
                  if (frontUrl != null)
                    Expanded(child: _buildPhotoCard(context, frontUrl)),
                  if (frontUrl != null && sideUrl != null)
                    const SizedBox(width: 16),
                  if (sideUrl != null)
                    Expanded(child: _buildPhotoCard(context, sideUrl)),
                ],
              ),
            const SizedBox(height: 24),
            const Text(
              'Yapay Zeka Analiz Sonucu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                analysisText,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              color: Colors.amber.shade100.withAlpha(128),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.amber.shade200)),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Bu analizler yalnızca eğlence ve kişisel gelişim amaçlıdır. Sonuçlar bilimsel kesinlik taşımaz ve profesyonel bir değerlendirme olarak kabul edilmemelidir.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        height: 180,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: 180,
            color: Colors.grey[200],
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          height: 180,
          color: Colors.grey[200],
          child: const Icon(Icons.error, color: Colors.red),
        ),
      ),
    );
  }
}