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
  type AnimatedNode,
  type AnimatedValue,
  createAnimatedValue,
  Easing,
  type JSX,
  safeArea,
  Scroll,
  signal,
  View,
  type TextStyle,
  type ViewStyle,
} from "nsh";
import { M3EIconButton } from "../components/icon-button";
import { M3EDropdownMenu } from "../components/menu";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors } from "../theme/theme";

const HEIGHT = 64;

/** What an app bar does, as an icon button at its end. */
export interface M3EAppBarAction {
  readonly label: string;
  /** A 24-point icon, drawn in the colour it is given. */
  readonly icon: M3ETinted;
  readonly disabled?: boolean;
  readonly onPress: () => void;
}

/**
 * As many actions as there is room for, as icon buttons in a row, or in a
 * `column`; the rest are in a menu at its end.
 */
export function M3EAppBarActions(props: {
  actions: readonly M3EAppBarAction[];
  column?: boolean;
  /** The most buttons, the menu's among them. Without it, as many as fit. */
  max?: number;
}): JSX.Element {
  const room = signal<number | null>(null);
  const count = () => {
    const fits = props.max ?? (room() === null ? props.actions.length : Math.floor((room()! + 0.5) / 48));
    return props.actions.length <= fits ? props.actions.length : Math.max(0, fits - 1);
  };
  return (
    <View
      onLayout={({ bounds }) => room.set(props.column ? bounds.size.height : bounds.size.width)}
      style={{
        flexDirection: props.column ? "column" : "row",
        justifyContent: "flex-end",
        alignItems: "center",
        // Its place, whatever it holds: what does not fit is in the menu.
        flexGrow: props.max === undefined ? 1 : 0,
        flexShrink: 1,
        flexBasis: props.max === undefined ? 0 : "auto",
      }}
    >
      <Each of={props.actions.slice(0, count())} key={(action) => action.label}>
        {(action) => (
          <M3EIconButton
            icon={action().icon}
            accessibilityLabel={action().label}
            disabled={action().disabled}
            onPress={() => action().onPress()}
            style={{ margin: 4 }}
          />
        )}
      </Each>
      <If when={count() < props.actions.length}>
        <M3EDropdownMenu
          align="end"
          groups={[
            {
              items: props.actions.slice(count()).map((action) => ({
                label: action.label,
                icon: action.icon,
                disabled: action.disabled,
                onSelect: action.onPress,
              })),
            },
          ]}
          trigger={
            <View
              role="button"
              accessibilityLabel={m3eString("moreOptions")}
              hitSlop={4}
              style={{
                width: 40,
                height: 40,
                margin: 4,
                borderRadius: 20,
                alignItems: "center",
                justifyContent: "center",
              }}
              {...stateStyles(null, m3eColors().onSurfaceVariant)}
            >
              <M3EIcon name="moreVert" color={m3eColors().onSurfaceVariant} />
            </View>
          }
        />
      </If>
    </View>
  );
}

interface AppBarProps {
  title: string;
  subtitle?: string;
  /** At the start: a back or a menu button. */
  navigationIcon?: JSX.Element;
  actions?: readonly M3EAppBarAction[];
  /** The most action buttons, a menu for the rest among them: 3 by default. */
  maxActions?: number;
}

function Actions(props: AppBarProps): JSX.Element {
  return (
    <If when={props.actions?.length}>
      <M3EAppBarActions actions={props.actions ?? []} max={props.maxActions ?? 3} />
    </If>
  );
}

/** Whether a bar keeps clear of the status bar and of a cutout. */
interface InsetProps {
  /** `true` by default; `false` for a bar that is not at the window's top. */
  inset?: boolean;
}

/** The status bar's room, and a cutout's at the sides of a phone on its side. */
const insets = (props: InsetProps): ViewStyle =>
  (props.inset ?? true) ? { paddingTop: safeArea().top, ...sides() } : {};
