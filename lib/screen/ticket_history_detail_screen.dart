import 'package:flutter/material.dart';
import '../services/currency_rates.dart';
import '../services/tmdb_service.dart';

class TicketHistoryDetailScreen extends StatefulWidget {
  final Map<String, dynamic> booking;
  final int userId;

  const TicketHistoryDetailScreen({
    Key? key,
    required this.booking,
    required this.userId,
  }) : super(key: key);

  @override
  State<TicketHistoryDetailScreen> createState() => _TicketHistoryDetailScreenState();
}

class _TicketHistoryDetailScreenState extends State<TicketHistoryDetailScreen> {
  final TMDBService _tmdb = TMDBService();
  String? _posterUrl;
  bool _loadingPoster = true;

  @override
  void initState() {
    super.initState();
    _loadPoster();
  }

  Future<void> _loadPoster() async {
    final title = widget.booking['movie_title']?.toString() ?? '';
    if (title.isEmpty) {
      setState(() {
        _loadingPoster = false;
      });
      return;
    }

    final url = await _tmdb.getPosterUrlByTitle(title);
    if (!mounted) return;
    setState(() {
      _posterUrl = url;
      _loadingPoster = false;
    });
  }

  String _withThousands(String s) {
    if (!s.contains('.')) {
      final regex = RegExp(r'\B(?=(\d{3})+(?!\d))');
      return s.replaceAllMapped(regex, (m) => ',');
    }
    final parts = s.split('.');
    final regex = RegExp(r'\B(?=(\d{3})+(?!\d))');
    final intPart = parts[0].replaceAllMapped(regex, (m) => ',');
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }

  String _formatCurrency(num amount, String? currency) {
    switch ((currency ?? 'IDR').toUpperCase()) {
      case 'USD':
        return '\$' + _withThousands(amount.toStringAsFixed(2));
      case 'EUR':
        return '€' + _withThousands(amount.toStringAsFixed(2));
      case 'CNY':
        return '¥' + _withThousands(amount.toStringAsFixed(2));
      default:
        return 'Rp ' + _withThousands(amount.toStringAsFixed(0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final currency = (booking['currency'] as String?)?.toUpperCase() ?? 'IDR';
    final baseIdr = (booking['total_price'] ?? 0) as num;
    final displayAmount = CurrencyRates.fromIdr(baseIdr.toDouble(), currency);

    return Scaffold(
      backgroundColor: const Color(0xFF171625),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171625),
        title: const Text('Detail Riwayat Tiket', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF2C2939),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image / Poster
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 200,
                    child: _loadingPoster
                        ? Container(
                            color: const Color(0xFF1F1B2A),
                            child: const Center(child: CircularProgressIndicator()),
                          )
                        : (_posterUrl != null
                            ? Image.network(
                                _posterUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  color: const Color(0xFF1F1B2A),
                                  child: const Center(
                                    child: Icon(Icons.broken_image, size: 64, color: Colors.white24),
                                  ),
                                ),
                              )
                            : Container(
                                color: const Color(0xFF1F1B2A),
                                child: const Center(
                                  child: Icon(Icons.local_movies, size: 64, color: Colors.white24),
                                ),
                              )),
                  ),
                ),

                const SizedBox(height: 16),

                // Title and code row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        booking['movie_title'] ?? '-',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        booking['booking_code'] ?? '-',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Single grouped details
                Divider(color: Colors.white24),
                const SizedBox(height: 8),

                _buildRow(Icons.theaters, 'Bioskop', booking['cinema'] ?? '-'),
                const SizedBox(height: 8),
                _buildRow(Icons.schedule, 'Tanggal & Waktu', booking['date_time'] ?? '-'),
                const SizedBox(height: 8),
                _buildRow(Icons.event_seat, 'Kursi', booking['seats'] ?? '-'),
                const SizedBox(height: 8),
                _buildRow(Icons.confirmation_number_outlined, 'Jumlah Tiket', '${booking['number_of_tickets'] ?? '1'} tiket'),

                const SizedBox(height: 12),
                Divider(color: Colors.white24),
                const SizedBox(height: 12),

                // Price and payment status side by side
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                          _formatCurrency(displayAmount, currency),
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Status', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 6),
                        Text(
                          booking['payment_status'] ?? 'Berhasil',
                          style: TextStyle(
                            color: booking['payment_status']?.toString().toLowerCase() == 'gagal' ? Colors.redAccent : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /* // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA35C7A),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Kembali', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ), */
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFA35C7A), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
