// A titled part of a page.
import { type JSX, View } from "nsh";
import { M3EText } from "m3e-ui-kit";

export function Section(props: { title: string; children?: JSX.Element }) {
  return (
    <View style={{ gap: 12 }}>
      <M3EText role="cardTitle" heading>
        {props.title}
      </M3EText>
      {props.children}
    </View>
  );
}
