import 'package:wrattel/features/packages/data/models/package_plan.dart';

/// Dummy packages used during shimmer loading state.
final dummyPackages = List.generate(
  3,
  (index) => PackagePlan(
    id: index,
    name: 'باقة تجريبية',
    description: 'وصف قصير للباقة',
    baseMinutes: 100,
    bonusMinutes: 10,
    validityDays: 30,
    discountPercent: 0,
    hasDiscount: false,
    localOriginalPrice: 0.0,
    localFinalPrice: 0.0,
    originalPriceUsd: 0.0,
    finalPriceUsd: 0.0,
    currencyCode: 'USD',
    currencySymbol: '\$',
    displayOriginalPrice: '0.0 \$',
    displayFinalPrice: '0.0 \$',
  ),
);
