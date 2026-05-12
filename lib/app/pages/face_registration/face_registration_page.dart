import 'package:flutter/material.dart';

import '../../components/mobile_card.dart';
import '../../components/mobile_page_wrapper.dart';

class FaceRegistrationPage extends StatelessWidget {
  const FaceRegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MobilePageWrapper(
      title: 'Đăng ký khuôn mặt',
      child: MobileCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.face_retouching_natural, size: 64),
            const SizedBox(height: 12),
            const Text(
              'Trang này tương ứng MobileFaceRegistration bên HRMS.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Mở camera'),
            ),
          ],
        ),
      ),
    );
  }
}
