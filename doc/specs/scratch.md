### Misc UI Updates

There are still alignment issues... the group numbers (and scroll count) in this example should be 3 spaces to the right so they are right
next to the scrollbar.  Don't include the mode in the right segment, just the scroll number.  The header border is still
missing.  Before any key is pressed, the center segment should not have a group name, it should be blank.

This:

```
╭ (n)             substitute…       (5/155)(n)
│    ! ➜ +filter external               +47
│    , ➜ +which-key-trigger             +40   █
│    < ➜ +indent left ﲑ                 +49   █
│    = ➜ +indent                       +49   █
```

Should be this:

```
╭─(n)──────────   substitute… ────────(5/155)
│    ! ➜ +filter external                  +47
│    , ➜ +which-key-trigger                +40█
│    < ➜ +indent left ﲑ                    +49█
│    = ➜ +indent                          +49█
```

Make sure this displays exactly like this (it is the first list in normal mode before any other keys are pressed).

The scrollbar starts off working correctly, but as soon as the middle is reached, scrolloffset causes the list window to
shift up/down while cursor remains in the center until bottom is reached and cursor moves again relative to the window.
So you need to get the scrolloff property, and as soon as scroll h its that number from the top or bottom (or half the
height of the window) it needs to factor in the shifting window position.  Try to ensure this is working by checking if
the scrollbar is at the bottom of the window when the cursor is at the bottom of the list, and same with the top.
