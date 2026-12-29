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

import { type InputRef, type JSX, signal, View, type ViewRef } from "nsh";
import { Input, type InputProps } from "nsh/base";
import { M3EText } from "../primitives/text";
import { disabledContent, m3eColors, M3EMotion, M3ERadius, m3eTransition, M3ETypography } from "../theme/theme";

/** A text field with its label above it and a line of help, or of what is wrong, under it. */
export function M3EInputField(props: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  placeholder?: string;
  help?: string;
  /** What is wrong with the value. It takes the place of `help`. */
  error?: string | null;
  disabled?: boolean;
  multiline?: boolean;
  masked?: boolean;
  keyboardType?: InputProps["keyboardType"];
  returnKeyType?: InputProps["returnKeyType"];
  onSubmit?: () => void;
  ref?: (input: InputRef) => void;
}): JSX.Element {
  const line = signal<ViewRef>();
  const message = () => props.error ?? props.help;
  const accent = () =>
    props.disabled ? disabledContent() : props.error ? m3eColors().error : m3eColors().onSurfaceVariant;
  return (
    <View>
      {/* The field says it, as its name. */}
      <View accessible={false} importantForAccessibility="no-hide-descendants" style={{ marginBottom: 6 }}>
        <M3EText role="supportingLabel" color={accent()}>
          {props.label}
        </M3EText>
      </View>
      <Input
        ref={props.ref}
        value={props.value}
        onChange={({ value }) => props.onChange(value)}
        onSubmit={() => props.onSubmit?.()}
        placeholder={props.placeholder}
        disabled={props.disabled}
        multiline={props.multiline}
        masked={props.masked}
        keyboardType={props.keyboardType}
        returnKeyType={props.returnKeyType}
        accessibilityLabel={props.label}
        accessibilityState={{ invalid: !!props.error }}
        accessibilityDescribedBy={message() ? (line() ?? null) : null}
        style={{
          ...M3ETypography.body,
          minHeight: 56,
          borderRadius: M3ERadius.tile,
          // Always 2 points, so that the text stays put as the field is focused.
          borderWidth: 2,
          borderColor: props.error ? m3eColors().error : "transparent",
          paddingHorizontal: 14,
          paddingVertical: props.multiline ? 14 : 0,
          backgroundColor: m3eColors().surfaceContainerHigh,
          color: props.disabled ? disabledContent() : m3eColors().onSurface,
          placeholderColor: props.disabled ? disabledContent() : m3eColors().onSurfaceVariant,
          caretColor: props.error ? m3eColors().error : m3eColors().primary,
          ...m3eTransition("border-color", M3EMotion.fastEffects),
        }}
        focusStyle={{ borderColor: props.error ? m3eColors().error : m3eColors().primary }}
      />
      <If when={message()}>
        <View ref={line} style={{ marginTop: 4 }}>
          <M3EText role="supporting" color={accent()}>
            {message()}
          </M3EText>
        </View>
      </If>
    </View>
  );
}
