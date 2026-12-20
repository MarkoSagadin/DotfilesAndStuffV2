#!/usr/bin/env bash
# Clipboard history picker (ALT+C), newest entry first. History is recorded by
# the "wl-paste --watch cliphist store" lines in hyprland.lua's autostart.
#
#   Enter         copy the entry back to the clipboard, ready to paste
#   Shift+Delete  delete the entry (menu stays open)
#   Alt+Delete    clear the whole history

theme=~/.config/rofi/clipboard.rasi
text_icon=/usr/share/icons/Adwaita/scalable/mimetypes/text-x-generic.svg
thumbs="${XDG_RUNTIME_DIR:-/tmp}/cliphist-thumbs"
mkdir -p "$thumbs"

# Only one picker at a time: pressing ALT+C again closes it.
if pkill -x -f "rofi .*-theme $theme.*"; then
    exit 0
fi

# Rofi rows: "<id>\t<label>\0icon\x1f<icon>". Only the label column is shown;
# rofi returns the whole row, so the id is used to decode or delete the entry.
build_rows() {
    local id preview
    while IFS=$'\t' read -r id preview; do
        # cliphist shows images as "[[ binary data 1.2 MiB png 1920x1080 ]]"
        if [[ $preview =~ ^\[\[\ binary\ data\ (.+)\ ([a-z]+)\ ([0-9]+x[0-9]+)\ \]\]$ ]]; then
            local size=${BASH_REMATCH[1]} format=${BASH_REMATCH[2]} dims=${BASH_REMATCH[3]}
            local img="$thumbs/$id.$format"
            [[ -s $img ]] || cliphist decode "$id" >"$img"
            printf '%s\tImage  %s  ·  %s  ·  %s\0icon\x1f%s\n' "$id" "$dims" "$format" "$size" "$img"
        else
            printf '%s\t%s\0icon\x1f%s\n' "$id" "$preview" "$text_icon"
        fi
    done < <(cliphist list)
}

# Thumbnails of entries that are no longer in the history
prune_thumbs() {
    local ids file
    ids=$(cliphist list | cut -f1)
    for file in "$thumbs"/*; do
        [[ -e $file ]] || continue
        grep -qx "$(basename "${file%.*}")" <<<"$ids" || rm -f "$file"
    done
}

row=0
while true; do
    if [[ -z $(cliphist list | head -n1) ]]; then
        rofi -theme "$theme" -e "Clipboard history is empty. Copy something first."
        exit 0
    fi

    # Piped directly: a shell variable would drop the \0 icon separators
    chosen=$(build_rows | rofi -dmenu -i -no-custom \
        -theme "$theme" \
        -p "📋" \
        -mesg "Enter: copy    Shift+Del: delete    Alt+Del: clear all" \
        -display-columns 2 -display-column-separator $'\t' \
        -selected-row "$row" -format 'i s' \
        -kb-delete-entry "" -kb-custom-1 "Shift+Delete" -kb-custom-2 "Alt+Delete")
    status=$?

    index=${chosen%% *}
    id=$(cut -f1 <<<"${chosen#* }")

    case $status in
    0)  # Enter
        cliphist decode "$id" | wl-copy
        break
        ;;
    10) # Shift+Delete: delete the entry and reopen on the same row
        printf '%s\t\n' "$id" | cliphist delete
        rm -f "$thumbs/$id".*
        row=$index  # the next entry moves up into this row
        ;;
    11) # Alt+Delete: clear everything
        cliphist wipe
        rm -f "$thumbs"/*
        notify-send -a Clipboard "Clipboard history cleared"
        break
        ;;
    *)  # Escape or closed
        break
        ;;
    esac
done

prune_thumbs
