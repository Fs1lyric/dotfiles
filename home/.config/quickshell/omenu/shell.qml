//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import "services"

// Hosts the menu on its own: `qs -c omenu`, driven by `omenu` over qs ipc.
ShellRoot {
  id: hostShell

  property AppLibrary appLibrary: AppLibrary { }

  // A row whose action is `omenu summon <route>` opens that route in place.
  function summon(route, payloadJson) {
    menu.open(JSON.stringify({ menu: route }))
    return true
  }

  Menu {
    id: menu
    shell: hostShell
  }

  IpcHandler {
    target: "omenu"

    function toggle(route: string): void {
      if (menu.opened) menu.close()
      else menu.open(JSON.stringify({ menu: route || "root" }))
    }
    function summon(route: string): void { menu.open(JSON.stringify({ menu: route || "root" })) }
    function close(): void { menu.close() }
    function refresh(): string { return menu.refresh() }
    function ping(): string { return "ok" }
  }
}
