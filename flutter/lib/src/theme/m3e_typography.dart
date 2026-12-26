import 'package:material_ui/material_ui.dart';

/// The kit's type scale, as the KMP kit's `M3EBaseTypography`: Material's
/// 15 styles at Material's sizes, with 0 letter spacing for mixed CJK and
/// Latin text and heavier display, headline and title weights.
///
/// The kit's type roles ([M3ETypography]) are built from it. Material's
/// widgets keep Flutter's own Material 3 scale unless the app passes this one
/// to `M3ETheme.build`'s `textTheme`.
///
/// As the KMP kit's styles keep Material's `LineHeightStyle(Center,
/// Trim.None)`, each style centres its glyphs in its line height
/// ([TextLeadingDistribution.even], as Flutter's own Material 3 styles):
/// text sits where Compose puts it, also where it inherits nothing, such as
/// a button's label or text a painter draws.
abstract final class M3ETextTheme {
  static const TextStyle _displayLarge = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 57,
    height: 64 / 57,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle _displayMedium = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 45,
    height: 52 / 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle _displaySmall = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const TextStyle _headlineLarge = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const TextStyle _headlineMedium = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );
  static const TextStyle _headlineSmall = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _titleLarge = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _titleMedium = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _titleSmall = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _bodyLarge = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle _bodyMedium = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle _bodySmall = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle _labelLarge = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _labelMedium = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle _labelSmall = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// The text theme. Each emphasized style is its baseline style, as in the
  /// KMP kit: Compose's `Typography` constructor that takes the 15 baseline
  /// styles makes each emphasized style the same as its baseline.
  static TextTheme build() {
    return const TextTheme(
      displayLarge: _displayLarge,
      displayMedium: _displayMedium,
      displaySmall: _displaySmall,
      headlineLarge: _headlineLarge,
      headlineMedium: _headlineMedium,
      headlineSmall: _headlineSmall,
      titleLarge: _titleLarge,
      titleMedium: _titleMedium,
      titleSmall: _titleSmall,
      bodyLarge: _bodyLarge,
      bodyMedium: _bodyMedium,
      bodySmall: _bodySmall,
      labelLarge: _labelLarge,
      labelMedium: _labelMedium,
      labelSmall: _labelSmall,
      displayLargeEmphasized: _displayLarge,
      displayMediumEmphasized: _displayMedium,
      displaySmallEmphasized: _displaySmall,
      headlineLargeEmphasized: _headlineLarge,
      headlineMediumEmphasized: _headlineMedium,
      headlineSmallEmphasized: _headlineSmall,
      titleLargeEmphasized: _titleLarge,
      titleMediumEmphasized: _titleMedium,
      titleSmallEmphasized: _titleSmall,
      bodyLargeEmphasized: _bodyLarge,
      bodyMediumEmphasized: _bodyMedium,
      bodySmallEmphasized: _bodySmall,
      labelLargeEmphasized: _labelLarge,
      labelMediumEmphasized: _labelMedium,
      labelSmallEmphasized: _labelSmall,
    );
  }
}

/// Semantic typography roles registered as a [ThemeExtension].
///
/// `M3ETheme` registers the roles [M3ETypography.from] derives from its text
/// theme; read them with [M3ETypographyContextX.m3eTypography]. The roles
/// that show figures use tabular figures, so digits keep their width.
@immutable
class M3ETypography extends ThemeExtension<M3ETypography> {
  /// Creates a set of roles from the given styles.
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

  /// The kit's roles, each derived from one of [textTheme]'s styles.
  ///
  /// A style that [textTheme] lacks comes from [M3ETextTheme.build].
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

  /// Page titles: headlineMedium.
  final TextStyle pageTitle;

  /// Titles of secondary pages and dialogs: titleLarge.
  final TextStyle secondaryPageTitle;

  /// Amounts typed into a field: displaySmall, with tabular figures.
  final TextStyle amountInput;

  /// The largest figures, as on a hero card: headlineLarge, with tabular
  /// figures.
  final TextStyle heroMetric;

  /// Featured figures: headlineMedium, with tabular figures.
  final TextStyle featuredMetric;

  /// Supporting figures: headlineSmall in bold (w700), with tabular
  /// figures.
  final TextStyle supportingMetric;

  /// Section titles: titleMedium at 18 logical pixels, on a 24-pixel line,
  /// in w600.
  final TextStyle sectionTitle;

  /// Card titles: titleMedium.
  final TextStyle cardTitle;

  /// Small figures: titleMedium, with tabular figures.
  final TextStyle compactMetric;

  /// List item titles: titleSmall.
  final TextStyle listTitle;

  /// Body text that stands out: bodyLarge.
  final TextStyle prominentBody;

  /// Body text: bodyMedium.
  final TextStyle body;

  /// Supporting text, such as a field's helper and error text: bodySmall.
  final TextStyle supporting;

  /// Labels: labelLarge.
  final TextStyle label;

  /// Secondary labels: labelMedium.
  final TextStyle supportingLabel;

  /// Chip labels: labelSmall.
  final TextStyle chipLabel;

  /// Segmented control and navigation bar labels: labelMedium.
  final TextStyle segmentLabel;

  /// Button labels: labelLarge.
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

/// Reads the kit's [M3ETypography] from a [BuildContext].
extension M3ETypographyContextX on BuildContext {
  /// The theme's [M3ETypography], or, when the theme has none, the roles
  /// [M3ETypography.from] derives from the theme's text theme.
  M3ETypography get m3eTypography =>
      Theme.of(this).extension<M3ETypography>() ??
      M3ETypography.from(Theme.of(this).textTheme);
}
