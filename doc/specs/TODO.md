### Misc UI Updates

Create new highlights for buffer local keys, by default use the same color as the default keymap highlight.  

Resize config options to add:
- minimum width of the panel
- maximum width of the panel
- maximum height of the panel
- animation options for opening and resizing the panel
- whether to resize the panel when a subsequent list is to be shown (after displayed the first time)

Create functionality for this, if they don't select to have the panel resized between lists then ensure that the right
aligned parts like the group count are all the way to the right

Add an optional scrollbar to the panel and make it reactive to scrolling.  Create highlights for the scrollbar.

Improve the footer display by centering it and abbreviating key names to fit the panel width.  Make the mode, dividers,
and key names different highlights.  For the top header, the current keymap name in the center, in the
left just show the current mode and typed keys, on the right show what item is currently selected out of the total i.e.
(5/37).  

### Mode specific highlighting

Make a config option that will allow mode specific highlighting for components including the border and background.  
This config option can be:
  true for all modes with default colors
  a table of modes with 'true' to use our default highlight or they can specify their own highlight,
  false for no mode specific highlighting

Make another config option that will specify what components to apply mode specific highlighting to.  This should just
be a simple list.  

Add the functionality for this, watch for mode changes and update the highlights accordingly.  

### vim.on_key background service implementation

I would like a service created that uses the vim.on_key command to monitor keypresses and translate them into keymap
information.  This service should be able to be started and stopped.  It should also be able to be configured to only
watch for certain modes or mode changes (i.e. always watch for visual mode changes or only watch for visual changes when
coming from normal mode). It will also consist of an array from config that contains callback triggers.  The mapping information
should only be looked up when a callback is triggered, otherwise the keys are monitored only for matching the triggers.

Base this heavily on this repo:<https://github.com/NStefan002/screenkey.nvim>  This will demonstrate how to handle
grouped keys and sequences.  Don't build a ui for it though, just use a user event and for now hook up the logger to the
user event to output the keymap information (include current mode, mode changes, translated keys and their mapping
information).  

Build this in a way that it can be made into it's own plugin and used with multiple ui interfaces.

### Debugging Panel

### Hydra Support

### Grouping options

### Options screen for filtering presets

### Special operation funtionality

### Icon Support

### Macro mode
