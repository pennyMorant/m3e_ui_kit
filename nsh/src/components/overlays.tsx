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
  colorScheme,
  effect,
  fontScale,
  type JSX,
  safeArea,
  Scroll,
  signal,
  View,
  type ViewStyle,
  windowSize,
} from "nsh";
import { Dialog, Sheet } from "nsh/base";
import { CircleBadge } from "../primitives/badge";
import { DIALOG_DIM } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors, M3ERadius, withAlpha } from "../theme/theme";
import { M3EButton } from "./button";

/** The dimming behind the kit's sheets. */
const scrim = () => withAlpha(m3eColors().scrim, colorScheme() === "dark" ? 0.56 : 0.36);

/** The width Android gives a dialog's window (`config_prefDialogWidth`), and Compose's 560 at the most. */
const dialogWidth = () => {
  const { width, height } = windowSize();
  const [short, long] = [Math.min(width, height), Math.max(width, height)];
  return short >= 600 ? 560 : long >= 640 && short >= 480 ? 440 : 320;
};

/**
 * A dialog's buttons: of equal widths side by side, or, where a label would not fit there on one line, one above the
 * other with the action on top, as Compose's `AlertDialog` stacks its own. Each is measured at its own width first.
 */
function DialogButtons(props: {
  /** What the buttons' widths follow: they are measured again when it changes. */
  labels: string;
  single: boolean;
  cancel: JSX.Element;
  confirm: JSX.Element;
}): JSX.Element {
  const gap = 10;
  const room = signal(0);
  const cancel = signal(0);
  const confirm = signal(0);
  let of = "";
  effect(() => {
    const now = `${props.labels}\n${fontScale()}`;
    if (now === of) return;
    of = now;
    cancel.set(0);
    confirm.set(0);
  });
  const measured = () => room() > 0 && confirm() > 0 && (cancel() > 0 || props.single);
  const stacked = () => measured() && (props.single || Math.max(cancel(), confirm()) > Math.floor((room() - gap) / 2));
  const place = (): ViewStyle => (stacked() ? {} : measured() ? { flex: 1 } : { flexShrink: 0 });
  return (
    <View
      onLayout={({ bounds }) => room.set(bounds.size.width)}
      style={{
        flexDirection: stacked() ? "column-reverse" : "row",
        alignItems: "stretch",
        alignSelf: "stretch",
        gap,
        marginTop: 24,
      }}
    >
      <If when={!props.single}>
        <View onLayout={({ bounds }) => measured() || cancel.set(bounds.size.width)} style={place()}>
          {props.cancel}
        </View>
      </If>
      <View onLayout={({ bounds }) => measured() || confirm.set(bounds.size.width)} style={place()}>
        {props.confirm}
      </View>
    </View>
  );
}

/** Asks before an action. Either button closes it, as Escape, back and a press outside do. */
export function M3EConfirmDialog(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  message: string;
  /** The action's verb. */
  confirmLabel: string;
  onConfirm: () => void;
  /** "Cancel" in the app's language by default; `null` for a single button. */
  cancelLabel?: string | null;
  /** The action destroys something: the button is `error`. */
  destructive?: boolean;
  /** A 24-point icon, drawn in the colour it is given. */
  icon?: (color: string) => JSX.Element;
}): JSX.Element {
  const cancelLabel = () => (props.cancelLabel === undefined ? m3eString("cancel") : props.cancelLabel);
  return (
    <Dialog
      open={props.open}
      onOpenChange={({ open }) => props.onOpenChange(open)}
      role="alertdialog"
      accessibilityLabel={props.title}
      accessibilityDescription={props.message}
      animation="fade"
      android={{ statusBarTranslucent: true }}
      backdropStyle={{ backgroundColor: DIALOG_DIM }}
      style={{
        margin: "auto",
        width: dialogWidth(),
        maxWidth: "92%",
        maxHeight: "88%",
        padding: 24,
        alignItems: "center",
        borderRadius: M3ERadius.dialog,
        backgroundColor: m3eColors().surfaceContainer,
      }}
    >
      <If when={props.icon}>
        {(icon) => (
          <View style={{ marginBottom: 16 }}>
            <CircleBadge
              container={props.destructive ? m3eColors().errorContainer : m3eColors().secondaryContainer}
              content={props.destructive ? m3eColors().onErrorContainer : m3eColors().onSecondaryContainer}
              icon={icon()}
            />
          </View>
        )}
      </If>
      <M3EText role="secondaryPageTitle" heading style={{ textAlign: "center" }}>
        {props.title}
      </M3EText>
      <Scroll style={{ flexGrow: 0, flexShrink: 1, alignSelf: "stretch", marginTop: 10 }}>
        <M3EText color={m3eColors().onSurfaceVariant} style={{ textAlign: "center" }}>
          {props.message}
        </M3EText>
      </Scroll>
      <DialogButtons
        labels={`${cancelLabel() ?? ""}\n${props.confirmLabel}`}
        single={!cancelLabel()}
        cancel={
          <M3EButton
            variant="tonal"
            label={cancelLabel() ?? ""}
            haptic="selection"
            height={46}
            onPress={() => props.onOpenChange(false)}
          />
        }
        confirm={
          <M3EButton
            label={props.confirmLabel}
            destructive={props.destructive}
            haptic={props.destructive ? "medium" : "light"}
            height={46}
            onPress={() => {
              props.onOpenChange(false);
              props.onConfirm();
            }}
          />
        }
      />
    </Dialog>
  );
}

/** Material's modal bottom sheet: a handle, a title and the content, as tall as it is. A swipe down, back and a press outside close it. */
export function M3EBottomSheet(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  subtitle?: string;
  children?: JSX.Element;
}): JSX.Element {
  return (
    <Sheet
      open={props.open}
      onOpenChange={({ open }) => props.onOpenChange(open)}
      side="bottom"
      closeOnSwipe
      accessibilityLabel={props.title}
      backdropStyle={{ backgroundColor: scrim() }}
      popupStyle={{
        width: "100%",
        maxWidth: 640,
        maxHeight: "92%",
        alignSelf: "center",
        borderTopLeftRadius: 28,
        borderTopRightRadius: 28,
        paddingHorizontal: 20,
        paddingBottom: 20 + safeArea().bottom,
        backgroundColor: m3eColors().surfaceContainer,
      }}
    >
      <View
        style={{
          alignSelf: "center",
          width: 32,
          height: 4,
          marginVertical: 22,
          borderRadius: 2,
          backgroundColor: withAlpha(m3eColors().onSurfaceVariant, 0.36),
        }}
      />
      <M3EText role="sectionTitle" heading>
        {props.title}
      </M3EText>
      <If when={props.subtitle}>
        <M3EText color={m3eColors().onSurfaceVariant} style={{ marginTop: 4 }}>
          {props.subtitle}
        </M3EText>
      </If>
      {/* Content taller than the sheet: a `Scroll` in it takes what room there is. */}
      <View style={{ marginTop: 16, flexShrink: 1 }}>{props.children}</View>
    </Sheet>
  );
}
