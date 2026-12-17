// Agent navigation mode (prefix+a): j/k or ↑/↓ switch agent directly, no list.
// Enter, Esc or q leaves; a tiny pill shows the mode is active.

import { View, div } from "gpui-kit";
import { props, closeOverlay, run, theme } from "herdr";

export default class AgentNav extends View {
  init(_props, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
    cx.timer.after(200, () => this.handle.focus());
  }

  render(cx) {
    const t = theme();
    return div()
      .id("agent-nav")
      .track_focus(this.handle)
      .on_key_down((e, cx) => {
        const k = e.keystroke;
        if (k === "escape" || k === "enter" || k === "q") return closeOverlay(props().overlay);
        if (k === "j" || k === "down" || k === "right" || k === "l") run("agent.next", {});
        else if (k === "k" || k === "up" || k === "left" || k === "h") run("agent.prev", {});
        else return;
        this.handle.focus();
      })
      .size_full()
      .flex()
      .items_center()
      .justify_center()
      .bg(t.popover)
      .text_size(11.5)
      .text_color(t.accent)
      .child("AGENTS  j/k · Esc");
  }
}
