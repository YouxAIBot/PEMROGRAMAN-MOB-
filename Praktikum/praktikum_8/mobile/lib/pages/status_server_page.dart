import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/health_service.dart';

class StatusServerPage extends StatefulWidget {
  const StatusServerPage({super.key});

  @override
  State<StatusServerPage> createState() => _StatusServerPageState();
}

class _StatusServerPageState extends State<StatusServerPage> {
  late Future<StatusServer> _future;

  @override
  void initState() {
    super.initState();
    _future = cekServer();
  }

  void _periksaLagi() {
    // Mengganti _future membuat FutureBuilder menunggu hasil baru.
    setState(() {
      _future = cekServer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Status Server')),
      body: FutureBuilder<StatusServer>(
        future: _future,
        builder: (context, snapshot) {
          // Cek connectionState, bukan hasData: saat "Periksa lagi",
          // snapshot masih menyimpan data lama sampai future baru selesai.
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final terhubung = snapshot.hasData;
          final warna = terhubung ? Colors.green : Colors.red;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Icon(
                terhubung ? Icons.cloud_done : Icons.cloud_off,
                size: 96,
                color: warna,
              ),
              const SizedBox(height: 12),
              Text(
                terhubung ? 'Server terhubung' : 'Server tidak dapat dihubungi',
                textAlign: TextAlign.center,
                style: tema.textTheme.headlineSmall?.copyWith(color: warna),
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.link),
                      title: Text('Alamat API'),
                      subtitle: Text(apiUrl),
                    ),
                    if (terhubung) ...[
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: const Text('Waktu server'),
                        subtitle: Text(snapshot.data!.waktuServer),
                      ),
                      ListTile(
                        leading: const Icon(Icons.speed),
                        title: const Text('Latensi'),
                        subtitle: Text(
                          '${snapshot.data!.latensi.inMilliseconds} ms',
                        ),
                      ),
                    ] else
                      ListTile(
                        leading: const Icon(Icons.error_outline),
                        title: const Text('Galat'),
                        subtitle: Text('${snapshot.error}'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _periksaLagi,
                icon: const Icon(Icons.refresh),
                label: const Text('Periksa lagi'),
              ),
            ],
          );
        },
      ),
    );
  }
}