const sides = (): ViewStyle => ({ paddingLeft: safeArea().left, paddingRight: safeArea().right });

/** Material's own bars have Compose's type, whose titles are lighter than the kit's. */
const REGULAR: TextStyle = { fontWeight: 400, fontVariant: [] };

/** The bar's colour once what is under it has scrolled. */
const barColor = (scroll: AnimatedValue | undefined): string | AnimatedNode =>
  scroll
    ? scroll.interpolate({ inputRange: [0, 24], outputRange: [m3eColors().surface, m3eColors().surfaceContainer] })
    : m3eColors().surface;

/** Material's small app bar. Give it the `scrollValue` of the page's `Scroll` to tint it once the page has scrolled. */
export function M3ETopAppBar(
  props: AppBarProps & InsetProps & { centered?: boolean; scroll?: AnimatedValue },
): JSX.Element {
  return (
    <View style={{ ...insets(props), backgroundColor: barColor(props.scroll) }}>
      <View style={{ height: HEIGHT, flexDirection: "row", alignItems: "center", paddingHorizontal: 4 }}>
        <If when={props.navigationIcon}>
          <View style={{ margin: 4 }}>{props.navigationIcon}</View>
        </If>
        <View style={{ flex: 1, marginHorizontal: 12, alignItems: props.centered ? "center" : "stretch" }}>
          <M3EText role="secondaryPageTitle" heading lines={1} style={REGULAR}>
            {props.title}
          </M3EText>
          <If when={props.subtitle}>
            <M3EText role="supportingLabel" color={m3eColors().onSurfaceVariant} lines={1}>
              {props.subtitle}
            </M3EText>
          </If>
        </View>
        <Actions {...props} />
      </View>
    </View>
  );
}

/** The kit's bar over a tab of the app: a large title at the start, with actions. */
export function M3EShellAppBar(props: Pick<AppBarProps, "title" | "actions" | "maxActions"> & InsetProps): JSX.Element {
  return (
    <View style={{ ...insets(props), backgroundColor: m3eColors().surface }}>
      <View style={{ height: HEIGHT, flexDirection: "row", alignItems: "center", paddingStart: 16, paddingEnd: 4 }}>
        <M3EText role="pageTitle" heading lines={1} style={{ flex: 1 }}>
          {props.title}
        </M3EText>
        <Actions {...props} />
      </View>
    </View>
  );
}

/** The kit's bar over a page opened from another: a centred title and a tonal back button. */
export function M3ESecondaryAppBar(
  props: Pick<AppBarProps, "title" | "actions" | "maxActions"> & InsetProps & { onBack?: () => void },
): JSX.Element {
  const start = signal(0);
  const end = signal(0);
  // As much room on both sides, so that the title is in the window's middle.
  const side = () => Math.max(start(), end(), 16);
  return (
    <View style={{ ...insets(props), backgroundColor: m3eColors().surface }}>
      <View style={{ height: HEIGHT, justifyContent: "center" }}>
        <M3EText role="secondaryPageTitle" heading lines={1} style={{ textAlign: "center", marginHorizontal: side() }}>
          {props.title}
        </M3EText>
        <View
          onLayout={({ bounds }) => start.set(bounds.size.width)}
          style={{ position: "absolute", start: 0, top: 0, bottom: 0, justifyContent: "center" }}
        >
          <If when={props.onBack}>
            <View style={{ marginStart: 16, marginEnd: 8 }} class="rtl:-scale-x-100">
              <M3EIconButton
                variant="tonal"
                accessibilityLabel={m3eString("back")}
                icon={(color) => <M3EIcon name="arrowBack" color={color} />}
                onPress={() => {
                  M3EHaptics.selection();
                  props.onBack?.();
                }}
              />
            </View>
          </If>
        </View>
        <View
          onLayout={({ bounds }) => end.set(bounds.size.width)}
          style={{ position: "absolute", end: 4, top: 0, bottom: 0, justifyContent: "center" }}
        >
          <Actions {...props} />
        </View>
      </View>
    </View>
  );
}

