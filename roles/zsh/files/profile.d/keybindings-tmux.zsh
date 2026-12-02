# ============================================
# Custom Keybindings with ZLE Functions
# Requires custom function definitions
# ============================================

# Forward insert-next-word widget (wrapper for insert-last-word with direction 1)
insert-next-word() { 
  # Tell `insert-last-word` to go forward (1), instead of backward (-1).
  zle insert-last-word -- 1 
}
zle -N insert-next-word

# Screen word completion from tmux pane
screen-word-complete() {
  [[ -n $TMUX_PANE ]] || { zle -M 'screen completion requires tmux'; return 1 }
  local prefix cursor_y
  POSTDISPLAY=

  if (( !screen_word_candidate )) || [[ $LBUFFER != $screen_word_last_lbuffer || $RBUFFER != $screen_word_last_rbuffer ]]; then
    prefix="${LBUFFER##*[[:space:]]}"
    screen_word_head="${LBUFFER[1,$(( ${#LBUFFER} - ${#prefix} ))]}"
    screen_word_candidates=()

    # NOTE: `capture-pane -F` in tmux >= 3.7 prints per-line metadata flags
    # ('-', 'D', 'O', 'P', 'X', 'H'), it is NOT a format string and does not
    # mark the cursor line. The cursor row must be queried separately.
    cursor_y=$(tmux display-message -p -t "$TMUX_PANE" '#{cursor_y}' 2>/dev/null)
    [[ $cursor_y == <-> ]] || { zle -M 'screen completion: cannot read cursor row'; return 1 }

    if (( cursor_y > 0 )); then
      # Capture only the lines above the cursor row (the prompt/command line is
      # skipped). -J joins wrapped lines so words broken by the pane width stay
      # whole.
      screen_word_candidates=(${(f)"$(tmux capture-pane -pJ -t "$TMUX_PANE" -E $(( cursor_y - 1 )) | awk -v prefix="$prefix" '
        {
          for (word = 1; word <= NF; word++)
            if (index($word, prefix) == 1 && $word != prefix && !seen[$word]++)
              print $word
        }')"})
    fi

    screen_word_candidate=0
  fi

  (( ${#screen_word_candidates} )) || {
    zle -M "no screen completion for '${prefix:-<empty>}' (cursor_y=${cursor_y:-?})"
    return 1
  }
  (( screen_word_candidate = screen_word_candidate % ${#screen_word_candidates} + 1 ))
  LBUFFER="${screen_word_head}${screen_word_candidates[screen_word_candidate]}"
  screen_word_last_lbuffer=$LBUFFER
  screen_word_last_rbuffer=$RBUFFER
}

zle -N screen-word-complete
bindkey '^[/' screen-word-complete
