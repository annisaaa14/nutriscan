import 'package:nutriscan/features/onboarding/domain/entities/onboarding_page_entity.dart';

const List<OnboardingPageEntity> onboardingPages = [
  OnboardingPageEntity(
    title: 'Kenali Makanan Anda. Lindungi Kesehatan Anda.',
    description:
        'Pindai label informasi nilai gizi dan pahami isi makanan kemasan '
        'Anda sesuai kebutuhan kesehatan Anda.',
    illustration: OnboardingIllustrationType.scanLabel,
  ),
  OnboardingPageEntity(
    title: 'Pindai dalam Hitungan Detik',
    description:
        'Foto label informasi nilai gizi dengan kamera, atau pilih foto '
        'dari galeri Anda.',
    illustration: OnboardingIllustrationType.captureOptions,
  ),
  OnboardingPageEntity(
    title: 'Analisis yang Sesuai untuk Anda',
    description:
        'Dapatkan penjelasan yang jelas tentang zat gizi yang penting bagi '
        'profil kesehatan Anda. NutriScan bersifat informatif dan bukan '
        'nasihat medis.',
    illustration: OnboardingIllustrationType.personalInsights,
  ),
];