/**
 * A page that scrolls under Material's medium or large flexible app bar:
 * the large title moves up with the page and gives way to a small one in a
 * bar that stays.
 */
export function M3EFlexibleAppBarPage(
  props: AppBarProps & {
    /** `"medium"` by default. */
    size?: "medium" | "large";
    children?: JSX.Element;
  },
): JSX.Element {
  const scroll = createAnimatedValue(0);
  const large = () => props.size === "large";
  const expanded = () => (large() ? (props.subtitle ? 152 : 120) : props.subtitle ? 136 : 112);
  const range = () => expanded() - HEIGHT;
  const up = () => scroll.interpolate({ inputRange: [0, range()], outputRange: [0, -range()] });
  // Compose's `TopTitleAlphaEasing`, and what its bar's colour comes in by.
  const small = () =>
    scroll.interpolate({ inputRange: [0, range()], outputRange: [0, 1], easing: Easing.bezier(0.8, 0, 0.8, 0.15) });
  const color = () =>
    scroll.interpolate({
      inputRange: [0, range()],
      outputRange: [m3eColors().surface, m3eColors().surfaceContainer],
      easing: Easing.bezier(0.4, 0, 1, 1),
    });
  return (
    <View style={{ flex: 1, backgroundColor: m3eColors().surface }}>
      <Scroll style={{ flex: 1 }} scrollValue={scroll} keyboardShouldPersistTaps="handled">
        <View style={{ ...sides(), paddingTop: expanded() + safeArea().top, paddingBottom: safeArea().bottom }}>
          {props.children}
        </View>
      </Scroll>
      <View
        style={{
          pointerEvents: "box-none",
          position: "absolute",
          left: 0,
          right: 0,
          top: 0,
          height: expanded() + safeArea().top,
          justifyContent: "flex-end",
          paddingLeft: 16 + safeArea().left,
          paddingRight: 16 + safeArea().right,
          // So that the title starts where the small bar ends, as Compose's.
          paddingBottom: props.subtitle ? (large() ? 20 : 16) : 12,
          backgroundColor: color(),
          translate: [0, up()],
        }}
      >
        <View style={{ opacity: scroll.interpolate({ inputRange: [0, range()], outputRange: [1, 0] }) }}>
          <M3EText role={large() ? "amountInput" : "pageTitle"} heading lines={1} style={REGULAR}>
            {props.title}
          </M3EText>
          <If when={props.subtitle}>
            <M3EText role={large() ? "cardTitle" : "label"} color={m3eColors().onSurfaceVariant} lines={1}>
              {props.subtitle}
            </M3EText>
          </If>
        </View>
      </View>
      <View
        style={{
          pointerEvents: "box-none",
          position: "absolute",
          left: 0,
          right: 0,
          top: 0,
          ...insets({}),
          backgroundColor: color(),
        }}
      >
        <View
          style={{
            pointerEvents: "box-none",
            height: HEIGHT,
            flexDirection: "row",
            alignItems: "center",
            paddingHorizontal: 4,
          }}
        >
          <If when={props.navigationIcon}>
            <View style={{ margin: 4 }}>{props.navigationIcon}</View>
          </If>
          {/* The page's title is the large one: this one is only drawn. */}
          <View
            accessible={false}
            importantForAccessibility="no-hide-descendants"
            style={{
              pointerEvents: "none",
              flex: 1,
              marginHorizontal: 12,
              opacity: small(),
            }}
          >
            <M3EText role="secondaryPageTitle" lines={1} style={REGULAR}>
              {props.title}
            </M3EText>
            <If when={props.subtitle}>
              <M3EText role="supportingLabel" color={m3eColors().onSurfaceVariant} lines={1}>
                {props.subtitle}
              </M3EText>
            </If>
          </View>
          <Actions {...props} />
        </View>
      </View>
    </View>
  );
}
