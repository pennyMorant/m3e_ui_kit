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

import { type InputRef, type JSX, locale, signal, Text, View, type ViewRef, type ViewStyle } from "nsh";
import { Button, Input, type InputProps } from "nsh/base";
import { M3EHaptics } from "../primitives/haptics";
import { M3EIcon } from "../primitives/icons";
import { type M3ETinted, stateStyles } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import {
  disabledContent,
  m3eColors,
  M3EMotion,
  M3ERadius,
  m3eTransition,
  M3ETypography,
  withAlpha,
} from "../theme/theme";

/** Where a field's icon sits: 24 points, 14 from the field's edge. */
const iconBox: ViewStyle = {
  position: "absolute",
  top: 0,
  bottom: 0,
  width: 52,
  alignItems: "center",
  justifyContent: "center",
};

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
  /** `"filled"` by default; `"outlined"` shows on any surface. */
  variant?: "filled" | "outlined";
  multiline?: boolean;
  masked?: boolean;
  /** A 24-point icon at the field's start, drawn in the colour it is given. It only decorates. */
  leadingIcon?: M3ETinted;
  /** What is at the field's end: a 24-point icon, or an `M3EIconButton` that does something, such as showing what is masked. */
  trailingIcon?: M3ETinted;
  keyboardType?: InputProps["keyboardType"];
  returnKeyType?: InputProps["returnKeyType"];
  /** What the field is for, such as `"current-password"`, so that a password manager can fill it. */
  autoComplete?: InputProps["autoComplete"];
  onSubmit?: () => void;
  ref?: (input: InputRef) => void;
}): JSX.Element {
  const line = signal<ViewRef>();
  const message = () => props.error ?? props.help;
  const outlined = () => props.variant === "outlined";
  // Compose's: 1 around an outlined field or one in error, and 2 as it is focused.
  const border = () => (outlined() || props.error ? 1 : 2);
  /** From the field's edge to its text, less the border: 16, or 52 past an icon. */
  const pad = (icon: boolean, border: number) => (icon ? 52 : 16) - border;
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
      <View>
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
          autoComplete={props.autoComplete}
          accessibilityLabel={props.label}
          accessibilityState={{ invalid: !!props.error }}
          accessibilityDescribedBy={message() ? (line() ?? null) : null}
          style={{
            ...M3ETypography.body,
            // iOS would go by the text's own language, not the layout's side as Android.
            textAlign: "start",
            minHeight: 56,
            borderRadius: M3ERadius.tile,
            // The border and the padding are 16 together, so that the text stays put as the field is focused.
            borderWidth: border(),
            borderColor: props.error
              ? m3eColors().error
              : !outlined()
                ? "transparent"
                : props.disabled
                  ? withAlpha(m3eColors().onSurface, 0.12)
                  : m3eColors().outline,
            paddingStart: pad(!!props.leadingIcon, border()),
            paddingEnd: pad(!!props.trailingIcon, border()),
            paddingVertical: props.multiline ? 16 - border() : 0,
            backgroundColor: outlined() ? "transparent" : m3eColors().surfaceContainerHigh,
            color: props.disabled ? disabledContent() : m3eColors().onSurface,
            placeholderColor: props.disabled ? disabledContent() : m3eColors().onSurfaceVariant,
            caretColor: props.error ? m3eColors().error : m3eColors().primary,
            ...m3eTransition("border-color", M3EMotion.fastEffects),
          }}
          focusStyle={{
            borderColor: props.error ? m3eColors().error : m3eColors().primary,
            borderWidth: 2,
            paddingStart: pad(!!props.leadingIcon, 2),
            paddingEnd: pad(!!props.trailingIcon, 2),
            paddingVertical: props.multiline ? 14 : 0,
          }}
        />
        <If when={props.leadingIcon}>
          {(icon) => (
            <View
              accessible={false}
              importantForAccessibility="no-hide-descendants"
              style={{ ...iconBox, start: 0, pointerEvents: "none" }}
            >
              {icon()(props.disabled ? disabledContent() : m3eColors().onSurfaceVariant)}
            </View>
          )}
        </If>
        <If when={props.trailingIcon}>
          {(icon) => <View style={{ ...iconBox, end: 0, pointerEvents: "box-none" }}>{icon()(accent())}</View>}
        </If>
      </View>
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

const zero = () => new Intl.NumberFormat(locale(), { minimumFractionDigits: 2 }).format(0);

/** How far large text grows the amount, which is large already: about as far as Android and iOS grow text of its size. */
const AMOUNT_SCALE = 1.5;

/** A field for an amount of money: large tabular figures after the currency's symbol. */
export function M3EAmountField(props: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  /** `"$"` by default. */
  currencySymbol?: string;
  /** Zero as the app's language writes it by default: `"0.00"`. */
  placeholder?: string;
  /** What is wrong with the amount. */
  error?: string | null;
  disabled?: boolean;
  onSubmit?: () => void;
}): JSX.Element {
  const line = signal<ViewRef>();
  const accent = () =>
    props.disabled ? disabledContent() : props.error ? m3eColors().error : m3eColors().onSurfaceVariant;
  return (
    <View>
      <View accessible={false} importantForAccessibility="no-hide-descendants" style={{ marginBottom: 6 }}>
        <M3EText role="supportingLabel" color={accent()}>
          {props.label}
        </M3EText>
      </View>
      <View
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: 4,
          minHeight: 76,
          borderRadius: M3ERadius.tile,
          borderWidth: props.error ? 1 : 2,
          borderColor: props.error ? m3eColors().error : "transparent",
          paddingHorizontal: props.error ? 15 : 14,
          backgroundColor: m3eColors().surfaceContainerHigh,
          ...m3eTransition("border-color", M3EMotion.fastEffects),
        }}
        focusWithinStyle={{
          borderColor: props.error ? m3eColors().error : m3eColors().primary,
          borderWidth: 2,
          paddingHorizontal: 14,
        }}
      >
        <Text
          maxFontSizeMultiplier={AMOUNT_SCALE}
          style={{ ...M3ETypography.featuredMetric, color: props.disabled ? disabledContent() : m3eColors().primary }}
        >
          {props.currencySymbol ?? "$"}
        </Text>
        <Input
          value={props.value}
          onChange={({ value }) => props.onChange(value)}
          onSubmit={() => props.onSubmit?.()}
          placeholder={props.placeholder ?? zero()}
          disabled={props.disabled}
          keyboardType="decimal-pad"
          maxFontSizeMultiplier={AMOUNT_SCALE}
          accessibilityLabel={props.label}
          accessibilityState={{ invalid: !!props.error }}
          accessibilityDescribedBy={props.error ? (line() ?? null) : null}
          style={{
            ...M3ETypography.amountInput,
            // iOS would leave a number at the left, across the field from its currency.
            textAlign: "start",
            flex: 1,
            color: props.disabled ? disabledContent() : m3eColors().onSurface,
            placeholderColor: props.disabled ? disabledContent() : m3eColors().onSurfaceVariant,
            caretColor: props.error ? m3eColors().error : m3eColors().primary,
          }}
        />
      </View>
      <If when={props.error}>
        <View ref={line} style={{ marginTop: 4 }}>
          <M3EText role="supporting" color={accent()}>
            {props.error}
          </M3EText>
        </View>
      </If>
    </View>
  );
}

