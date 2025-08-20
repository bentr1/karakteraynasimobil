import 'package:flutter/material.dart';
import 'package:karakter_aynasi_mobil/services/api_service.dart';
import 'package:karakter_aynasi_mobil/screens/analysis_detail_screen.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<dynamic>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final future = _apiService.getAnalysisHistory();
    if (mounted) {
      setState(() {
        _historyFuture = future;
      });
    }
    // RefreshIndicator'ın doğru çalışması için Future'ı bekle
    await future; 
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date).toLocal();
      return DateFormat('d MMMM yyyy, HH:mm', 'tr_TR').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  // DÜZELTME: 'firstWhere' hatasını çözmek için
  // null-güvenliğine sahip bir yardımcı fonksiyon eklendi.
  Map<String, dynamic>? _findImageByType(
    List<dynamic> images,
    String profileType,
  ) {
    for (final image in images) {
      if (image is Map<String, dynamic> && image['profile_type'] == profileType) {
        return image;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: FutureBuilder<List<dynamic>>(
          future: _historyFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Geçmiş yüklenemedi: ${snapshot.error}'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => _loadHistory(),
                      child: const Text('Tekrar Dene'),
                    )
                  ],
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Henüz analiz geçmişiniz yok.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            } else {
              final analyses = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: analyses.length,
                itemBuilder: (context, index) {
                  final analysis = analyses[index];
                  final List<dynamic> images = analysis['images'] ?? [];
                  
                  final Map<String, dynamic>? frontImage = _findImageByType(images, 'front');
                  final String? imageUrl = frontImage != null ? frontImage['image_url'] : null;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: imageUrl != null
                            ? NetworkImage(imageUrl)
                            : null,
                        child: imageUrl == null ? const Icon(Icons.person) : null,
                      ),
                      title: Text('Analiz #${analysis['id']}'),
                      subtitle: Text(_formatDate(analysis['created_at'])),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AnalysisDetailScreen(analysis: analysis),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}