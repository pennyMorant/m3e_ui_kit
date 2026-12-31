# Security policy

## Supported versions

The latest release of each kit gets security fixes. Before the first
release, that is the `main` branch.

## Reporting a problem

Please do not open a public issue. On GitHub, open the repository's
**Security** tab and choose **Report a vulnerability**: only the maintainer
sees the report. Say which kit and version it is about, what goes wrong and
how to make it happen.

If that button is not there, open an issue that asks for a private way to
report, without the details.

The kits are kept up in spare time, so there is no promised time for an
answer. When a report is confirmed, the fix is released first and the
problem published after it, with credit to whoever reported it if they wish.

## What the kits do

The kits draw user interface. They make no network requests and store
nothing, and the one Android permission they ask for is `VIBRATE`, for the
haptics. Anything that breaks this is a security problem worth reporting. So
is text or an image that an app passes to a component and that makes it
crash or hang.

A problem in Flutter, Compose, SwiftUI or NSH itself belongs to that project.