/** The kit's search bar: a pill with a magnifier, and a cross to clear it once there is something in it. */
export function M3ESearchBar(props: {
  query: string;
  onChange: (query: string) => void;
  /** "Search..." in the app's language by default. It is also the field's name. */
  placeholder?: string;
  /** The keyboard's search key. */
  onSearch?: (query: string) => void;
  disabled?: boolean;
}): JSX.Element {
  let input: InputRef | undefined;
  const placeholder = () => props.placeholder ?? m3eString("search");
  const quiet = () => (props.disabled ? disabledContent() : m3eColors().onSurfaceVariant);
  return (
    <View
      style={{
        flexDirection: "row",
        alignItems: "center",
        gap: 10,
        height: 50,
        borderRadius: 25,
        paddingStart: 16,
        paddingEnd: 16,
        backgroundColor: m3eColors().surfaceContainerHigh,
      }}
    >
      <M3EIcon name="search" size={20} color={quiet()} />
      <Input
        ref={input}
        value={props.query}
        onChange={({ value }) => props.onChange(value)}
        onSubmit={({ text }) => props.onSearch?.(text)}
        placeholder={placeholder()}
        accessibilityLabel={placeholder()}
        disabled={props.disabled}
        returnKeyType="search"
        autoCapitalize="none"
        // A word corrected as a result is pressed would take the result away.
        autoCorrect={false}
        style={{
          ...M3ETypography.body,
          textAlign: "start",
          flex: 1,
          height: "100%",
          color: props.disabled ? disabledContent() : m3eColors().onSurface,
          placeholderColor: quiet(),
          caretColor: m3eColors().primary,
        }}
      />
      <If when={props.query && !props.disabled}>
        <Button
          onPress={() => {
            M3EHaptics.selection();
            props.onChange("");
            input?.focus();
          }}
          accessibilityLabel={m3eString("clear")}
          hitSlop={10}
          style={{
            width: 28,
            height: 28,
            borderRadius: 14,
            alignItems: "center",
            justifyContent: "center",
            backgroundColor: m3eColors().surfaceContainerHighest,
          }}
          {...stateStyles(m3eColors().surfaceContainerHighest, m3eColors().onSurfaceVariant)}
        >
          <M3EIcon name="close" size={16} color={m3eColors().onSurfaceVariant} />
        </Button>
      </If>
    </View>
  );
}
