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

  void _loadHistory() {
    setState(() {
      _historyFuture = _apiService.getAnalysisHistory();
    });
  }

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Geçmişi'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              color: Theme.of(context).colorScheme.primary.withAlpha(13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Bu analizler, L.A. Vaught\'un fizyonomi teorilerine dayanmakta olup eğlence amaçlıdır. Sonuçlar bilimsel kesinlik taşımaz ve kişisel gelişim için bir rehber olarak değerlendirilmelidir.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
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
                          const Text('Geçmiş yüklenemedi.'),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _loadHistory,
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
                    return RefreshIndicator(
                      onRefresh: () async {
                        _loadHistory();
                      },
                      child: ListView.builder(
                        itemCount: analyses.length,
                        itemBuilder: (context, index) {
                          final analysis = analyses[index];
                          // DEĞİŞİKLİK: Sunucudan gelen anahtar 'photos' -> 'images' olarak güncellendi.
                          final frontImage = (analysis['images'] as List)
                              .firstWhere((p) => p['profile_type'] == 'front', orElse: () => null);

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6.0),
                            child: ListTile(
                              leading: CircleAvatar(
                                // DEĞİŞİKLİK: Sunucudan gelen anahtar 'photo_url' -> 'image_url' olarak güncellendi.
                                backgroundImage: frontImage != null
                                    ? NetworkImage(frontImage['image_url'])
                                    : null,
                                child: frontImage == null ? const Icon(Icons.person) : null,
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
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
