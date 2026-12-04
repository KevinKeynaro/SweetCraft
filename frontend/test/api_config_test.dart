import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/api.dart';

class _FakeEnvBundle extends CachingAssetBundle {
  _FakeEnvBundle(this._envContent);

  final String? _envContent;

  @override
  Future<ByteData> load(String key) {
    throw UnimplementedError();
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == '.env' && _envContent != null) return _envContent;
    throw Exception('Asset not found: $key');
  }
}

class _BrokenEnvBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    throw Exception('Missing .env');
  }
}

void main() {
  tearDown(ApiService.resetEnvForTest);

  test('normalizeBaseUrl menghapus trailing slash dan menambahkan /api', () {
    expect(
      ApiService.normalizeBaseUrl('https://sweet-craft-wlj9.vercel.app/'),
      equals('https://sweet-craft-wlj9.vercel.app/api'),
    );
    expect(
      ApiService.normalizeBaseUrl('https://sweet-craft-wlj9.vercel.app'),
      equals('https://sweet-craft-wlj9.vercel.app/api'),
    );
    expect(
      ApiService.normalizeBaseUrl('https://sweet-craft-wlj9.vercel.app/api/'),
      equals('https://sweet-craft-wlj9.vercel.app/api'),
    );
    expect(
      ApiService.normalizeBaseUrl('http://localhost:5000/api'),
      equals('http://localhost:5000/api'),
    );
  });

  test('loadEnv membaca API_BASE_URL dari .env dan menggunakannya di baseUrl', () async {
    await ApiService.loadEnv(
      bundle: _FakeEnvBundle(
        'API_BASE_URL=https://sweet-craft-wlj9.vercel.app/\nUSE_ADB_REVERSE=true\n',
      ),
    );

    expect(
      ApiService.baseUrl,
      equals('https://sweet-craft-wlj9.vercel.app/api'),
    );
  });

  test('loadEnv aman jika asset .env tidak tersedia atau kosong', () async {
    await ApiService.loadEnv(bundle: _FakeEnvBundle(''));
    expect(ApiService.baseUrl, endsWith('/api'));

    await ApiService.loadEnv(bundle: _BrokenEnvBundle());
    expect(ApiService.baseUrl, endsWith('/api'));
  });
}
