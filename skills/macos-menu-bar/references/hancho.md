# Hancho's memory panel

These are Mac mini test captures from [Hancho PR #93](https://github.com/gabriel/hancho/pull/93)
at [c3f26a3](https://github.com/gabriel/hancho/commit/c3f26a38deb6249fb173987d8bec6c625a258f4a).
The measurements below describe that design. Adapt the density and content
to the task.

## The strip answers “How much room do I have?”

![Four memory strips with a single row, paired readings, labels and RAM alone](menu-strips.png)

Read the examples from top to bottom. The first puts free or cached RAM
first, then model buffers and context capacity. The second stacks two readings
from the same source beside each symbol. The third trades the extra reading
for a label. The last shows the idle state. The model columns disappear when
nothing is loaded.

[MemoryStrip.swift](https://github.com/gabriel/hancho/blob/c3f26a38deb6249fb173987d8bec6c625a258f4a/Sources/Hancho/MenuBar/MemoryStrip.swift)
uses a 20 pt strip with 12 pt semibold monospaced digits, or two 10 pt rows
with 9 pt text. It measures each column by its widest value, reserves space
for warning or update indicators, then fits columns in priority order. A
single value can survive when its pair no longer fits. The toolbar uses a
separate width budget with the same readings.

## The compact panel supports the next action

![Compact dark panel with a RAM bar, two readings, a disclosure, model selector, Unload and app actions](menu-collapsed.png)

- A labeled capacity bar leads. Free memory and the estimated result of
  recovery share a baseline. The legend gives names and amounts so the
  colored segments can be understood without hue.
- The compact view shows two relevant readings. The disclosure shares a
  row with a text description of pressure. The main controls stay visible.
- The picker truncates long names in the middle so file variants remain
  distinguishable. Pin the selection above recents and the remaining choices.
  Choosing a model leaves the current conversation unchanged. Use one
  adjacent action that changes from Load to Cancel to Unload. Show progress
  in the picker. While generating, expose Stop.
- Open, Models and Recover use short labels. Refresh and the gear use
  recognizable symbols with accessible names and help. Group these controls
  with system glass where supported. Keep Model Status, settings and Quit in
  the gear menu. Put updates by the version and copy at the far edge.
  Copy the visible readings as Markdown with the same privacy masking.

## Details grow downward

![Expanded light panel with grouped readings scrolling between the RAM summary and fixed controls](menu-details-light.png)

The panel is 356 pt wide and grows to at most 580 pt or the available
screen height. The summary and bottom controls stay reachable while detail
cards scroll. The disclosure moves above the cards so it stays easy to
collapse. Show Customize there when expanded.

[MemoryMenuView.swift](https://github.com/gabriel/hancho/blob/c3f26a38deb6249fb173987d8bec6c625a258f4a/Sources/Hancho/MenuBar/MemoryMenuView.swift)
measures the surrounding rows and allocates the remaining height to readings.
It keeps the dashboard mounted behind settings, disabling hit testing and
accessibility while covered. Back restores the user's place.

[MemoryMenuController.swift](https://github.com/gabriel/hancho/blob/c3f26a38deb6249fb173987d8bec6c625a258f4a/Sources/Hancho/MenuBar/MemoryMenuController.swift)
coordinates the status panel and the [toolbar popover](https://github.com/gabriel/hancho/blob/c3f26a38deb6249fb173987d8bec6c625a258f4a/Sources/Hancho/ChatWindow.swift).
Both remember an explicit disclosure choice across launches. Opening an
alert temporarily reveals details without changing that preference. A
secondary click on the status item opens a short command menu. Opening the
toolbar popover still works when the status item is hidden.
