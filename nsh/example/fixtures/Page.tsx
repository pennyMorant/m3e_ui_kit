// A page under the flexible app bar.
import { mount } from "nsh";
import { Window } from "nsh/desktop";
import { M3EFlexibleAppBarPage, M3EListItem } from "m3e-ui-kit";

function App() {
  return (
    <M3EFlexibleAppBarPage size="large" title="Accounts" subtitle="All of them">
      <Each of={Array.from({ length: 40 }, (_, index) => `Row ${index + 1}`)}>
        {(row) => <M3EListItem title={row()} />}
      </Each>
    </M3EFlexibleAppBarPage>
  );
}

mount(() => <Window id="main">{App}</Window>);
