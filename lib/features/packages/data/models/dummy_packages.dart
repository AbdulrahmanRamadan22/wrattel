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
    priceUsd: 0.0,
    localPrice: 0.0,
    currencyCode: 'USD',
    currencySymbol: '\$',
    displayPrice: '0.0 \$',
  ),
);
