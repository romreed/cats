import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/api/cats_api_client.dart';

class DownloadResult {
  final String? filePath;
  final String? hash; // MD5 hash of the image

  DownloadResult({
    this.filePath,
    this.hash,
  });
}

class ImageDownloadService {
  ImageDownloadService({
    required Logger logger,
    required CatsApiClient apiClient,
  })  : _logger = logger,
        _apiClient = apiClient;

  final Logger _logger;
  final CatsApiClient _apiClient;

  // Downloads a random cat image using the API and saves it locally
  // Returns DownloadResult with file path and MD5 hash on success
  Future<DownloadResult> downloadAndSaveImage(String fileName) async {
    try {
      // Get application documents directory
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String catsDir = '${appDocDir.path}/cats';

      // Create cats directory if it doesn't exist
      final Directory catsDirObj = Directory(catsDir);
      if (!await catsDirObj.exists()) {
        await catsDirObj.create(recursive: true);
      }

      final String filePath = '$catsDir/$fileName';

      // Check if file already exists
      final File file = File(filePath);
      if (await file.exists()) {
        _logger.i('Image already exists at: $filePath');
        // Calculate hash of existing file
        final bytes = await file.readAsBytes();
        final hash = md5.convert(bytes).toString();
        return DownloadResult(filePath: filePath, hash: hash);
      }

      _logger.i('Downloading random cat image via API');
      final List<int> imageBytes = await _apiClient.getRandomCatImage();

      // Calculate MD5 hash of the image
      final hash = md5.convert(imageBytes).toString();
      _logger.i('Image hash: $hash');

      await file.writeAsBytes(imageBytes);
      _logger.i('Image saved to: $filePath');

      return DownloadResult(filePath: filePath, hash: hash);
    } catch (e, stackTrace) {
      _logger.e('Error downloading image: $e', error: e, stackTrace: stackTrace);
      return DownloadResult(filePath: null, hash: null);
    }
  }
}
