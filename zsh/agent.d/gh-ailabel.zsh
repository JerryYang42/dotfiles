# gh-ailabel.zsh — tab completion for the `gh ailabel` extension (see gh-ailabel/)
# Must load after gh's own completion, because it wraps it.

if (( $+commands[gh] )) && gh extension list 2>/dev/null | grep -q 'gh ailabel'; then
    eval "$(gh completion -s zsh)"
    eval "$(gh ailabel --completion zsh)"
fi
