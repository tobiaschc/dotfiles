// Asks for a name, then creates the space (bound to cmd-n and prefix+shift-c).
import { View, div } from "gpui-kit";
import { props, closeOverlay, openOverlay, checking } from "herdr";

export default class NewSpace extends View {
  init() {
    if (checking()) return;
    closeOverlay(props().overlay);
    openOverlay({ mod: "prompt", kind: "dialog", width: 460, height: 200, props: { title: "New space", command: { name: "space.new" } } });
  }

  render() {
    return div();
  }
}
