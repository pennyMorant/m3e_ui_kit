/// `StateTokens.HoverStateLayerOpacity`: the opacity of Compose's ripple
/// state layer while a pointer hovers, in the ripple's color (the
/// component's content color). An `InkWell`'s `hoverColor` is its content
/// color at this opacity; Flutter's own default, 4% of black, is not
/// Compose's.
const double m3eHoverStateLayerOpacity = 0.08;

/// `StateTokens.FocusStateLayerOpacity`: the opacity of Compose's ripple
/// state layer while a component has keyboard focus, as
/// [m3eHoverStateLayerOpacity]. Flutter's own default is 12% of black.
const double m3eFocusStateLayerOpacity = 0.1;
