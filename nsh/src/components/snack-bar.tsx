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

import { cleanup, type JSX, keyboardFrame, reduceMotion, safeArea, signal, untracked, View } from "nsh";
import { Button } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { elevation, follow, type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eColors, M3EMotion } from "../theme/theme";

export interface M3ESnackBar {
  message: string;
  /** An 18-point icon, drawn in the colour it is given. */
  icon?: M3ETinted;
  /** A button that undoes or shows what the message says. */
  actionLabel?: string;
}

/** The kit's snack bar itself. Show one with `showM3ESnackBar`. */
export function M3EFloatingSnackBar(props: M3ESnackBar & { onAction?: () => void }): JSX.Element {
  return (
    <View
      role="status"
      accessibilityLiveRegion="polite"
      style={{
        flexDirection: "row",
        alignItems: "center",
        borderRadius: 20,
        paddingStart: 16,
        paddingEnd: props.actionLabel ? 8 : 16,
        paddingVertical: 12,
        backgroundColor: m3eColors().inverseSurface,
        boxShadow: elevation[2],
      }}
    >
      <If when={props.icon}>
        <View style={{ marginEnd: 10 }}>{props.icon ? props.icon(m3eColors().inversePrimary) : null}</View>
      </If>
      <M3EText color={m3eColors().inverseOnSurface} style={{ flex: 1 }}>
        {props.message}
      </M3EText>
      <If when={props.actionLabel}>
        <Button
          onPress={() => {
            M3EHaptics.selection();
            props.onAction?.();
          }}
          hitSlop={4}
          style={{ minHeight: 40, justifyContent: "center", paddingHorizontal: 12, borderRadius: 20 }}
          {...stateStyles(null, m3eColors().inversePrimary)}
        >
          <M3EText role="actionLabel" color={m3eColors().inversePrimary}>
            {props.actionLabel}
          </M3EText>
        </Button>
      </If>
    </View>
  );
}

interface Entry extends M3ESnackBar {
  duration: number | null;
  end: (result: "action" | "dismissed") => void;
}

const queue: Entry[] = [];
const current = signal<Entry | null>(null);
const hosts = signal<readonly object[]>([]);

function next(): void {
  current.set(queue.shift() ?? null);
}

/**
 * Shows a snack bar in the page's `M3ESnackBarHost`, after those already
 * waiting, and resolves with how it ended: `"action"` when its button was
 * pressed. It goes by itself after `duration` milliseconds, 4000 by
 * default; one with an action stays until then unless it has a `duration`.
 */
export function showM3ESnackBar(options: M3ESnackBar & { duration?: number }): Promise<"action" | "dismissed"> {
  return new Promise((resolve) => {
    const entry: Entry = {
      ...options,
      duration: options.duration ?? (options.actionLabel ? null : 4000),
      end: (result) => {
        if (untracked(current) !== entry) return;
        resolve(result);
        next();
      },
    };
    queue.push(entry);
    if (!untracked(current)) next();
  });
}

/** Puts away the snack bar that shows, if any. */
export function dismissM3ESnackBar(): void {
  untracked(current)?.end("dismissed");
}

function Shown(props: { entry: Entry }): JSX.Element {
  const entry = props.entry;
  const shown = signal(false);
  const opacity = follow(() => (shown() ? 1 : 0), M3EMotion.fastEffects);
  const scale = follow(() => (shown() ? 1 : 0.8), M3EMotion.fastSpatial);
  shown.set(true);
  const id = entry.duration === null ? undefined : setTimeout(() => leave("dismissed"), entry.duration);
  const leave = (result: "action" | "dismissed") => {
    if (!untracked(shown)) return;
    shown.set(false);
    setTimeout(() => entry.end(result), reduceMotion() ? 0 : 150);
  };
  cleanup(() => clearTimeout(id));
  return (
    <View style={{ opacity, scale }}>
      <M3EFloatingSnackBar
        message={entry.message}
        icon={entry.icon}
        actionLabel={entry.actionLabel}
        onAction={() => leave("action")}
      />
    </View>
  );
}

/** Where the snack bars of `showM3ESnackBar` show: over the bottom of its children. Put it around the app, or a page. */
export function M3ESnackBarHost(props: {
  /** The room under them: 96 by default, clear of the kit's floating bar. */
  bottomClearance?: number;
  children?: JSX.Element;
}): JSX.Element {
  // The last one on the screen has them.
  const me = {};
  hosts.update((all) => [...all, me]);
  cleanup(() => hosts.update((all) => all.filter((host) => host !== me)));
  const mine = () => hosts().at(-1) === me;
  const keyboard = () => keyboardFrame().height;
  return (
    <View style={{ flex: 1 }}>
      {props.children}
      <View
        style={{
          pointerEvents: "box-none",
          position: "absolute",
          left: 16,
          right: 16,
          bottom: keyboard() > safeArea().bottom ? keyboard() + 16 : safeArea().bottom + (props.bottomClearance ?? 96),
        }}
      >
        {mine() && current() ? <Shown entry={current()!} /> : null}
      </View>
    </View>
  );
}
