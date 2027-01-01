// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import {
  Canvas,
  cleanup,
  createAnimatedValue,
  Easing,
  effect,
  type JSX,
  reduceMotion,
  signal,
  Text,
  type TextStyle,
  untracked,
  View,
} from "nsh";
import { Button, Radio, RadioGroup } from "nsh/base";
import { M3EIconBadge } from "../primitives/badge";
import { M3EHaptics } from "../primitives/haptics";
import { follow, isolatedFigure, type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { M3ETabActive } from "../navigation/tabs";
import { M3ELoadingIndicator } from "../primitives/loading";
import {
  blend,
  isDark,
  m3eColors,
  M3EMotion,
  M3ERadius,
  m3eTransition,
  M3ETypography,
  withAlpha,
} from "../theme/theme";
import { M3ETokens } from "../theme/tokens.g";

/**
 * An amount of money already formatted: its cents are dimmed, and a new amount rises into place. One too long for
 * its room is drawn smaller, never cut off.
 */
export function M3ECurrencyText(props: {
  formatted: string;
  /** Which of the kit's text styles: `"featuredMetric"` by default. */
  role?: keyof typeof M3ETypography;
  color?: string;
  /** `true` by default. */
  dimCents?: boolean;
  style?: TextStyle;
}): JSX.Element {
  const color = () => props.color ?? m3eColors().onSurface;
  const parts = () => {
    const cents = (props.dimCents ?? true) ? /[.,]\d{2}$/.exec(props.formatted) : null;
    const figure = isolatedFigure(props.formatted);
    if (!cents) return [figure, ""] as const;
    const split = figure.indexOf(props.formatted) + cents.index;
    return [figure.slice(0, split), figure.slice(split)] as const;
  };
  const shown = createAnimatedValue(1);
  let last = props.formatted;
  effect(() => {
    if (props.formatted === last) return;
    last = props.formatted;
    if (reduceMotion()) return;
    shown.set(0);
    shown.spring(1, M3EMotion.defaultSpatial);
  });
  const style = () => M3ETypography[props.role ?? "featuredMetric"];
  return (
    <View
      style={{
        opacity: shown,
        translate: [
          0,
          shown.interpolate({ inputRange: [0, 1], outputRange: [(style().lineHeight as number) * 0.12, 0] }),
        ],
      }}
    >
      <Text
        adjustsFontSizeToFit
        minimumFontScale={0.05}
        style={{ ...style(), color: color(), numberOfLines: 1, fontVariant: ["tabular-nums"], ...props.style }}
      >
        {parts()[0]}
        <Text style={{ color: withAlpha(color(), 0.69) }}>{parts()[1]}</Text>
      </Text>
    </View>
  );
}

/** A card that sinks a little while it is pressed. */
export function M3EPressableCard(props: {
  onPress: () => void;
  /** What it does, when its content does not say. */
  accessibilityLabel?: string;
  /** `surfaceContainer` by default. */
  color?: string;
  /** Whether a press plays the card's haptic: true by default. `M3EHaptics.enabled` silences the whole kit instead. */
  enableHaptics?: boolean;
  /** Its `padding` is the space around the content: none by default. */
  style?: import("nsh").ViewStyle;
  children?: JSX.Element;
}): JSX.Element {
  const container = () => props.color ?? m3eColors().surfaceContainer;
  const states = () => stateStyles(container(), m3eColors().onSurface);
  return (
    <Button
      onPress={() => {
        if (props.enableHaptics ?? true) M3EHaptics.selection();
        props.onPress();
      }}
      accessibilityLabel={props.accessibilityLabel}
      style={{
        borderRadius: M3ERadius.card,
        overflow: "hidden",
        backgroundColor: container(),
        ...m3eTransition("transform, background-color", M3EMotion.fastSpatial),
        ...props.style,
      }}
      hoverStyle={states().hoverStyle}
      focusVisibleStyle={states().focusVisibleStyle}
      activeStyle={{ scale: reduceMotion() ? 1 : M3ETokens.motionPressScale }}
    >
      {props.children}
    </Button>
  );
}

/** A figure in a tile: its name, the figure, an icon and how it is going. */
export function M3EStatBentoCard(props: {
  label: string;
  /** The figure, already formatted. */
  value: string;
  /** A 22-point icon, drawn in the colour it is given. */
  icon: M3ETinted;
  /** What the figure is about: it picks the icon's colour. */
  tone?: "primary" | "positive" | "secondary" | "neutral";
  /** The change since last time: `"+12%"`. */
  trend?: string;
  /** The change is a bad one. */
  negativeTrend?: boolean;
  onPress?: () => void;
  style?: import("nsh").ViewStyle;
}): JSX.Element {
  const accent = () => {
    const c = m3eColors();
    return { primary: c.primary, positive: c.tertiary, secondary: c.secondary, neutral: c.onSurfaceVariant }[
      props.tone ?? "primary"
    ];
  };
  const trend = () => (props.negativeTrend ? m3eColors().negativeAccent : m3eColors().tertiary);
  const content = () => (
    // Read in this order, the figure and then its trend, and shown from the last up.
    <View style={{ flexDirection: "column-reverse", justifyContent: "flex-end", padding: 16, gap: 14 }}>
      <View style={{ gap: 4 }}>
        <M3EText role="supportingLabel" color={m3eColors().onSurfaceVariant}>
          {props.label}
        </M3EText>
        <M3ECurrencyText role="supportingMetric" formatted={props.value} />
      </View>
      <View
        style={{
          flexDirection: "row",
          flexWrap: "wrap",
          alignItems: "center",
          justifyContent: "space-between",
          gap: 8,
        }}
      >
        <M3EIconBadge icon={props.icon} tint={accent()} />
        <If when={props.trend}>
          <View
            style={{
              borderRadius: 999,
              paddingHorizontal: 8,
              paddingVertical: 3,
              backgroundColor: blend(m3eColors().surfaceContainer, trend(), isDark() ? 0.18 : 0.12),
            }}
          >
            <M3EText role="chipLabel" color={trend()}>
              {isolatedFigure(props.trend ?? "")}
            </M3EText>
          </View>
        </If>
      </View>
    </View>
  );
  return (
    <If
      when={props.onPress}
      else={
        <View style={{ borderRadius: M3ERadius.card, backgroundColor: m3eColors().surfaceContainer, ...props.style }}>
          {content()}
        </View>
      }
    >
      <M3EPressableCard onPress={() => props.onPress?.()} style={props.style}>
        {content()}
      </M3EPressableCard>
    </If>
  );
}

/** A bar of an `M3ECapsuleBarChart`. */
export interface M3EBarDatum {
  readonly label: string;
  readonly value: number;
  /** The value as the chart's heading shows it. */
  readonly formatted: string;
}

/** Bars as capsules, one of them selected: its label and value are the chart's heading. */
export function M3ECapsuleBarChart(props: {
  data: readonly M3EBarDatum[];
  index: number;
  onSelect: (index: number) => void;
  /** What the bars are, for screen readers. */
  accessibilityLabel: string;
  /** 132 by default. */
  height?: number;
}): JSX.Element {
  const width = signal(0);
  const at = () => Math.min(props.data.length - 1, Math.max(0, props.index));
  const most = () => {
    const largest = Math.max(0, ...props.data.map(({ value }) => (Number.isFinite(value) ? value : 0)));
    return largest > 0 ? largest : 1;
  };
  const height = () => props.height ?? 132;
  // Labels that would touch are left out, but not the selected one's.
  const step = () => {
    const slot = (width() + 8) / Math.max(1, props.data.length);
    const widest = Math.max(...props.data.map(({ label }) => label.length)) * 6.5 + 4;
    return width() ? Math.min(props.data.length, Math.max(1, Math.ceil(widest / slot))) : 1;
  };
  const labelled = (index: number) => index === at() || (index % step() === 0 && Math.abs(index - at()) >= step());
  return (
    <If when={props.data.length > 0}>
      <View
        style={{ borderRadius: M3ERadius.card, padding: 18, gap: 14, backgroundColor: m3eColors().surfaceContainer }}
      >
        <View
          accessibilityLiveRegion="polite"
          style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", gap: 12 }}
        >
          <M3EText role="supportingLabel" color={m3eColors().onSurfaceVariant} style={{ flexShrink: 1 }}>
            {props.data[at()]?.label}
          </M3EText>
          <M3ECurrencyText
            role="compactMetric"
            formatted={props.data[at()]?.formatted ?? ""}
            color={m3eColors().primary}
            dimCents={false}
          />
        </View>
        <RadioGroup
          axis="horizontal"
          accessibilityLabel={props.accessibilityLabel}
          onLayout={({ bounds }) => width.set(bounds.size.width)}
          style={{ flexDirection: "row", marginHorizontal: -4 }}
        >
          <Each of={props.data} key={(_, index) => index}>
            {(datum, index) => {
              const selected = () => index() === at();
              const ratio = follow(
                () => Math.min(1, Math.max(0.08, (Number.isFinite(datum().value) ? datum().value : 0) / most())),
                M3EMotion.defaultSpatial,
              );
              return (
                <Radio
                  checked={selected()}
                  accessibilityLabel={`${datum().label}, ${datum().formatted}`}
                  onChange={() => {
                    M3EHaptics.selection();
                    props.onSelect(index());
                  }}
                  style={{
                    flex: 1,
                    paddingHorizontal: 4,
                    paddingVertical: 4,
                    gap: 6,
                    alignItems: "center",
                    borderRadius: 12,
                  }}
                  hoverStyle={{ backgroundColor: withAlpha(m3eColors().onSurface, 0.08) }}
                  focusVisibleStyle={{ backgroundColor: withAlpha(m3eColors().onSurface, 0.1) }}
                >
                  <Canvas
                    accessible={false}
                    style={{ alignSelf: "stretch", height: height() }}
                    draw={(cx, { width, height }) => {
                      // Never lower than it is wide: wider ones would all look as high as each other.
                      const bar = Math.min(32, Math.max(10, width * 0.62));
                      const left = (width - bar) / 2;
                      cx.fillStyle = withAlpha(m3eColors().surfaceContainerHighest, 0.55);
                      cx.beginPath();
                      cx.roundRect(left, 0, bar, height, bar / 2);
                      cx.fill();
                      // At least a circle.
                      const low = Math.min(1, bar / height);
                      const tall = ratio.interpolate({ inputRange: [0, low, 1], outputRange: [bar, bar, height] });
                      cx.fillStyle = selected() ? m3eColors().primary : withAlpha(m3eColors().primary, 0.72);
                      cx.beginPath();
                      cx.roundRect(left, tall.mul(-1).add(height), bar, tall, bar / 2);
                      cx.fill();
                    }}
                  />
                  <View style={{ height: 16, overflow: "visible", opacity: labelled(index()) ? 1 : 0 }}>
                    <M3EText
                      role="chipLabel"
                      lines={1}
                      color={selected() ? m3eColors().primary : m3eColors().onSurfaceVariant}
                    >
                      {datum().label}
                    </M3EText>
                  </View>
                </Radio>
              );
            }}
          </Each>
        </RadioGroup>
      </View>
    </If>
  );
}

/** A part of a page that comes in: it fades and rises, each `index` a little after the one before. */
export function M3EStaggeredEntrance(props: { index: number; children?: JSX.Element }): JSX.Element {
  const still = untracked(reduceMotion);
  const shown = createAnimatedValue(still ? 1 : 0);
  const risen = createAnimatedValue(still ? 0 : 12);
  if (!still) {
    const id = setTimeout(
      () => {
        shown.spring(1, M3EMotion.defaultEffects);
        risen.spring(0, M3EMotion.defaultSpatial);
      },
      untracked(() => Math.min(8, props.index)) * M3ETokens.motionStaggerDelayMs,
    );
    cleanup(() => clearTimeout(id));
  }
  return <View style={{ opacity: shown, translate: [0, risen] }}>{props.children}</View>;
}

/** An opacity that breathes, for what stands in for content; still under reduced motion and on a hidden tab. */
function breath() {
  const active = M3ETabActive();
  const value = createAnimatedValue(0.85);
  effect(() => {
    if (reduceMotion() || !active()) {
      value.set(0.85);
      return;
    }
    value.keyframes([0.55, 1], {
      duration: 1200,
      easing: Easing.bezier(0.4, 0, 0.2, 1),
      iterations: "infinite",
      direction: "alternate",
    });
    cleanup(() => value.stop());
  });
  return value;
}

/** A breathing box in place of something that is loading. */
export function M3EPulseBox(props: { height: number; radius?: number; style?: import("nsh").ViewStyle }): JSX.Element {
  const opacity = breath();
  return (
    <View
      accessible={false}
      style={{
        height: props.height,
        borderRadius: props.radius ?? M3ERadius.tile,
        backgroundColor: m3eColors().surfaceContainerHigh,
        opacity,
        ...props.style,
      }}
    />
  );
}

/** A page's worth of pulse boxes: a hero, two tiles and two rows. */
export function M3EPageSkeleton(props: {
  /** What is loading, for screen readers. */
  accessibilityLabel?: string;
}): JSX.Element {
  return (
    <View
      role="progressbar"
      accessible
      accessibilityLabel={props.accessibilityLabel}
      style={{ paddingHorizontal: 16, paddingVertical: 12, gap: 14 }}
    >
      <M3EPulseBox height={148} radius={M3ERadius.card} />
      <View style={{ flexDirection: "row", gap: 12 }}>
        <M3EPulseBox height={92} radius={M3ERadius.card} style={{ flex: 1 }} />
        <M3EPulseBox height={92} radius={M3ERadius.card} style={{ flex: 1 }} />
      </View>
      <M3EPulseBox height={68} />
      <M3EPulseBox height={68} />
    </View>
  );
}

/** The app's first screen while it starts: its icon, breathing, over the loading indicator. */
export function M3EAppLoadingScreen(props: {
  /** A 32-point icon, drawn in the colour it is given. */
  icon: M3ETinted;
  /** What is loading, for screen readers. */
  accessibilityLabel?: string;
}): JSX.Element {
  const opacity = breath();
  return (
    <View
      style={{ flex: 1, alignItems: "center", justifyContent: "center", gap: 16, backgroundColor: m3eColors().surface }}
    >
      <View
        style={{
          width: 68,
          height: 68,
          borderRadius: 24,
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: m3eColors().primaryContainer,
          opacity,
        }}
      >
        {props.icon(m3eColors().onPrimaryContainer)}
      </View>
      <M3ELoadingIndicator accessibilityLabel={props.accessibilityLabel} />
    </View>
  );
}
