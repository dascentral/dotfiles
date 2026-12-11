#!/bin/zsh
# Move top-level files from ~/Downloads to ~/Desktop.
# Run by launchd whenever ~/Downloads changes.
set -u

src="$HOME/Downloads"
dst="$HOME/Desktop"

# Give browsers a moment to finish renaming the temp file.
sleep 2

# (N.) = no error if empty, regular files only. Hidden files are skipped by default.
for f in "$src"/*(N.); do
  name=${f:t}

  # Skip in-progress downloads.
  case $name in
    *.crdownload|*.download|*.part|*.partial|*.tmp) continue ;;
  esac

  # Never overwrite: append " 2", " 3", ... before the extension on collision.
  target="$dst/$name"
  if [[ -e $target ]]; then
    base=${name:r}
    ext=${name:e}
    i=2
    while :; do
      if [[ -n $ext ]]; then
        candidate="$dst/$base $i.$ext"
      else
        candidate="$dst/$name $i"
      fi
      [[ -e $candidate ]] || break
      (( i++ ))
    done
    target=$candidate
  fi

  if mv -n -- "$f" "$target"; then
    print "$(date '+%F %T') moved $name -> ${target:t}"
  else
    print -u2 "$(date '+%F %T') FAILED to move $name"
  fi
done
