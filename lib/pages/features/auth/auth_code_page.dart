import 'package:flutter/material.dart';
import 'package:flutter_libsuperqi/hylid_bridge.dart';

class AuthCodePage extends StatefulWidget {
  const AuthCodePage({super.key});

  @override
  State<AuthCodePage> createState() => _AuthCodePageState();
}

class _AuthCodePageState extends State<AuthCodePage> {
  String authCode = '';
  List<String> logs = [];

  void _log(String message) {
    setState(() {
      logs.add(message);
    });
    print(message);
  }

  void _getAuthCode() {
    _log('=================================================================');
    _log('[Flutter] Requesting auth code from wallet...');
    _log('=================================================================');

    try {
      getAuthCode(
        scopes: ['auth_base', 'USER_ID'],
        success: (res) {
          _log('[Flutter] SUCCESS: Auth code retrieved');
          final code = res.authCode?.toDart ?? '';
          _log('[Flutter] Auth code: $code');

          setState(() {
            authCode = code;
          });

          _log('[Flutter] Auth code saved to state');
          _log('=================================================================\n');

          if (mounted) {
            _showDialog('Auth Success', 'Authorization code retrieved!\n\nCode: $code');
          }
        },
        fail: () {
          _log('[Flutter] ERROR: Auth code retrieval failed');
          _log('=================================================================\n');

          if (mounted) {
            _showDialog('Auth Failed', 'Failed to retrieve authorization code.');
          }
        },
      );
    } catch (e, stackTrace) {
      _log('[Flutter] ERROR: Exception during getAuthCode');
      _log('[Flutter] Error: $e');
      _log('[Flutter] Stack trace: $stackTrace');
      _log('=================================================================\n');

      if (mounted) {
        _showDialog('Error', 'Failed to call getAuthCode:\n$e');
      }
    }
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: const Text('Get Auth Code'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onPressed: _getAuthCode,
                  child: const Text('Get Auth Code'),
                ),
              ],
            ),
          ),

          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      logs[index],
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
