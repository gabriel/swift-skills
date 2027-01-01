# Hancho's memory panel

These [Mac mini test captures](https://github.com/gabriel/hancho/actions/runs/53091245915)
show the menu bar and window toolbar at [Hancho 4b94cc3](https://github.com/gabriel/hancho/commit/4b94cc35bd65d1766cf0b9d0c740854532baa3c4).
The measurements describe this layout. Adapt them to the content.

## The strip answers “How much room do I have?”

![Four memory strips with a single row, paired readings, labels and RAM alone](menu-strips.png)

Read the examples from top to bottom. The first puts free or cached RAM
first, then model buffers and context capacity. The second stacks two readings
from the same source beside each symbol. The third trades the extra reading
for a label. The last shows the idle state. The model columns disappear when
nothing is loaded.

[MemoryStrip.swift](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Sources/Hancho/MenuBar/MemoryStrip.swift)
uses a 20 pt strip with 12 pt semibold monospaced digits, or two 10 pt rows
with 9 pt text. It measures each column by its widest value, reserves space
for warning or update indicators, then fits columns in priority order. A
single value can survive when its pair no longer fits. The toolbar uses a
separate width budget with the same readings.

## Read the summary and act in place

![Dark menu bar panel with RAM, two readings, a collapsed Details row, a model picker and orange Unload](menu-collapsed.png)

- **Free** and **After recovery** share a baseline. The legend gives a name
  and amount for each recoverable category. Click the summary to switch
  between remaining and used capacity.
- Below the highlights, **Details** has a native chevron and a subtle hover
  background. The label, intervening space and pressure indicator all expand
  the row. The colored dot has a text equivalent.
- Below the divider, the model row gets the strongest emphasis. The next
  row keeps **Open**, **Models** and **Memory** visible. Pair `arrow.up.circle`
  with **Memory** and give it the full help and accessibility label
  “Recover Memory”. Refresh and the gear use named circular controls.
- The gear holds settings, model status when available and Quit. The footer
  pairs the version with any update and puts Copy at the far edge. Copy
  includes offscreen readings from expanded sections as Markdown. Hovering
  a card reveals a separate image copy action. Apply privacy masking to both.

## Keep selection separate from loading

The toolbar uses the same panel. Compare the primary action before and
during a load.

| Ready to load | Loading |
| --- | --- |
| ![Toolbar panel with the selected model and blue Load button](memory-load.png) | ![Toolbar panel with progress in the picker and orange Cancel button](memory-loading.png) |

[ModelPicker.swift](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Sources/Hancho/ModelPicker.swift)
pins the selection above recent models and the remaining installed models.
Picking a row returns to the panel without loading or changing the chat's
selection. Truncate long names in the middle to preserve the variant suffix.

Keep **Load** beside the picker, disabled until a selection is available.
Use blue for Load and orange for Cancel or Unload. Show progress inside the
picker. Apply `.fixedSize()` to the action so the name yields space first.
That space can show **Stopping…**, **Stop** for a reply or **Stop API**
for an API request.
Hancho uses [native glass buttons with a bordered fallback](https://github.com/gabriel/swift-component-catalog/blob/2a28a5075c16930b8ae3e7ca8e1b8d62cd70ef3d/Sources/FritzChatUI/FritzButton.swift)
across the picker, app actions, customization and copy controls.

## Expand the middle and keep the controls visible

![Light panel with Details expanded, a separate Customize button and grouped readings above fixed model and app controls](menu-details-light.png)

[MemoryMenuView.swift](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Sources/Hancho/MenuBar/MemoryMenuView.swift)
replaces the highlights with grouped cards below **Details**. **Customize**
takes the place of the pressure summary and has its own hit target. Both
entry points remember explicit disclosure changes across launches. An alert
temporarily reveals details without overwriting the saved choice.

The panel is 356 pt wide and grows up to 580 pt or the available height.
Only the readings scroll. Subtract the measured summary and action area,
the divider allowance and the entire disclosure row (36 pt label plus 4 pt
above and below). Align cards with the summary despite the chevron inset.
Keep the dashboard mounted behind settings, disabling its hit testing and
accessibility so Back restores the previous scroll position.

## Present from either button

[MemoryMenuController.swift](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Sources/Hancho/MenuBar/MemoryMenuController.swift)
uses the same nonactivating, key-capable `NSPanel` design for both anchors.
A toolbar popover had muted the glass controls. Switching anchors dismisses
the previous panel and resets navigation while preserving the shared state.

- **Menu bar.** Center the panel under the status item at `.statusBar` level.
  A primary press toggles it even at the display's top edge. Right-click or
  Control-click opens a short command menu.
- **Window.** The [toolbar button](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Sources/Hancho/ChatWindow.swift)
  supplies a live anchor even with the status item hidden. Attach the panel
  as a child, align trailing edges and open above a low window. Reposition
  after a move or resize. Dismiss on close, minimize or app deactivation.

See [screen-edge and disclosure tests](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Tests/HanchoTests/MemoryMenuTests.swift)
and [toolbar and host-switching tests](https://github.com/gabriel/hancho/blob/4b94cc35bd65d1766cf0b9d0c740854532baa3c4/Tests/HanchoTests/ChatWindowTests.swift).
