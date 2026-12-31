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
  createAnimatedValue,
  effect,
  type InputRef,
  type JSX,
  keyboardFrame,
  reduceMotion,
  safeArea,
  signal,
  untracked,
  View,
  type ViewRef,
  type ViewStyle,
  windowSize,
} from "nsh";
import { Button, Dialog, Input } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { animateNextLayout, elevation, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors, M3EMotion, M3ETypography, withAlpha } from "../theme/theme";
import { M3EIconButton } from "./icon-button";

const HEIGHT = 56;
/** The time the bar takes to go back to its place, before its page goes. */
const CLOSING = 320;

/**
 * Material's search bar that opens into a search of its own: a press takes
 * the bar to the top of the window, with the keyboard, and `children`,
 * suggestions or results, come under it. In a wide window it stays where it
 * is, and they drop down from it. Compose's `SearchBar` with
 * `ExpandedFullScreenContainedSearchBar` and `ExpandedDockedSearchBarWithGap`.
 */
export function M3ESearchView(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  query: string;
  onChange: (query: string) => void;
  /** The keyboard's search key. The search stays open. */
  onSearch?: (query: string) => void;
  /** "Search..." in the app's language by default. */
  placeholder?: string;
  /** At the end of the closed bar: an account's picture, a button. */
  trailing?: JSX.Element;
  style?: ViewStyle;
  /** What has been found, or can be searched for: usually a `Scroll` with `keyboardShouldPersistTaps="handled"`. */
  children?: JSX.Element;
}): JSX.Element {
  let bar: ViewRef | undefined;
  let input: InputRef | undefined;
  const placeholder = () => props.placeholder ?? m3eString("search");
  /** Where the closed bar is, in the window. */
  const home = signal({ x: 0, y: 0, width: 0 });
  /** Whether the search's layer is there: also on its way out. */
  const present = signal(false);
  /** Whether the layer has taken the bar's place. */
  const covered = signal(false);
  const expanded = signal(false);
  const shown = createAnimatedValue(0);
  /** The content's opacity: it comes after the page, and is the first to go. */
  const filled = createAnimatedValue(0);
  // A phone on its side has no room for it above the keyboard.
  const docked = () => windowSize().width >= 600 && windowSize().height >= 480;
  /** Whether the bar has been laid out, and the layer is up. */
  const laidOut = signal(false);
  let up = false;
  let turn = 0;

  const find = async () => {
    const at = await bar?.measure();
    if (at) home.set({ x: at.pagePosition.x, y: at.pagePosition.y, width: at.bounds.size.width });
  };
  const show = async () => {
    const mine = ++turn;
    // Back while it was still on its way out: the layer is there.
    if (up) {
      arrive();
      return;
    }
    await find();
    if (mine === turn) present.set(true);
  };
  /** The layer is up, with the bar where the closed one was: now it moves. */
  const arrive = () => {
    up = true;
    if (!untracked(() => props.open)) return;
    covered.set(true);
    if (!untracked(docked)) animateNextLayout(M3EMotion.fastSpatial);
    expanded.set(true);
    if (reduceMotion()) {
      shown.set(1);
      filled.set(1);
    } else {
      shown.spring(1, M3EMotion.defaultEffects);
      filled.timing(1, { duration: 100, delay: 50, easing: "easeIn" });
    }
    input?.focus();
  };
  const leave = () => {
    const mine = ++turn;
    if (!untracked(present)) return;
    input?.blur();
    const gone = () => {
      if (mine !== turn) return;
      up = false;
      covered.set(false);
      present.set(false);
    };
    if (!untracked(docked)) animateNextLayout(M3EMotion.fastSpatial);
    expanded.set(false);
    if (reduceMotion()) {
      shown.set(0);
      filled.set(0);
      gone();
      return;
    }
    shown.spring(0, M3EMotion.slowEffects);
    filled.timing(0, { duration: 100, easing: "easeOut" });
    setTimeout(gone, CLOSING);
  };
  effect(() => {
    if (!props.open) untracked(leave);
    else if (laidOut()) void untracked(show);
  });
  effect(() => {
    // The window has turned, or changed its size: the bar is elsewhere.
    windowSize();
    if (untracked(present)) requestAnimationFrame(() => void find());
  });

  const surface = (): ViewStyle => ({
    flexDirection: "row",
    alignItems: "center",
    height: HEIGHT,
    borderRadius: HEIGHT / 2,
    backgroundColor: m3eColors().surfaceContainerHigh,
  });
  const quiet = () => m3eColors().onSurfaceVariant;
  const top = () => safeArea().top + 4;
  /** Where the bar of the layer is: over the closed one, or at the window's top. */
  const place = (): ViewStyle =>
    expanded() && !docked()
      ? { left: 8 + safeArea().left, top: top(), width: windowSize().width - 16 - safeArea().left - safeArea().right }
      : { left: home().x, top: home().y, width: home().width };
  const under = () => home().y + HEIGHT + 2;
  const panel = (): ViewStyle =>
    docked()
      ? {
          left: home().x,
          top: under(),
          width: home().width,
          // Half of the window, and above its edge and the keyboard, as long as that leaves some rows.
          height: Math.max(
            keyboardFrame().height ? 120 : 240,
            Math.min(windowSize().height / 2, windowSize().height - keyboardFrame().height - under() - 16),
          ),
          borderRadius: 12,
          overflow: "hidden",
          backgroundColor: m3eColors().surfaceContainerHigh,
          boxShadow: elevation[2],
        }
      : {
          left: safeArea().left,
          right: safeArea().right,
          top: top() + HEIGHT + 8,
          bottom: 0,
          paddingBottom: "env(keyboard-inset-height)",
        };
  return (
    <View ref={bar} onLayout={() => laidOut.set(true)} style={{ opacity: covered() ? 0 : 1, ...props.style }}>
      <View style={surface()}>
        <Button
          onPress={() => {
            M3EHaptics.selection();
            props.onOpenChange(true);
          }}
          role="search"
          expanded={props.open}
          accessibilityLabel={props.query ? `${placeholder()}, ${props.query}` : placeholder()}
          style={{
            flex: 1,
            height: HEIGHT,
            flexDirection: "row",
            alignItems: "center",
            gap: 16,
            paddingStart: 16,
            paddingEnd: 16,
            borderRadius: HEIGHT / 2,
          }}
          {...stateStyles(null, m3eColors().onSurface)}
        >
          <M3EIcon name="search" color={m3eColors().onSurface} />
          <M3EText
            role="prominentBody"
            lines={1}
            color={props.query ? m3eColors().onSurface : quiet()}
            style={{ flex: 1 }}
          >
            {props.query || placeholder()}
          </M3EText>
        </Button>
        <If when={props.trailing}>
          <View style={{ paddingEnd: 8 }}>{props.trailing}</View>
        </If>
      </View>
      <Dialog
        open={present()}
        animation="none"
        android={{ statusBarTranslucent: true }}
        closeOnEscape={false}
        closeOnBackdropPress={false}
        closeOnSwipe={false}
        onCancel={() => props.onOpenChange(false)}
        onOpen={arrive}
        accessibilityLabel={placeholder()}
        style={{ flex: 1, backgroundColor: "transparent" }}
      >
        <View
          accessible={false}
          onPress={docked() ? () => props.onOpenChange(false) : undefined}
          style={{
            position: "absolute",
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            opacity: shown,
            backgroundColor: docked() ? withAlpha(m3eColors().scrim, 0.32) : m3eColors().surfaceContainerLow,
          }}
        />
        <View style={{ position: "absolute", ...place() }}>
          <View style={surface()}>
            <M3EIconButton
              accessibilityLabel={m3eString("back")}
              icon={() => (
                <View>
                  <View class="rtl:-scale-x-100" style={{ opacity: shown }}>
                    <M3EIcon name="arrowBack" color={m3eColors().onSurface} />
                  </View>
                  {/* The closed bar's, which it turns into and back. */}
                  <View
                    style={{
                      position: "absolute",
                      left: 0,
                      top: 0,
                      opacity: shown.interpolate({ inputRange: [0, 1], outputRange: [1, 0] }),
                    }}
                  >
                    <M3EIcon name="search" color={m3eColors().onSurface} />
                  </View>
                </View>
              )}
              onPress={() => {
                M3EHaptics.selection();
                props.onOpenChange(false);
              }}
              style={{ marginStart: 8 }}
            />
            <Input
              ref={input}
              value={props.query}
              onChange={({ value }) => {
                // What the field says on its way out is not over what has just been chosen.
                if (props.open) props.onChange(value);
              }}
              onSubmit={({ text }) => {
                input?.blur();
                props.onSearch?.(text);
              }}
              placeholder={placeholder()}
              accessibilityLabel={placeholder()}
              returnKeyType="search"
              autoCapitalize="none"
              // A word corrected as a result is pressed would take the result away.
              autoCorrect={false}
              style={{
                ...M3ETypography.prominentBody,
                // iOS would go by the text's own language, and leave it across the field from its icon.
                textAlign: "start",
                flex: 1,
                height: "100%",
                marginStart: 8,
                marginEnd: 16,
                color: m3eColors().onSurface,
                placeholderColor: quiet(),
                caretColor: m3eColors().primary,
              }}
            />
            <If when={props.query}>
              <M3EIconButton
                accessibilityLabel={m3eString("clear")}
                icon={(color) => <M3EIcon name="close" color={color} />}
                onPress={() => {
                  M3EHaptics.selection();
                  props.onChange("");
                  input?.focus();
                }}
                style={{ marginEnd: 8 }}
              />
            </If>
          </View>
        </View>
        <View style={{ position: "absolute", ...panel(), opacity: filled }}>{props.children}</View>
      </Dialog>
    </View>
  );
}
