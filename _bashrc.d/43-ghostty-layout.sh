# Give new single-pane Ghostty windows my usual splits. The sleep lets a
# restored window get all its panes back before they are counted.
# GHOSTTY_NO_LAYOUT=1 skips it.
if [[ $- == *i* && $TERM_PROGRAM == ghostty && -z $TMUX && -z $GHOSTTY_NO_LAYOUT && -z $GHOSTTY_LAYOUT_CHECKED ]] \
  && [ -x ~/bin/ghostty-layout ]; then
  export GHOSTTY_LAYOUT_CHECKED=1
  ( (sleep 0.5; ~/bin/ghostty-layout --ensure) >/dev/null 2>&1 & )
fi
