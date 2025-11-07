import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LayarDetail extends StatefulWidget {
  final String urlGambar;

  const LayarDetail({super.key, required this.urlGambar});

  @override
  State<LayarDetail> createState() => _LayarDetailState();
}

class _LayarDetailState extends State<LayarDetail> {
  String deskripsi = '';
  final TextEditingController controllerEdit = TextEditingController();

  @override
  void initState() {
    super.initState();
    deskripsi = _deskripsiOtomatis(widget.urlGambar);
  }

  @override
  Widget build(BuildContext context) {
    final String tanggalLengkap = _formatTanggalLengkap(widget.urlGambar);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Foto',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF45DED2), Color(0xFF203A43), Color(0xFF2C5364)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: widget.urlGambar,
                    fit: BoxFit.contain,
                    placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Gagal memuat gambar'),
                            content: Text('Alasan: ${error ?? 'Tidak diketahui'}'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Tutup'),
                              ),
                            ],
                          ),
                        );
                      },
                      child:
                      const Center(child: Icon(Icons.error, color: Colors.black, size: 48)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              deskripsi,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Divider(thickness: 1.2),
            Text(
              tanggalLengkap,
              style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    controllerEdit.text = deskripsi;
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Edit Teks Deskripsi'),
                        content: TextField(
                          controller: controllerEdit,
                          decoration: const InputDecoration(hintText: 'Masukkan teks baru'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                          TextButton(
                            onPressed: () {
                              setState(() => deskripsi = controllerEdit.text.trim());
                              Navigator.pop(context);
                            },
                            child: const Text('Simpan'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Teks'),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Hapus Foto?'),
                        content: const Text('Apakah Anda yakin ingin menghapus foto ini?\nFoto akan dihapus dari galeri.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pop(context, widget.urlGambar); // Kembalikan URL untuk dihapus
                            },
                            child: const Text('Hapus', style: TextStyle(color: Color(0xFFE53935))),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus Foto'),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pop(context),
        tooltip: 'Kembali',
        backgroundColor: const Color(0xFF2C5364), // Warna biru tua seperti tombol "+"
        child: const Icon(Icons.arrow_back, color: Colors.white), // Panah putih
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Sudut melengkung
        elevation: 4.0, // Bayangan halus
      ),
    );
  }

  String _deskripsiOtomatis(String url) {
    final id = _ambilIdGambar(url);
    switch (id) {
      case 3:
        return 'Selamat datang di dunia visual kami! Anda turut berkontribusi dalam menjadikan aplikasi ini lebih hidup.';
      default:
        return 'Terima kasih telah menggunakan aplikasi kami. Anda adalah bagian dari cerita di balik layar.';
    }
  }

  // ✅ Fungsi diperbaiki: Tanggal dinamis
  String _formatTanggalLengkap(String url) {
    final DateTime sekarang = DateTime.now();

    final List<String> namaHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final List<String> namaBulan = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];

    final String hari = namaHari[sekarang.weekday - 1]; // weekday mulai dari 1=Senin
    final String bulan = namaBulan[sekarang.month - 1];
    final String tanggal = sekarang.day.toString();
    final String tahun = sekarang.year.toString();

    return '$hari, $tanggal $bulan $tahun';
  }

  int _ambilIdGambar(String url) {
    final regex = RegExp(r'random=(\d+)');
    final match = regex.firstMatch(url);
    return match != null ? int.parse(match.group(1)!) : 0;
  }

  @override
  void dispose() {
    controllerEdit.dispose();
    super.dispose();
  }
}