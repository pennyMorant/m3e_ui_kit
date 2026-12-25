import SwiftUI

/// The font of each of the kit's text roles: the same roles as the Flutter
/// and KMP kits' `M3ETypography`, each drawn with an iOS Dynamic Type text
/// style, so text follows the reader's text size as all iOS text does.
///
/// Numbers use the rounded design with monospaced digits, so a changing
/// amount keeps its width, as iOS's own figures (Health, Fitness) do.
public struct M3ETypography: Sendable {
    /// A page's large title.
    public var pageTitle: Font
    /// The title of a pushed page.
    public var secondaryPageTitle: Font
    /// The amount being typed into an amount field.
    public var amountInput: Font
    /// The one large figure a page leads with.
    public var heroMetric: Font
    /// A figure that leads a card.
    public var featuredMetric: Font
    /// A figure beside the featured one.
    public var supportingMetric: Font
    /// The title over a group of cards.
    public var sectionTitle: Font
    /// A card's title.
    public var cardTitle: Font
    /// A small figure in a row or tile.
    public var compactMetric: Font
    /// A row's title.
    public var listTitle: Font
    /// Body text given weight.
    public var prominentBody: Font
    /// Body text.
    public var body: Font
    /// A line under a title.
    public var supporting: Font
    /// A short label.
    public var label: Font
    /// A smaller label under or beside another.
    public var supportingLabel: Font
    /// A chip's label.
    public var chipLabel: Font
    /// A segment's label in a segmented control.
    public var segmentLabel: Font
    /// A button's label.
    public var actionLabel: Font

    /// Every role in its iOS text style.
    public init(
        pageTitle: Font = .largeTitle.bold(),
        secondaryPageTitle: Font = .headline,
        amountInput: Font = .system(.largeTitle, design: .rounded).weight(.semibold).monospacedDigit(),
        heroMetric: Font = .system(.largeTitle, design: .rounded).weight(.bold).monospacedDigit(),
        featuredMetric: Font = .system(.title, design: .rounded).weight(.bold).monospacedDigit(),
        supportingMetric: Font = .system(.title3, design: .rounded).weight(.semibold).monospacedDigit(),
        sectionTitle: Font = .title3.bold(),
        cardTitle: Font = .headline,
        compactMetric: Font = .system(.headline, design: .rounded).monospacedDigit(),
        listTitle: Font = .body,
        prominentBody: Font = .body.weight(.medium),
        body: Font = .body,
        supporting: Font = .subheadline,
        label: Font = .footnote.weight(.semibold),
        supportingLabel: Font = .caption,
        chipLabel: Font = .subheadline.weight(.medium),
        segmentLabel: Font = .subheadline.weight(.semibold),
        actionLabel: Font = .body.weight(.semibold)
    ) {
        self.pageTitle = pageTitle
        self.secondaryPageTitle = secondaryPageTitle
        self.amountInput = amountInput
        self.heroMetric = heroMetric
        self.featuredMetric = featuredMetric
        self.supportingMetric = supportingMetric
        self.sectionTitle = sectionTitle
        self.cardTitle = cardTitle
        self.compactMetric = compactMetric
        self.listTitle = listTitle
        self.prominentBody = prominentBody
        self.body = body
        self.supporting = supporting
        self.label = label
        self.supportingLabel = supportingLabel
        self.chipLabel = chipLabel
        self.segmentLabel = segmentLabel
        self.actionLabel = actionLabel
    }

    /// The kit's roles in iOS's text styles.
    public static let standard = M3ETypography()
}
