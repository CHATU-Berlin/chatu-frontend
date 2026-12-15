import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'dart:js_interop';

Future<void> saveJsonToFileImpl(String jsonData) async {
  // convert JSON String to Uint8List
  final encodedData = Uint8List.fromList(utf8.encode(jsonData));
  // create BlobParts as Dart List, then convert to JSArray
  final blobParts = <web.BlobPart>[encodedData.toJS].toJS;
  // create Blob
  final blob = web.Blob(blobParts);
  // create Object URL
  final url = web.URL.createObjectURL(blob);
  // setup Download Anchor
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = "chatu_conversations.json"
    ..style.display = "none";
  web.document.body?.appendChild(anchor);
  anchor.click(); // trigger Download
  // cleanup
  web.URL.revokeObjectURL(url);
}
