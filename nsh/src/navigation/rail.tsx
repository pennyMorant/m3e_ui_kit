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

import { type JSX, safeArea, Scroll, View, type ViewStyle, windowSize } from "nsh";
import { Sheet, Tabs } from "nsh/base";
import { direction } from "../primitives/direction";
import { animateNextLayout } from "../primitives/look";
import { m3eColors, M3EMotion, withAlpha } from "../theme/theme";
import type { M3ENavigationProps } from "./destination";
import { M3ENavBar, type M3EShellNavBarStyle, NavigationItem } from "./nav-bar";

interface RailProps extends M3ENavigationProps {
  /** What is above the destinations: a menu button, a FAB. */
  header?: JSX.Element;
}

function RailContent(props: RailProps & { expanded: boolean }): JSX.Element {
  return (
    <Scroll style={{ flex: 1 }}>
      <View style={{ paddingTop: 44 + safeArea().top, paddingBottom: 16 + safeArea().bottom }}>
        <If when={props.header}>
          <View
            style={{ marginBottom: 40, paddingHorizontal: 20, alignItems: props.expanded ? "flex-start" : "center" }}
          >
            {props.header}
          </View>
        </If>
        <Tabs orientation="vertical" style={{ gap: props.expanded ? 0 : 4 }}>
          <Each of={props.destinations} key={(_, index) => index}>
            {(_, index) => (
              <NavigationItem
                destinations={props.destinations}
                at={index()}
                selected={index() === props.index}
                onPress={() => props.onSelect(index())}
                beside={props.expanded}
                height={56}
                style={
                  props.expanded
                    ? { alignSelf: "flex-start", marginHorizontal: 20 }
                    : { minHeight: 64, paddingVertical: 6 }
                }
              />
            )}
          </Each>
        </Tabs>
      </View>
    </Scroll>
  );
}

/** Material's Expressive navigation rail, along the side of a wide window: icons over their labels, or beside them once `expanded`. */
export function M3EWideNavigationRail(props: RailProps & { expanded?: boolean }): JSX.Element {
  const expanded = () => props.expanded ?? false;
  const size = (): ViewStyle => (expanded() ? { minWidth: 220, maxWidth: 360 } : { width: 96 });
  return (
    <View style={{ ...size(), flexShrink: 0, backgroundColor: m3eColors().surface }}>
      <RailContent {...props} expanded={expanded()} />
    </View>
  );
}

/** Springs a rail between its two widths: call it right before the change of `expanded`. */
export const animateM3ERail = (): void => animateNextLayout(M3EMotion.defaultSpatial);

/** The rail expanded over the page, for a window with no room for it: it closes on a choice, a press outside and back. */
export function M3EModalWideNavigationRail(
  props: RailProps & {
    open: boolean;
    onOpenChange: (open: boolean) => void;
    /** What it is, for screen readers. */
    accessibilityLabel: string;
  },
): JSX.Element {
  const { rtl, probe } = direction();
  const sheet = (
    <Sheet
      open={props.open}
      onOpenChange={({ open }) => props.onOpenChange(open)}
      side={rtl() ? "right" : "left"}
      accessibilityLabel={props.accessibilityLabel}
      backdropStyle={{ backgroundColor: withAlpha(m3eColors().scrim, 0.32) }}
      popupStyle={{
        height: "100%",
        minWidth: 220,
        maxWidth: 360,
        borderTopEndRadius: 16,
        borderBottomEndRadius: 16,
        backgroundColor: m3eColors().surfaceContainer,
      }}
    >
      <RailContent
        {...props}
        expanded
        onSelect={(index) => {
          props.onSelect(index);
          props.onOpenChange(false);
        }}
      />
    </Sheet>
  );
  return (
    <>
      {probe}
      {sheet}
    </>
  );
}

/**
 * A page with the navigation its window calls for, as Compose's
 * `NavigationSuiteScaffold` chooses it: a bar at the bottom of a narrow or
 * a low window, the kit's floating one or Material's, and a rail beside a
 * larger one.
 */
export function M3ENavigationSuiteScaffold(
  props: M3ENavigationProps & {
    /** The bar's kind: `"floating"` by default. */
    variant?: "floating" | "standard";
    /** The floating bar's look and switches. */
    floatingStyle?: M3EShellNavBarStyle;
    /** Above the rail's destinations. */
    railHeader?: JSX.Element;
    railExpanded?: boolean;
    children?: JSX.Element;
  },
): JSX.Element {
  const rail = () => windowSize().width >= 600 && windowSize().height >= 480;
  const floating = () => !rail() && props.variant !== "standard";
  return (
    <View style={{ flex: 1, flexDirection: rail() ? "row" : "column", backgroundColor: m3eColors().surface }}>
      <If when={rail()}>
        <M3EWideNavigationRail
          destinations={props.destinations}
          index={props.index}
          onSelect={props.onSelect}
          header={props.railHeader}
          expanded={props.railExpanded}
        />
      </If>
      <View style={{ flex: 1 }}>{props.children}</View>
      <If when={!rail()}>
        <View
          style={
            floating()
              ? {
                  pointerEvents: "box-none",
                  position: "absolute",
                  left: 16,
                  right: 16,
                  bottom: 16 + safeArea().bottom,
                  alignItems: "center",
                }
              : {}
          }
        >
          <M3ENavBar
            variant={props.variant}
            floatingStyle={props.floatingStyle}
            destinations={props.destinations}
            index={props.index}
            onSelect={props.onSelect}
          />
        </View>
      </If>
    </View>
  );
}
