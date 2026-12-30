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

import { colorScheme, type JSX, keyboardFrame, safeArea, View, windowSize } from "nsh";
import { Dialog } from "nsh/base";
import { m3eString } from "../theme/strings";
import { m3eColors, withAlpha } from "../theme/theme";
import { M3EButton } from "./button";

/** The dialog around a date or a time picker: Compose's `DatePickerDialog` and `TimePickerDialog`. */
export function PickerDialog(props: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** For screen readers. */
  label: string;
  /** Whether what is picked can be taken. */
  complete: boolean;
  onConfirm: () => void;
  /** At the start of the buttons' row. */
  extra?: JSX.Element;
  children?: JSX.Element;
}): JSX.Element {
  return (
    <Dialog
      open={props.open}
      onOpenChange={({ open }) => props.onOpenChange(open)}
      accessibilityLabel={props.label}
      animation="fade"
      android={{ statusBarTranslucent: true }}
      backdropStyle={{ backgroundColor: withAlpha(m3eColors().scrim, colorScheme() === "dark" ? 0.56 : 0.36) }}
      style={{
        margin: "auto",
        // Right above the keyboard while there is one, its buttons in sight.
        ...(keyboardFrame().height
          ? {
              marginBottom: keyboardFrame().height + 12,
              maxHeight: windowSize().height - keyboardFrame().height - safeArea().top - 24,
            }
          : { maxHeight: "94%" }),
        width: "92%",
        maxWidth: 360,
        overflow: "hidden",
        borderRadius: 28,
        backgroundColor: m3eColors().surfaceContainerHigh,
      }}
    >
      {props.children}
      <View
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: 8,
          paddingStart: 12,
          paddingEnd: 12,
          paddingBottom: 12,
        }}
      >
        {props.extra}
        <View style={{ flex: 1 }} />
        <M3EButton
          variant="text"
          haptic="selection"
          label={m3eString("cancel")}
          onPress={() => props.onOpenChange(false)}
        />
        <M3EButton
          variant="text"
          label={m3eString("ok")}
          disabled={!props.complete}
          onPress={() => {
            props.onOpenChange(false);
            props.onConfirm();
          }}
        />
      </View>
    </Dialog>
  );
}
