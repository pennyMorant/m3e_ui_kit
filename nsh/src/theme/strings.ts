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
  search: ["Search...", "搜索", "搜尋"],
  clear: ["Clear", "清除", "清除"],
  back: ["Back", "返回", "返回"],
  moreOptions: ["More options", "更多选项", "更多選項"],
  quickActions: ["Quick actions", "快捷操作", "快捷操作"],
  closeActions: ["Close actions", "关闭操作", "關閉操作"],
  retry: ["Retry", "重试", "重試"],
  inProgress: ["In progress", "进行中", "處理中"],
  remove: ["Remove", "移除", "移除"],
  ok: ["OK", "确定", "確定"],
  // Compose's own, of its `Strings` (androidx material3 1.5.0).
  rangeStart: ["Range start", "范围起点", "範圍起點"],
  rangeEnd: ["Range end", "范围终点", "範圍終點"],
  selectDate: ["Select date", "选择日期", "選取日期"],
  selectDates: ["Select dates", "选择日期", "選取日期"],
  selectedDate: ["Selected date", "选定的日期", "所選日期"],
  enteredDate: ["Entered date", "输入的日期", "輸入的日期"],
  enterDates: ["Enter dates", "输入日期", "輸入日期"],
  date: ["Date", "日期", "日期"],
  // What `%s` stands for is put in by the component.
  wrongPattern: ["Date does not match expected pattern: %s", "日期不符合格式要求：%s", "日期格式不符：%s"],
  wrongYear: [
    "Date out of expected year range %s - %s",
    "日期超出预期年份范围 %s - %s",
    "日期超出預期的年份範圍：%s - %s",
  ],
  notAllowed: ["Date not allowed: %s", "日期无效：%s", "不允許的日期：%s"],
  wrongRange: ["Invalid date range input", "输入的日期范围无效", "輸入的日期範圍無效"],
  toTyping: ["Switch to text input mode", "切换到文本字段输入模式", "切換至文字輸入模式"],
  toCalendar: ["Switch to calendar input mode", "切换到日历输入模式", "切換至日曆輸入模式"],
  startDate: ["Start date", "开始日期", "開始日期"],
  endDate: ["End date", "结束日期", "結束日期"],
  inRange: ["In range", "在范围内", "在有效範圍內"],
  today: ["Today", "今天", "今天"],
  nextMonth: ["Change to next month", "转到下个月", "改成下個月"],
  previousMonth: ["Change to previous month", "转到上个月", "改成上個月"],
  chooseYear: ["Activate to change the year", "激活即可更改年份", "啟用即可變更年份"],
  chooseDay: ["Activate to change month and date", "激活即可更改月份和日期", "啟用即可變更月份和日期"],
  selectTime: ["Select Time", "选择时间", "選取時間"],
  enterTime: ["Enter Time", "输入时间", "輸入時間"],
  hour: ["Hour", "小时", "小時"],
  minute: ["Minute", "分钟", "分鐘"],
  selectHour: ["Select hour", "选择小时", "選取小時"],
  selectMinutes: ["Select minutes", "选择分钟", "選取分鐘數"],
  amOrPm: ["Select AM or PM", "选择上午或下午", "選取上午或下午"],
  am: ["AM", "上午", "上午"],
  pm: ["PM", "下午", "下午"],
  toText: ["Switch to text input mode", "切换到文字输入模式", "切換到文字輸入模式"],
  toClock: ["Switch to clock mode", "切换到时钟模式", "切換到時鐘模式"],
  dragHandle: ["Drag handle", "拖动手柄", "拖曳控點"],
} as const;

/** The kit's own labels in the app's language, English, simplified or traditional Chinese: the other kits' `M3EString`. */
export function m3eString(name: keyof typeof strings): string {
  const [english, simplified, traditional] = strings[name];
  const parts = locale().toLowerCase().split(/[-_]/);
  if (parts[0] !== "zh") return english;
  if (parts.includes("hant")) return traditional;
  if (parts.includes("hans")) return simplified;
  return parts.some((part) => part === "tw" || part === "hk" || part === "mo") ? traditional : simplified;
}
