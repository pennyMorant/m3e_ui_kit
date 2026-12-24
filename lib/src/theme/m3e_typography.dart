import 'package:material_ui/material_ui.dart';

abstract final class M3ETextTheme {
  static TextTheme build() {
    return const TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        height: 64 / 57,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        height: 52 / 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        height: 44 / 36,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );
  }
}

/// Semantic typography roles registered as a [ThemeExtension].
@immutable
class M3ETypography extends ThemeExtension<M3ETypography> {
  const M3ETypography({
    required this.pageTitle,
    required this.secondaryPageTitle,
    required this.amountInput,
    required this.heroMetric,
    required this.featuredMetric,
    required this.supportingMetric,
    required this.sectionTitle,
    required this.cardTitle,
    required this.compactMetric,
    required this.listTitle,
    required this.prominentBody,
    required this.body,
    required this.supporting,
    required this.label,
    required this.supportingLabel,
    required this.chipLabel,
    required this.segmentLabel,
    required this.actionLabel,
  });

  factory M3ETypography.from(TextTheme textTheme) {
    const tabularFigures = <FontFeature>[FontFeature.tabularFigures()];
    final fallback = M3ETextTheme.build();
    final displaySmall = textTheme.displaySmall ?? fallback.displaySmall!;
    final headlineLarge = textTheme.headlineLarge ?? fallback.headlineLarge!;
    final headlineMedium = textTheme.headlineMedium ?? fallback.headlineMedium!;
    final headlineSmall = textTheme.headlineSmall ?? fallback.headlineSmall!;
    final titleLarge = textTheme.titleLarge ?? fallback.titleLarge!;
    final titleMedium = textTheme.titleMedium ?? fallback.titleMedium!;
    final titleSmall = textTheme.titleSmall ?? fallback.titleSmall!;
    final bodyLarge = textTheme.bodyLarge ?? fallback.bodyLarge!;
    final bodyMedium = textTheme.bodyMedium ?? fallback.bodyMedium!;
    final bodySmall = textTheme.bodySmall ?? fallback.bodySmall!;
    final labelLarge = textTheme.labelLarge ?? fallback.labelLarge!;
    final labelMedium = textTheme.labelMedium ?? fallback.labelMedium!;
    final labelSmall = textTheme.labelSmall ?? fallback.labelSmall!;

    return M3ETypography(
      pageTitle: headlineMedium,
      secondaryPageTitle: titleLarge,
      amountInput: displaySmall.copyWith(fontFeatures: tabularFigures),
      heroMetric: headlineLarge.copyWith(fontFeatures: tabularFigures),
      featuredMetric: headlineMedium.copyWith(fontFeatures: tabularFigures),
      supportingMetric: headlineSmall.copyWith(
        fontWeight: FontWeight.w700,
        fontFeatures: tabularFigures,
      ),
      sectionTitle: titleMedium.copyWith(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      ),
      cardTitle: titleMedium,
      compactMetric: titleMedium.copyWith(fontFeatures: tabularFigures),
      listTitle: titleSmall,
      prominentBody: bodyLarge,
      body: bodyMedium,
      supporting: bodySmall,
      label: labelLarge,
      supportingLabel: labelMedium,
      chipLabel: labelSmall,
      segmentLabel: labelMedium,
      actionLabel: labelLarge,
    );
  }

  final TextStyle pageTitle;
  final TextStyle secondaryPageTitle;
  final TextStyle amountInput;
  final TextStyle heroMetric;
  final TextStyle featuredMetric;
  final TextStyle supportingMetric;
  final TextStyle sectionTitle;
  final TextStyle cardTitle;
  final TextStyle compactMetric;
  final TextStyle listTitle;
  final TextStyle prominentBody;
  final TextStyle body;
  final TextStyle supporting;
  final TextStyle label;
  final TextStyle supportingLabel;
  final TextStyle chipLabel;
  final TextStyle segmentLabel;
  final TextStyle actionLabel;

  @override
  M3ETypography copyWith({
    TextStyle? pageTitle,
    TextStyle? secondaryPageTitle,
    TextStyle? amountInput,
    TextStyle? heroMetric,
    TextStyle? featuredMetric,
    TextStyle? supportingMetric,
    TextStyle? sectionTitle,
    TextStyle? cardTitle,
    TextStyle? compactMetric,
    TextStyle? listTitle,
    TextStyle? prominentBody,
    TextStyle? body,
    TextStyle? supporting,
    TextStyle? label,
    TextStyle? supportingLabel,
    TextStyle? chipLabel,
    TextStyle? segmentLabel,
    TextStyle? actionLabel,
  }) {
    return M3ETypography(
      pageTitle: pageTitle ?? this.pageTitle,
      secondaryPageTitle: secondaryPageTitle ?? this.secondaryPageTitle,
      amountInput: amountInput ?? this.amountInput,
      heroMetric: heroMetric ?? this.heroMetric,
      featuredMetric: featuredMetric ?? this.featuredMetric,
      supportingMetric: supportingMetric ?? this.supportingMetric,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      compactMetric: compactMetric ?? this.compactMetric,
      listTitle: listTitle ?? this.listTitle,
      prominentBody: prominentBody ?? this.prominentBody,
      body: body ?? this.body,
      supporting: supporting ?? this.supporting,
      label: label ?? this.label,
      supportingLabel: supportingLabel ?? this.supportingLabel,
      chipLabel: chipLabel ?? this.chipLabel,
      segmentLabel: segmentLabel ?? this.segmentLabel,
      actionLabel: actionLabel ?? this.actionLabel,
    );
  }

  @override
  M3ETypography lerp(covariant M3ETypography? other, double t) {
    if (other == null) return this;
    return M3ETypography(
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t)!,
      secondaryPageTitle: TextStyle.lerp(
        secondaryPageTitle,
        other.secondaryPageTitle,
        t,
      )!,
      amountInput: TextStyle.lerp(amountInput, other.amountInput, t)!,
      heroMetric: TextStyle.lerp(heroMetric, other.heroMetric, t)!,
      featuredMetric: TextStyle.lerp(featuredMetric, other.featuredMetric, t)!,
      supportingMetric: TextStyle.lerp(
        supportingMetric,
        other.supportingMetric,
        t,
      )!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      compactMetric: TextStyle.lerp(compactMetric, other.compactMetric, t)!,
      listTitle: TextStyle.lerp(listTitle, other.listTitle, t)!,
      prominentBody: TextStyle.lerp(prominentBody, other.prominentBody, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      supporting: TextStyle.lerp(supporting, other.supporting, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      supportingLabel: TextStyle.lerp(
        supportingLabel,
        other.supportingLabel,
        t,
      )!,
      chipLabel: TextStyle.lerp(chipLabel, other.chipLabel, t)!,
      segmentLabel: TextStyle.lerp(segmentLabel, other.segmentLabel, t)!,
      actionLabel: TextStyle.lerp(actionLabel, other.actionLabel, t)!,
    );
  }
}

extension M3ETypographyContextX on BuildContext {
  M3ETypography get m3eTypography =>
      Theme.of(this).extension<M3ETypography>() ??
      M3ETypography.from(Theme.of(this).textTheme);
}
