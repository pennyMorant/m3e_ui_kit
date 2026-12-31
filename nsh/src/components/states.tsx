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
import { CircleBadge } from "../primitives/badge";
import { M3EIcon } from "../primitives/icons";
import { stacksForLargeText } from "../primitives/look";
import { M3EText } from "../primitives/text";
import { m3eString } from "../theme/strings";
import { m3eColors, M3ERadius, withAlpha } from "../theme/theme";
import { M3EButton } from "./button";

function StateCard(props: { title: string; message: string; badge: JSX.Element; action?: JSX.Element }): JSX.Element {
  return (
    <View
      style={{
        borderRadius: M3ERadius.card,
        padding: 24,
        alignItems: "center",
        backgroundColor: m3eColors().surfaceContainer,
      }}
    >
      {props.badge}
      <M3EText role="cardTitle" style={{ textAlign: "center", marginTop: 14 }}>
        {props.title}
      </M3EText>
      <M3EText color={m3eColors().onSurfaceVariant} style={{ textAlign: "center", marginTop: 6 }}>
        {props.message}
      </M3EText>
      <If when={props.action}>
        <View style={{ marginTop: 16 }}>{props.action}</View>
      </If>
    </View>
  );
}

/** Says that there is nothing here yet, and what to do about it. */
export function M3EEmptyStateCard(props: {
  title: string;
  message: string;
  /** A 24-point icon, drawn in the colour it is given: an inbox by default. */
  icon?: (color: string) => JSX.Element;
  actionLabel?: string;
  onAction?: () => void;
}): JSX.Element {
  return (
    <StateCard
      title={props.title}
      message={props.message}
      badge={
        <CircleBadge
          container={m3eColors().secondaryContainer}
          content={m3eColors().onSecondaryContainer}
          icon={props.icon ?? ((color) => <M3EIcon name="inbox" color={color} />)}
        />
      }
      action={
        props.actionLabel && props.onAction ? (
          <M3EButton variant="tonal" haptic="light" label={props.actionLabel} onPress={() => props.onAction?.()} />
        ) : undefined
      }
    />
  );
}

/** Says that something failed, with a button to try again. */
export function M3EErrorStateCard(props: {
  title: string;
  message: string;
  onRetry: () => void;
  /** "Retry" in the app's language by default. */
  retryLabel?: string;
}): JSX.Element {
  return (
    <StateCard
      title={props.title}
      message={props.message}
      badge={
        <CircleBadge
          container={m3eColors().errorContainer}
          content={m3eColors().onErrorContainer}
          icon={(color) => <M3EIcon name="errorOutline" color={color} />}
        />
      }
      action={
        <M3EButton
          variant="tonal"
          haptic="light"
          label={props.retryLabel ?? m3eString("retry")}
          onPress={props.onRetry}
        />
      }
    />
  );
}

/** `M3EErrorStateCard` in one row, for a part of a page. */
export function M3EInlineErrorCard(props: { message: string; onRetry: () => void; retryLabel?: string }): JSX.Element {
  return (
    <View
      style={{
        flexDirection: stacksForLargeText() ? "column" : "row",
        alignItems: stacksForLargeText() ? "flex-start" : "center",
        gap: stacksForLargeText() ? 12 : 8,
        borderRadius: M3ERadius.card,
        padding: 16,
        backgroundColor: withAlpha(m3eColors().errorContainer, 0.45),
      }}
    >
      <View
        style={{
          flexDirection: "row",
          alignItems: stacksForLargeText() ? "flex-start" : "center",
          gap: 12,
          ...(stacksForLargeText() ? { alignSelf: "stretch" } : { flex: 1 }),
        }}
      >
        <M3EIcon name="errorOutline" color={m3eColors().error} />
        <M3EText style={{ flex: 1 }}>{props.message}</M3EText>
      </View>
      <M3EButton
        variant="tonal"
        haptic="light"
        label={props.retryLabel ?? m3eString("retry")}
        onPress={props.onRetry}
      />
    </View>
  );
}
