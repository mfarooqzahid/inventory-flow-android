import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '/core/errors/failure.dart';

class StorageServices {
  final SupabaseClient supabaseClient;

  const StorageServices({required this.supabaseClient});

  Future<Either<Failure, String>> uploadFile(File file) async {
    try {
      // Get file extension from the original file
      final extension = file.path.split('.').last.toLowerCase();
      final fileName = "${DateTime.now().microsecondsSinceEpoch}.$extension";

      await supabaseClient.storage.from("products").upload(
            fileName,
            file,
          );

      final downloadUrl =
          supabaseClient.storage.from("products").getPublicUrl(fileName);

      return right(downloadUrl);
    } catch (e) {
      if (e is StorageException) {
        return left(Failure(message: e.message));
      } else {
        return left(Failure(message: "Error while uploading product image"));
      }
    }
  }
}
