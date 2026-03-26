import 'package:flutter/material.dart';
import 'package:wrattel/features/onboarding/data/onboarding_model.dart';

const List<OnboardingModel> onboardingData = [
  OnboardingModel(
    title: 'رحلة تعلم شخصية',
    description:
        'اختر المسار التعليمي الذي يناسبك، سواء كنت مبتدئاً أو تسعى للحصول على إجازة.',
    icon: Icons.auto_stories_rounded,
  ),
  OnboardingModel(
    title: 'متابعة وتوثيق ذكي',
    description:
        'راقب تقدمك اليومي واحصل على توثيق مباشر من معلمين مجازين لضمان جودة حفظك.',
    icon: Icons.verified_user_rounded,
  ),
  OnboardingModel(
    title: 'نخبة من المعلمين',
    description:
        'تواصل مع أفضل معلمي القرآن حول العالم في حصص مباشرة وتفاعلية.',
    icon: Icons.people_alt_rounded,
  ),
];
