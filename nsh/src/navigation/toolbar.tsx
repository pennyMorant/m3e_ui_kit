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

import { type JSX, View } from "nsh";
import { Button, Toolbar } from "nsh/base";
import { animateNextLayout, elevation, type M3ETinted, stateStyles } from "../primitives/look";
import { m3eColors, M3EMotion, m3eTransition } from "../theme/theme";
import { M3EIconButton } from "../components/icon-button";

/** A tool of an `M3EFloatingToolbar`. */
export interface M3EToolbarItem {
  readonly label: string;
  /** A 24-point icon, drawn in the colour it is given. */
  readonly icon: M3ETinted;
  readonly selected?: boolean;
  readonly disabled?: boolean;
  /** Shown only while the toolbar is expanded. */
  readonly secondary?: boolean;
  readonly onPress: () => void;
}

/**
 * Material 3 Expressive's floating toolbar: a capsule of tools over the
 * page, in a row or, `vertical`, in a column, with a FAB beside it if you
 * like. While it is not `expanded` it keeps only its main tools.
 */
export function M3EFloatingToolbar(props: {
  items: readonly M3EToolbarItem[];
  /** What the tools are for, for screen readers. */
  accessibilityLabel: string;
  vertical?: boolean;
  /** `true` by default. */
  expanded?: boolean;
  /** The primary colours, to stand out more. */
  vibrant?: boolean;
  /** A button beside it: 56 points, and 80 while the toolbar is collapsed. */
  fab?: { readonly label: string; readonly icon: M3ETinted; readonly onPress: () => void };
}): JSX.Element {
  const expanded = () => props.expanded ?? true;
  const container = () => (props.vibrant ? m3eColors().primaryContainer : m3eColors().surfaceContainer);
  const shown = () => props.items.filter((item) => expanded() || !item.secondary);
  const fabColors = () =>
    props.vibrant
      ? { container: m3eColors().tertiaryContainer, content: m3eColors().onTertiaryContainer }
      : { container: m3eColors().secondaryContainer, content: m3eColors().onSecondaryContainer };
  const fabStates = () => stateStyles(fabColors().container, fabColors().content);
  const direction = () => (props.vertical ? "column" : "row");
  return (
    <View style={{ flexDirection: direction(), alignItems: "center", alignSelf: "center", gap: 8 }}>
      <Toolbar
        accessibilityLabel={props.accessibilityLabel}
        style={{
          flexDirection: direction(),
          alignItems: "center",
          ...(props.vertical ? { width: 64, paddingVertical: 8 } : { height: 64, paddingHorizontal: 8 }),
          borderRadius: 32,
          backgroundColor: container(),
          // Level with the page, but for one with a button beside it.
          boxShadow: props.fab ? elevation[1] : "none",
        }}
      >
        <Each of={shown()} key={(item) => item.label}>
          {(item) => (
            <M3EIconButton
              icon={(color) =>
                item().icon(
                  props.vibrant && !item().disabled
                    ? item().selected
                      ? m3eColors().onSurface
                      : m3eColors().onPrimaryContainer
                    : item().selected && !item().disabled
                      ? m3eColors().onSecondaryContainer
                      : item().disabled
                        ? color
                        : m3eColors().onSurface,
                )
              }
              accessibilityLabel={item().label}
              selected={item().selected}
              disabled={item().disabled}
              onPress={() => item().onPress()}
              style={{
                margin: 4,
                ...(item().selected
                  ? { backgroundColor: props.vibrant ? m3eColors().surfaceContainer : m3eColors().secondaryContainer }
                  : {}),
              }}
            />
          )}
        </Each>
      </Toolbar>
      <If when={props.fab}>
        {(fab) => (
          <Button
            accessibilityLabel={fab().label}
            onPress={() => fab().onPress()}
            style={{
              width: expanded() ? 56 : 80,
              height: expanded() ? 56 : 80,
              borderRadius: expanded() ? 16 : 20,
              alignItems: "center",
              justifyContent: "center",
              backgroundColor: fabColors().container,
              boxShadow: elevation[2],
              ...m3eTransition("border-radius, background-color", M3EMotion.fastSpatial),
            }}
            hoverStyle={fabStates().hoverStyle}
            focusVisibleStyle={fabStates().focusVisibleStyle}
            activeStyle={fabStates().activeStyle}
          >
            {fab().icon(fabColors().content)}
          </Button>
        )}
      </If>
    </View>
  );
}

/** Springs a toolbar between its two sizes: call it right before the change of `expanded`. */
export const animateM3EToolbar = (): void => animateNextLayout(M3EMotion.fastSpatial);
