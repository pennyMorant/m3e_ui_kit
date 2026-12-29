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

import { locale } from "nsh";

const strings = {
  cancel: ["Cancel", "取消", "取消"],
  retry: ["Retry", "重试", "重試"],
  inProgress: ["In progress", "进行中", "處理中"],
  dragHandle: ["Drag handle", "拖动手柄", "拖曳控點"],
} as const;

/** The kit's own labels in the app's language, English, simplified or traditional Chinese: the other kits' `M3EString`. */
export function m3eString(name: keyof typeof strings): string {
  const [english, simplified, traditional] = strings[name];
  const parts = locale().toLowerCase().split("-");
  if (parts[0] !== "zh") return english;
  if (parts.includes("hant")) return traditional;
  if (parts.includes("hans")) return simplified;
  return parts.some((part) => part === "tw" || part === "hk" || part === "mo") ? traditional : simplified;
}
