// Credenciais Firebase - Projeto: no-topo-web
// Configurado automaticamente em 01/02/2026

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Credenciais REAIS do Firebase - Projeto: no-topo-web
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBEXqjnsj9O34XtVgHCTWikS6Hwh43zRuU',
    appId: '1:976842878433:web:979c82b91d24f8cb3db6a0',
    messagingSenderId: '976842878433',
    projectId: 'no-topo-web',
    authDomain: 'no-topo-web.firebaseapp.com',
    storageBucket: 'no-topo-web.firebasestorage.app',
    measurementId: 'G-NNS013FTED',
  );

  // Para Android (adicione app Android no Firebase Console se necessário)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBEXqjnsj9O34XtVgHCTWikS6Hwh43zRuU',
    appId: '1:976842878433:web:979c82b91d24f8cb3db6a0',
    messagingSenderId: '976842878433',
    projectId: 'no-topo-web',
    storageBucket: 'no-topo-web.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBEXqjnsj9O34XtVgHCTWikS6Hwh43zRuU',
    appId: '1:976842878433:web:979c82b91d24f8cb3db6a0',
    messagingSenderId: '976842878433',
    projectId: 'no-topo-web',
    storageBucket: 'no-topo-web.firebasestorage.app',
    iosBundleId: 'com.notopo.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBEXqjnsj9O34XtVgHCTWikS6Hwh43zRuU',
    appId: '1:976842878433:web:979c82b91d24f8cb3db6a0',
    messagingSenderId: '976842878433',
    projectId: 'no-topo-web',
    storageBucket: 'no-topo-web.firebasestorage.app',
    iosBundleId: 'com.notopo.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBEXqjnsj9O34XtVgHCTWikS6Hwh43zRuU',
    appId: '1:976842878433:web:979c82b91d24f8cb3db6a0',
    messagingSenderId: '976842878433',
    projectId: 'no-topo-web',
  );
}
