# Camp shell settings, loaded by every camp shell (see Dockerfile.dev).
# Lives in the project, not the image: edit it and open a new shell, no rebuild.

# Green "camp:" prompt, so you always know which computer you're on.
PS1="\[\e[32m\]camp\[\e[0m\]:\[\e[34m\]\w\[\e[0m\]\$ "

# Mac habit: `ls -FGaw` works here too. Mac's -G (color) and -w (raw names) mean something
# else to Linux ls, so drop them and always color + mark folders.
unalias ls 2>/dev/null
ls() {
  local args=() a
  for a in "$@"; do
    if [[ $a =~ ^-[A-Za-z]+$ ]]; then a=${a//G/}; a=${a//w/}; [[ $a == - ]] && continue; fi
    args+=("$a")
  done
  command ls -F --color=auto "${args[@]}"
}
