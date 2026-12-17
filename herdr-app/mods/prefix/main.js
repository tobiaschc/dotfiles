// tmux-style prefix: ctrl-space opens this popup, the next key runs its command.
// Esc or any unmapped key closes it.

import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { props, closeOverlay, run, theme } from "herdr";

const BINDINGS = [
  ["h", "split down", "pane.split", { direction: "down" }],
  ["v", "split right", "pane.split", { direction: "right" }],
  ["x", "close pane", "pane.close", {}],
  ["z", "zoom pane", "pane.zoom", {}],
  ["shift-o", "rename pane", "pane.rename", {}],
  ["[", "search terminal", "terminal.search", {}],
  ["?", "help", "app.help", {}],
  ["w", "navigate spaces", "mod.open", { name: "space-nav" }],
  ["a", "navigate agents", "mod.open", { name: "agent-nav" }],
  ["b", "toggle sidebar", "layout.toggle", { id: "sidebar" }],
  ["c", "new tab", "mod.open", { name: "new-tab" }],
  ["r", "rename tab", "tab.rename", {}],
  ["k", "close tab", "tab.close", {}],
  ["p", "previous tab", "tab.prev", {}],
  ["n", "next tab", "tab.next", {}],
  ["1-9", "select tab", null, null],
  ["shift-c", "new space", "mod.open", { name: "new-space" }],
  ["shift-r", "rename space", "space.rename", {}],
  ["shift-k", "close space", "space.close", {}],
  ["shift-p", "previous space", "space.prev", {}],
  ["shift-n", "next space", "space.next", {}],
  ["ctrl-arrows", "resize pane", null, null],
];

const KEYS = new Map(BINDINGS.filter((b) => b[2]).map((b) => [b[0], [b[2], b[3]]]));
KEYS.set("shift-/", ["app.help", {}]);
KEYS.set("shift-;", ["app.help", {}]);
for (const dir of ["left", "right", "up", "down"]) KEYS.set(`ctrl-${dir}`, ["pane.resize", { direction: dir }]);
for (let i = 1; i <= 9; i++) KEYS.set(String(i), ["tab.select", { index: i }]);

export default class Prefix extends View {
  init(_props, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
    cx.timer.after(200, () => this.handle.focus());
  }

  render(cx) {
    const t = theme();
    return v_flex()
      .id("prefix")
      .track_focus(this.handle)
      .on_key_down((e) => {
        if (/^(shift|ctrl|alt|cmd|control|platform|function)$/.test(e.keystroke)) return;
        const hit = KEYS.get(e.keystroke);
        closeOverlay(props().overlay);
        if (hit) run(hit[0], hit[1]);
      })
      .size_full()
      .flex()
      .items_center()
      .justify_center()
      .bg(t.popover)
      .text_size(11.5)
      .text_color(t.accent)
      .child("PREFIX");
  }
}
