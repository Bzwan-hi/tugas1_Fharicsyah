    import 'package:flutter/material.dart';
    import 'package:cached_network_image/cached_network_image.dart';
    import 'layar_detail.dart';
    
    // Halaman Galeri Foto
    class LayarGaleri extends StatefulWidget {
      final void Function(bool) onToggleTheme;
    
      const LayarGaleri({super.key, required this.onToggleTheme});
    
      @override
      State<LayarGaleri> createState() => _LayarGaleriState();
    }
    
    class _LayarGaleriState extends State<LayarGaleri> {
      // Daftar foto "Hari Ini" (minimal 6)
      List<String> daftarUrlHariIni = [
        'https://picsum.photos/300/300?random=1',
        'https://picsum.photos/300/300?random=2',
        'https://picsum.photos/300/300?random=3',
        'https://picsum.photos/300/300?random=4',
        'https://picsum.photos/300/300?random=5',
        'https://picsum.photos/300/300?random=6',
      ];
    
      // Daftar foto "Kemarin"
      List<String> daftarUrlKemarin = [
        'https://picsum.photos/300/300?random=7',
        'https://picsum.photos/300/300?random=8',
        'https://picsum.photos/300/300?random=9',
        'https://picsum.photos/300/300?random=10',
      ];
    
      final TextEditingController controllerUrl = TextEditingController();
      bool _isDarkMode = false;
    
      Future<void> _refreshData() async {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      }
    
      // Validasi URL sederhana: cek skema http/https dan format dasar
      bool _isValidUrl(String url) {
        final uri = Uri.tryParse(url);
        return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
      }
    
      // Tampilkan dialog input URL dan validasi sebelum menambahkan
      void _tambahFoto() async {
        String? urlBaru = await showDialog<String>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Tambah Foto Baru'),
              content: TextField(
                controller: controllerUrl,
                decoration: const InputDecoration(
                  hintText: 'Masukkan URL gambar (http/https)',
                ),
                keyboardType: TextInputType.url,
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    controllerUrl.clear();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () {
                    final txt = controllerUrl.text.trim();
                    if (txt.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('URL tidak boleh kosong.')),
                      );
                      return;
                    }
                    if (!_isValidUrl(txt)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Format URL tidak valid. Gunakan http/https.')),
                      );
                      return;
                    }
                    Navigator.of(context).pop(txt);
                  },
                  child: const Text('Tambah'),
                ),
              ],
            );
          },
        );
    
        if (urlBaru != null) {
          setState(() {
            daftarUrlHariIni.add(urlBaru);
          });
        }
    
        controllerUrl.clear();
      }
    
      // Hapus foto dari kedua daftar berdasarkan URL
      void _hapusFoto(String url) {
        setState(() {
          daftarUrlHariIni.remove(url);
          daftarUrlKemarin.remove(url);
        });
      }
    
      // Error widget interaktif: tunjukkan dialog detail error dan opsi
      Widget _buildErrorWidget(String url, Object? error) {
        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Gagal memuat gambar'),
                content: Text(
                  'Tidak dapat memuat gambar.\nAlasan: ${error ?? 'Tidak diketahui'}',
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // tutup dialog
                      // Hapus gambar yang bermasalah
                      _hapusFoto(url);
                    },
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            );
          },
          child: const Center(
            child: Icon(Icons.error, size: 36, color: Colors.red),
          ),
        );
      }
    
      // Membangun grid responsif; gunakan GridView.builder
      Widget _buildGrid(List<String> daftar, String labelTanggal) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // Hitung crossAxisCount berdasarkan lebar layar agar responsif
            final width = constraints.maxWidth;
            int crossAxisCount = (width / 160).floor().clamp(2, 6);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8.0,
                mainAxisSpacing: 8.0,
                childAspectRatio: 0.9,
              ),
              itemCount: daftar.length,
              itemBuilder: (context, index) {
                final url = daftar[index];
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final hasil = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LayarDetail(urlGambar: url),
                                ),
                              );
                              if (hasil != null && hasil is String) {
                                _hapusFoto(hasil);
                              }
                            },
                            child: CachedNetworkImage(
                              imageUrl: url,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                              // errorWidget sekarang interaktif (bisa diklik)
                              errorWidget: (context, url, error) =>
                                  _buildErrorWidget(url, error),
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          color: Colors.black.withOpacity(0.6),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            labelTanggal,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      }
    
      @override
      void dispose() {
        controllerUrl.dispose();
        super.dispose();
      }
    
      @override
      Widget build(BuildContext context) {
        final String tanggalHariIni =
            "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}";
        final DateTime kemarin = DateTime.now().subtract(const Duration(days: 1));
        final String tanggalKemarin =
            "${kemarin.day}-${kemarin.month}-${kemarin.year}";
    
        // Sinkronisasi awal switch tema dengan theme root
        _isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: Theme.of(context).brightness == Brightness.dark
                          ? [Colors.grey[900]!, Colors.black]
                          : const [Color(0xFF3DD5BA), Color(0xFF203A43)],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Galeri Foto",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.light_mode, color: Colors.white),
                          Switch(
                            value: _isDarkMode,
                            onChanged: (val) {
                              setState(() => _isDarkMode = val);
                              widget.onToggleTheme(val);
                            },
                          ),
                          const Icon(Icons.dark_mode, color: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text(
                              "Hari Ini",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          _buildGrid(daftarUrlHariIni, tanggalHariIni),
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text(
                              "Kemarin",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          _buildGrid(daftarUrlKemarin, tanggalKemarin),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _tambahFoto,
            tooltip: 'Tambah Foto',
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      }
    }
