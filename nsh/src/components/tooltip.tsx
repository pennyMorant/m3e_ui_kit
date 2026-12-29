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
  type Bounds,
  cleanup,
  effect,
  type JSX,
  Overlay,
  type OverlayPosition,
  platform,
  signal,
  untracked,
  View,
  type ViewRef,
  type ViewStyle,
} from "nsh";
import { elevation, follow } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eColors, M3EMotion } from "../theme/theme";

/** How long one that is not persistent stays: Compose's `TooltipDuration`. */
const DURATION = 1500;

/**
 * Material's rich tooltip: a small card that explains `children`, with a
 * title and an action if you like. It shows under a mouse, or on a long
 * press, and goes after a moment; a `persistent` one stays until a press
 * elsewhere. A button takes its long presses itself: over one, on a phone,
 * show the tooltip from the app with `open`.
 */
export function M3ERichTooltip(props: {
  text: string;
  title?: string;
  /** An `M3EButton` with `variant="text"`, say. */
  action?: JSX.Element;
  persistent?: boolean;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  /** `"top"` by default. */
  placement?: "top" | "bottom" | "left" | "right";
  /** Where `children` sit in what is around: at the start by default, `{ alignSelf: "center" }`, say. */
  style?: ViewStyle;
  children?: JSX.Element;
}): JSX.Element {
  const anchor = signal<ViewRef>();
  const own = signal(false);
  const stays = () => props.persistent || !!props.action;
  const open = () => props.open ?? own();
  const place = signal<OverlayPosition | null>(null);
  const middle = signal<{ x: number; y: number } | null>(null);
  let timer: ReturnType<typeof setTimeout> | undefined;
  const change = (next: boolean) => {
    if (next === untracked(open)) return;
    own.set(next);
    props.onOpenChange?.(next);
  };
  // Opened by the app too, it goes after a moment.
  effect(() => {
    clearTimeout(timer);
    if (!open()) place.set(null);
    else if (!stays()) timer = setTimeout(() => change(false), DURATION);
  });
  cleanup(() => clearTimeout(timer));
  const opacity = follow(() => (open() && place() ? 1 : 0), M3EMotion.fastEffects);
  const scale = follow(() => (open() && place() ? 1 : 0.8), M3EMotion.fastSpatial);
  const positioned = async (at: OverlayPosition) => {
    const found = await anchor()?.measure();
    if (!found) return;
    const size: Bounds["size"] = found.bounds.size;
    middle.set({
      x: found.pagePosition.x + size.width / 2 - at.bounds.origin.x,
      y: found.pagePosition.y + size.height / 2 - at.bounds.origin.y,
    });
    place.set(at);
  };
  /** The caret's middle on the card's edge, towards the anchor. */
  const caret = () => {
    const at = place();
    const to = middle();
    if (!at || !to) return null;
    const { width, height } = at.bounds.size;
    const along = (value: number, size: number) => (size < 40 ? size / 2 : Math.min(size - 20, Math.max(20, value)));
    switch (at.placement) {
      case "top":
        return { left: along(to.x, width) - 6, top: height - 6 };
      case "bottom":
        return { left: along(to.x, width) - 6, top: -6 };
      case "left":
        return { left: width - 6, top: along(to.y, height) - 6 };
      case "right":
        return { left: -6, top: along(to.y, height) - 6 };
    }
  };
  return (
    <>
      <View
        ref={anchor}
        onLongPress={() => change(true)}
        onMouseEnter={platform.desktop ? () => change(true) : undefined}
        onMouseLeave={platform.desktop && !stays() ? () => change(false) : undefined}
        style={{ alignSelf: "flex-start", ...props.style }}
      >
        {props.children}
      </View>
      <If when={open()}>
        <Overlay
          anchor={anchor()}
          placement={props.placement ?? "top"}
          offset={8}
          margin={8}
          onPosition={positioned}
          onPressOutside={() => change(false)}
          onCancel={() => change(false)}
          style={{ maxWidth: 320, minWidth: 40, opacity, scale }}
        >
          <View
            style={{
              borderRadius: 12,
              paddingHorizontal: 16,
              minHeight: 24,
              // Compose places the first lines by their baselines.
              paddingTop: props.title ? 12 : props.action ? 9 : 4,
              paddingBottom: props.action ? 8 : props.title ? 16 : 4,
              backgroundColor: m3eColors().surfaceContainer,
              boxShadow: elevation[2],
            }}
          >
            <If when={props.title}>
              <M3EText role="listTitle" color={m3eColors().onSurfaceVariant} style={{ marginBottom: 4 }}>
                {props.title}
              </M3EText>
            </If>
            <M3EText color={m3eColors().onSurfaceVariant}>{props.text}</M3EText>
            <If when={props.action}>
              <View style={{ marginTop: 16, marginHorizontal: -12, alignItems: "flex-start" }}>{props.action}</View>
            </If>
          </View>
          {/* Over the card, so that its shadow does not darken it. */}
          <If when={caret()}>
            <View
              style={{
                position: "absolute",
                ...caret()!,
                width: 12,
                height: 12,
                borderRadius: 2,
                rotate: "45deg",
                backgroundColor: m3eColors().surfaceContainer,
              }}
            />
          </If>
        </Overlay>
      </If>
    </>
  );
}
