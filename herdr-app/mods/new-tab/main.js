// Asks for a name, then creates the tab (bound to cmd-t and prefix+c).
import { View, div } from "gpui-kit";
import { props, closeOverlay, openOverlay, checking } from "herdr";

export default class NewTab extends View {
  init() {
    if (checking()) return;
    closeOverlay(props().overlay);
    openOverlay({ mod: "prompt", kind: "dialog", width: 460, height: 200, props: { title: "New tab", command: { name: "tab.new" } } });
  }

  render() {
    return div();
  }
}
