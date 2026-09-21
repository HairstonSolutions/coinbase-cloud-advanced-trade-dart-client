#!/bin/bash
tail -n +71 lib/src/rest/products/products.dart > lib/src/rest/products/products.dart_tail
cat lib/src/rest/products/products.dart_patch.dart lib/src/rest/products/products.dart_tail > lib/src/rest/products/products.dart
rm lib/src/rest/products/products.dart_patch.dart lib/src/rest/products/products.dart_tail
