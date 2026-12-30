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

export { M3EButton, type M3EButtonProps, type M3EButtonVariant, M3EConfirmButton } from "./components/button";
export { M3ECard, type M3ECardVariant } from "./components/card";
export { M3ECarousel, type M3ECarouselMask, type M3ECarouselVariant } from "./components/carousel";
export { M3EChip, type M3EChipVariant } from "./components/chip";
export { M3EAddFab, M3EFab, type M3EFabSize } from "./components/fab";
export { M3EAmountField, M3EInputField, M3ESearchBar } from "./components/field";
export {
  type M3EDateLimits,
  M3EDatePicker,
  M3EDatePickerDialog,
  type M3EDateRange,
  M3EDateRangePickerDialog,
} from "./components/date-picker";
export { M3ESearchView } from "./components/search-view";
export { M3ETimePickerDialog } from "./components/time-picker";
export { M3EIconButton, type M3EIconButtonVariant } from "./components/icon-button";
export { M3EListItem, type M3EListItemProps, M3ESegmentedList } from "./components/list-item";
export { M3EFormCard, M3ESegmentedCardList, M3ESettingRow, M3EToggleRow } from "./components/lists";
export {
  M3EDropdownMenu,
  type M3EMenuGroup,
  type M3EMenuItem,
  M3ESplitButton,
  type M3ESplitButtonVariant,
} from "./components/menu";
export { M3EBottomSheet, M3EConfirmDialog } from "./components/overlays";
export { M3ECheckbox, type M3EChoice, M3EPillSegmentedControl, M3ERadioGroup, M3ESwitch } from "./components/selection";
export {
  M3EAppLoadingScreen,
  type M3EBarDatum,
  M3ECapsuleBarChart,
  M3ECurrencyText,
  M3EPageSkeleton,
  M3EPressableCard,
  M3EPulseBox,
  M3EStaggeredEntrance,
  M3EStatBentoCard,
} from "./components/display";
export { M3EBottomSheetScaffold, type M3EOption, M3EOptionSheet, type M3ESheetList } from "./components/sheets";
export {
  dismissM3ESnackBar,
  M3EFloatingSnackBar,
  type M3ESnackBar,
  M3ESnackBarHost,
  showM3ESnackBar,
} from "./components/snack-bar";
export { M3ERichTooltip } from "./components/tooltip";
export {
  M3EExpandablePillTile,
  type M3EPillChoice,
  M3ESelectablePillChip,
  M3ESelectablePillGroup,
} from "./components/pills";
export { M3ERangeSlider, M3ESlider, type M3ESliderProps, M3EStepSliderCard } from "./components/slider";
export { type M3ESwipeAction, M3ESwipeToDismissBox } from "./components/swipe";
export {
  M3EButtonGroup,
  type M3EButtonGroupItem,
  M3EToggleButton,
  type M3EToggleButtonVariant,
} from "./components/toggle";
export { M3EEmptyStateCard, M3EErrorStateCard, M3EInlineErrorCard } from "./components/states";
export {
  type M3EAppBarAction,
  M3EAppBarActions,
  M3EFlexibleAppBarPage,
  M3ESecondaryAppBar,
  M3EShellAppBar,
  M3ETopAppBar,
} from "./navigation/app-bars";
export type { M3EDestination, M3ENavigationProps } from "./navigation/destination";
export { M3EVerticalDragHandle } from "./navigation/drag-handle";
export { M3EExpandableFab, type M3EFabAction } from "./navigation/fab-menu";
export { M3ENavBar, M3EShellNavBar, type M3EShellNavBarStyle, M3EShortNavigationBar } from "./navigation/nav-bar";
export {
  animateM3ERail,
  M3EModalWideNavigationRail,
  M3ENavigationSuiteScaffold,
  M3EWideNavigationRail,
} from "./navigation/rail";
export { M3ESpringSlideTabStack, type M3ETab, M3ETabActive, M3ETabRow } from "./navigation/tabs";
export { animateM3EToolbar, M3EFloatingToolbar, type M3EToolbarItem } from "./navigation/toolbar";
export { M3EIconBadge } from "./primitives/badge";
export { M3EHaptics } from "./primitives/haptics";
export { M3EIcon, type M3EIconName } from "./primitives/icons";
export { M3ELoadingIndicator } from "./primitives/loading";
export {
  M3ECircularWavyProgress,
  M3ELinearProgress,
  M3ELinearWavyProgress,
  M3ERingProgress,
} from "./primitives/progress";
export {
  M3EDashedVerticalLine,
  M3EExpressiveBadge,
  type M3EExpressiveShape,
  type M3EMaterialShape,
  M3EShape,
} from "./primitives/shapes";
export type { M3ETinted } from "./primitives/look";
export { M3EText } from "./primitives/text";
export type { M3EColors, M3EScheme } from "./theme/scheme";
export {
  m3eColors,
  M3EMotion,
  M3ERadius,
  type M3ESpring,
  m3eTransition,
  M3ETypography,
  setM3EDynamicColor,
  setM3EScheme,
} from "./theme/theme";
