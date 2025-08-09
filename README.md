# Image to Text (Vision OCR)

Kamera/galeriden alınan görsellerdeki el yazısı ve baskı metinlerini Google Cloud Vision (DOCUMENT_TEXT_DETECTION) ile metne dönüştüren örnek Flutter uygulaması.

## Kurulum

1) Flutter 3.22+ kurulu olmalı.
2) `pubspec.yaml` bağımlılıklarını indir:
```
flutter pub get
```
3) Uygulama ikonu ayarlama (opsiyonel fakat önerilir):
```
mkdir -p assets/icons
# app_icon.png dosyanızı assets/icons/app_icon.png olarak kopyalayın
flutter pub run flutter_launcher_icons:main
```
3) Çalıştır:
```
flutter run
```

## İzinler
- Android: `INTERNET`
- iOS: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`

## Güvenlik Notu
- API anahtarı istemci tarafında `features/ocr/data/vision_service.dart` içinde `const apiKey` olarak tanımlıdır. Üretimde APK/IPA'dan çıkarılabilir; proxy/backend üzerinden saklanması önerilir.

## Gizlilik
- Görseller cihazda yeniden boyutlandırılır ve JPEG sıkıştırılır. Base64 içeriği Google Vision'a gönderilir. Kullanıcı bu konuda bilgilendirilmelidir.

## Bilinen Limitler
- Cloud Vision fiyatlandırması ve kota limitleri zamanla değişebilir.
- Büyük görseller istemci tarafında ~1600px uzun kenara ölçeklenir, kalite ~85.

## Mimarî
- Clean-ish katmanlama: `domain` (arayarüz), `data` (servis), `application` (controller), `presentation` (UI), `core` (ortak yardımcılar).

