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

  @override
  Widget build(BuildContext context) {
    // Sunucudan gelen 'photos' dizisini al, eğer yoksa boş bir liste kullan.
    final List<dynamic> photos = analysis['photos'] ?? [];
    final String analysisText = analysis['analysis_text'] ?? 'Analiz metni bulunamadı.';
    
    // Sunucunun 'front' ve 'side' olarak etiketlediği fotoğrafları bul.
    final frontPhoto = photos.firstWhere((p) => p['profile_type'] == 'front', orElse: () => null);
    final sidePhoto = photos.firstWhere((p) => p['profile_type'] == 'side', orElse: () => null);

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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),

            // --- KULLANILAN FOTOĞRAFLAR BÖLÜMÜ ---
            const Text(
              'Kullanılan Fotoğraflar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (frontPhoto == null && sidePhoto == null)
              const Text('Bu analiz için kaydedilmiş fotoğraf bulunamadı.')
            else
              Row(
                children: [
                  if (frontPhoto != null)
                    _buildPhotoCard(context, frontPhoto['photo_url']),
                  const SizedBox(width: 16),
                  if (sidePhoto != null)
                    _buildPhotoCard(context, sidePhoto['photo_url']),
                ],
              ),
            const SizedBox(height: 24),

            // --- YAPAY ZEKA ANALİZ SONUCU BÖLÜMÜ ---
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

            // --- SORUMLULUK REDDİ BÖLÜMÜ ---
            Card(
              elevation: 0,
              color: Colors.amber.shade100.withAlpha(128),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.amber.shade200)
              ),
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

  // Fotoğraf göstermek için yardımcı bir widget
  Widget _buildPhotoCard(BuildContext context, String imageUrl) {
    return Expanded(
      child: ClipRRect(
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
      ),
    );
  }
}