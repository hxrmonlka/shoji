#!/bin/sh
cmd="${1:-}"
case "${HOME:-}" in
    /*) ;;
    *)
        printf '%s\n' "zen: HOME must be an absolute path" >&2
        exit 1
        ;;
esac
state="${2:-$HOME/.local/state/shoji}"
zdir="$state/zen"
src="$zdir/shoji-zen.css"
managed="$zdir/managed"
TAB="$(printf '\t')"
CSS_BEGIN='/* shoji-zen:begin */'
CSS_END='/* shoji-zen:end */'
JS_BEGIN='// shoji-zen:begin'
JS_END='// shoji-zen:end'
PREF='toolkit.legacyUserProfileCustomizations.stylesheets'

usage() {
    printf '%s\n' "usage: zen.sh detect|status|apply|remove [state_dir]" >&2
    exit 64
}

warn() {
    printf '%s\n' "zen: $*" >&2
}

roots() {
    native=""
    for d in "$HOME/.zen" "${XDG_CONFIG_HOME:-$HOME/.config}/zen"; do
        if [ -f "$d/profiles.ini" ]; then
            native="$d"
            break
        fi
    done
    [ -n "$native" ] && printf 'native\t%s\n' "$native"
    fp="$HOME/.var/app/app.zen_browser.zen"
    for d in "$fp/.zen" "$fp/config/zen" "$fp/zen"; do
        if [ -f "$d/profiles.ini" ]; then
            printf 'flatpak\t%s\n' "$d"
            break
        fi
    done
}

parse() {
    awk -F= -v any="$2" '
function trim(s) { sub(/^[ \t\r]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
function flush() { if (kind == "profile" && path != "") printf "profile\t%s\t%s\t%s\t%s\n", rel, path, def, name; kind = "" }
/^[ \t]*[;#]/ { next }
/^[ \t]*\[/ {
    flush()
    sec = trim($0)
    if (sec ~ /^\[Profile/) { kind = "profile"; rel = "0"; path = ""; def = "0"; name = "" }
    else if (any == "1" || sec ~ /^\[Install/) kind = "install"
    else kind = "other"
    next
}
{
    k = trim($1)
    v = $0
    sub(/^[^=]*=/, "", v)
    v = trim(v)
    if (kind == "profile") {
        if (k == "IsRelative") rel = v
        else if (k == "Path") path = v
        else if (k == "Default") def = v
        else if (k == "Name") name = v
    } else if (kind == "install" && k == "Default") {
        printf "install\t%s\n", v
    }
}
END { flush() }' "$1"
}

first_install() {
    awk -F'\t' '$1 == "install" && $2 != "" { print $2; exit }'
}

absolute() {
    case "$3" in
        /*) printf '%s' "${3%/}" ;;
        *) [ "$2" = 1 ] && printf '%s' "${1%/}/${3%/}" ;;
    esac
}

pick() {
    root="$1"
    pick_dir=""
    pick_why=""
    pick_err=""
    p=""
    if [ -f "$root/installs.ini" ]; then
        p="$(parse "$root/installs.ini" 1 | first_install)"
        pick_why="installs.ini default"
    fi
    if [ -z "$p" ]; then
        p="$(parse "$root/profiles.ini" 0 | first_install)"
        pick_why="profiles.ini install default"
    fi
    if [ -n "$p" ]; then
        d="$(absolute "$root" 1 "$p")"
        if [ -n "$d" ] && [ -d "$d" ]; then
            pick_dir="$d"
            return 0
        fi
        pick_err="install default profile does not exist: $p"
        return 1
    fi
    all="$(parse "$root/profiles.ini" 0 | awk -F'\t' '$1 == "profile"')"
    marked="$(printf '%s\n' "$all" | awk -F'\t' '$1 == "profile" && $4 == "1"')"
    count="$(printf '%s' "$marked" | awk 'END { print NR }')"
    pick_why="profile with Default=1"
    if [ "$count" -eq 0 ]; then
        marked="$all"
        count="$(printf '%s' "$marked" | awk 'END { print NR }')"
        pick_why="only profile"
        if [ "$count" -eq 0 ]; then
            pick_err="profiles.ini lists no profile"
            return 1
        fi
        if [ "$count" -gt 1 ]; then
            pick_err="no default profile is marked and $count profiles exist"
            return 1
        fi
    elif [ "$count" -gt 1 ]; then
        pick_err="$count profiles are marked Default=1"
        return 1
    fi
    IFS="$TAB" read -r _ rel path _ <<EOF
$marked
EOF
    d="$(absolute "$root" "$rel" "$path")"
    if [ -z "$d" ]; then
        pick_err="profile path is relative but IsRelative is not 1: $path"
        return 1
    fi
    if [ ! -d "$d" ]; then
        pick_err="profile directory does not exist: $d"
        return 1
    fi
    pick_dir="$d"
    return 0
}

targets() {
    list="$(roots)"
    [ -z "$list" ] && return 0
    while IFS="$TAB" read -r label root; do
        if pick "$root"; then
            printf 'ok\t%s\t%s\t%s\t%s\n' "$label" "$root" "$pick_dir" "$pick_why"
        else
            printf 'err\t%s\t%s\t%s\t-\n' "$label" "$root" "$pick_err"
        fi
    done <<EOF
$list
EOF
}

block_css() {
    printf '%s\n%s\n%s\n' "$CSS_BEGIN" '@import url("shoji-zen.css");' "$CSS_END"
}

block_js() {
    printf '%s\n%s\n%s\n' "$JS_BEGIN" "user_pref(\"$PREF\", true);" "$JS_END"
}

has_block() {
    grep -qxF "$2" "$1" 2>/dev/null
}

balanced() {
    b="$(grep -cxF "$2" "$1" 2>/dev/null)"
    e="$(grep -cxF "$3" "$1" 2>/dev/null)"
    [ "$b" = "$e" ] && [ "${b:-0}" -le 1 ]
}

strip_block() {
    awk -v b="$2" -v e="$3" '$0 == b { skip = 1; next } $0 == e { skip = 0; next } !skip' "$1"
}

blank_only() {
    ! grep -q '[^[:space:]]' "$1"
}

backup_once() {
    [ -e "$1.shoji-backup" ] || cp -p "$1" "$1.shoji-backup"
}

drop_backup() {
    if [ -f "$1.shoji-backup" ] && cmp -s "$1.shoji-backup" "$1"; then
        rm -f "$1.shoji-backup"
    fi
}

user_pref_state() {
    [ -f "$1" ] || { printf 'none'; return; }
    line="$(strip_block "$1" "$JS_BEGIN" "$JS_END" | grep -E "^[[:space:]]*user_pref\([[:space:]]*\"$PREF\"" | tail -n 1)"
    case "$line" in
        "") printf 'none' ;;
        *true*) printf 'true' ;;
        *) printf 'false' ;;
    esac
}

precheck() {
    dir="$1"
    chrome="$dir/chrome"
    if [ -L "$chrome" ]; then
        warn "$chrome is a symlink, not modified. Link or copy shoji-zen.css there manually."
        return 1
    fi
    if [ -e "$chrome" ] && [ ! -d "$chrome" ]; then
        warn "$chrome exists and is not a directory"
        return 1
    fi
    for f in "$chrome/shoji-zen.css" "$chrome/userChrome.css" "$dir/user.js"; do
        if [ -L "$f" ]; then
            warn "$f is a symlink, not modified. Edit its target by hand."
            return 1
        fi
        if [ -e "$f" ] && [ ! -f "$f" ]; then
            warn "$f exists and is not a regular file"
            return 1
        fi
    done
    if ! balanced "$chrome/userChrome.css" "$CSS_BEGIN" "$CSS_END"; then
        warn "$chrome/userChrome.css has a damaged shoji-zen block. Fix it by hand."
        return 1
    fi
    if ! balanced "$dir/user.js" "$JS_BEGIN" "$JS_END"; then
        warn "$dir/user.js has a damaged shoji-zen block. Fix it by hand."
        return 1
    fi
    return 0
}

write_css_import() {
    f="$1/chrome/userChrome.css"
    tmp="$f.shoji-tmp.$$"
    if [ ! -e "$f" ]; then
        block_css > "$tmp" && mv -f "$tmp" "$f"
        return
    fi
    has_block "$f" "$CSS_BEGIN" && return 0
    backup_once "$f" || return 1
    cp -p "$f" "$tmp" || return 1
    case "$(head -n 1 "$f")" in
        @charset*) { head -n 1 "$f"; block_css; tail -n +2 "$f"; } > "$tmp" ;;
        *) { block_css; cat "$f"; } > "$tmp" ;;
    esac && mv -f "$tmp" "$f"
}

write_user_js() {
    f="$1/user.js"
    tmp="$f.shoji-tmp.$$"
    has_block "$f" "$JS_BEGIN" && return 0
    case "$(user_pref_state "$f")" in
        true) return 0 ;;
        false)
            warn "$f sets $PREF to false. Remove that line or set it to true."
            return 2
            ;;
    esac
    if [ ! -e "$f" ]; then
        block_js > "$tmp" && mv -f "$tmp" "$f"
        return
    fi
    backup_once "$f" || return 1
    cp -p "$f" "$tmp" || return 1
    {
        cat "$f"
        if [ -s "$f" ] && [ "$(tail -c 1 "$f" | wc -l | tr -d ' ')" = 0 ]; then
            printf '\n'
        fi
        block_js
    } > "$tmp" && mv -f "$tmp" "$f"
}

install_one() {
    dir="$1"
    precheck "$dir" || return 2
    chrome="$dir/chrome"
    mkdir -p "$chrome" || { warn "cannot create $chrome"; return 1; }
    tmp="$chrome/.shoji-zen.css.$$"
    if ! cp "$src" "$tmp" || ! mv -f "$tmp" "$chrome/shoji-zen.css"; then
        rm -f "$tmp"
        warn "cannot write $chrome/shoji-zen.css"
        return 1
    fi
    write_css_import "$dir" || { warn "cannot update $chrome/userChrome.css"; return 1; }
    write_user_js "$dir"
    rc=$?
    [ "$rc" -eq 1 ] && warn "cannot update $dir/user.js"
    grep -qxF "$dir" "$managed" 2>/dev/null || printf '%s\n' "$dir" >> "$managed"
    return "$rc"
}

remove_file_block() {
    f="$1"
    [ -e "$f" ] || [ -L "$f" ] || return 0
    has_block "$f" "$2" || return 0
    if [ -L "$f" ]; then
        warn "$f is a symlink, not modified. Remove the shoji-zen lines by hand."
        return 2
    fi
    tmp="$f.shoji-tmp.$$"
    cp -p "$f" "$tmp" && strip_block "$f" "$2" "$3" > "$tmp" || { rm -f "$tmp"; return 1; }
    if [ -f "$f.shoji-backup" ] && ! cmp -s "$tmp" "$f.shoji-backup"; then
        alt="$tmp.alt"
        strip_block "$f" "$2" "$3" | awk '{ if (n++) printf "\n"; printf "%s", $0 }' > "$alt"
        if cmp -s "$alt" "$f.shoji-backup"; then
            cat "$alt" > "$tmp"
        fi
        rm -f "$alt"
    fi
    if blank_only "$tmp"; then
        rm -f "$tmp" "$f"
    else
        mv -f "$tmp" "$f"
    fi
    drop_backup "$f"
    return 0
}

remove_one() {
    dir="$1"
    rc=0
    css="$dir/chrome/shoji-zen.css"
    if [ -L "$css" ]; then
        warn "$css is a symlink, not modified."
        rc=2
    elif [ -f "$css" ]; then
        rm -f "$css" || rc=1
    fi
    remove_file_block "$dir/chrome/userChrome.css" "$CSS_BEGIN" "$CSS_END"
    r=$?
    [ "$r" -gt "$rc" ] && rc=$r
    remove_file_block "$dir/user.js" "$JS_BEGIN" "$JS_END"
    r=$?
    [ "$r" -gt "$rc" ] && rc=$r
    return "$rc"
}

cmd_detect() {
    list="$(roots)"
    if [ -z "$list" ]; then
        warn "no Zen installation found (looked for profiles.ini in ~/.zen, \$XDG_CONFIG_HOME/zen and the Flatpak data directory)"
        return 1
    fi
    printf '%s\n' "$list"
}

cmd_status() {
    list="$(targets)"
    if [ -z "$list" ]; then
        warn "no Zen installation found"
        return 1
    fi
    rc=0
    while IFS="$TAB" read -r kind label root dir why; do
        if [ "$kind" != ok ]; then
            printf '%s: %s: error: %s\n' "$label" "$root" "$dir"
            rc=1
            continue
        fi
        printf '%s: %s\n  profile: %s (%s)\n' "$label" "$root" "$dir" "$why"
        css="$dir/chrome/shoji-zen.css"
        if [ -L "$css" ]; then
            s="symlink, not managed"
        elif [ ! -f "$css" ]; then
            s="not installed"
        elif [ -f "$src" ] && ! cmp -s "$src" "$css"; then
            s="installed, differs from the latest generated file"
        else
            s="installed"
        fi
        printf '  stylesheet: %s\n' "$s"
        uc="$dir/chrome/userChrome.css"
        if has_block "$uc" "$CSS_BEGIN"; then
            s="import present"
        elif [ -e "$uc" ]; then
            s="exists, no shoji import"
        else
            s="absent"
        fi
        printf '  userChrome.css: %s\n' "$s"
        uj="$dir/user.js"
        if has_block "$uj" "$JS_BEGIN"; then
            s="enabled by shoji block"
        else
            case "$(user_pref_state "$uj")" in
                true) s="enabled in user.js" ;;
                false) s="disabled in user.js" ;;
                *) s="not set in user.js" ;;
            esac
        fi
        printf '  %s: %s\n' "$PREF" "$s"
    done <<EOF
$list
EOF
    printf '%s\n' "Restart Zen to load changes. Live reload is not supported."
    return "$rc"
}

cmd_apply() {
    if [ ! -f "$src" ]; then
        warn "no generated stylesheet at $src, run the Matugen theme step first"
        return 1
    fi
    list="$(targets)"
    if [ -z "$list" ]; then
        warn "no Zen installation found"
        return 1
    fi
    mkdir -p "$zdir" || return 1
    done_n=0
    fail_n=0
    while IFS="$TAB" read -r kind label root dir why; do
        if [ "$kind" != ok ]; then
            warn "$label ($root): $dir"
            fail_n=$((fail_n + 1))
            continue
        fi
        install_one "$dir"
        r=$?
        if [ "$r" -eq 0 ]; then
            printf '%s\n' "zen: themed $dir"
            done_n=$((done_n + 1))
        elif [ "$r" -eq 2 ] && [ -f "$dir/chrome/shoji-zen.css" ] && cmp -s "$src" "$dir/chrome/shoji-zen.css"; then
            printf '%s\n' "zen: themed $dir with warnings"
            done_n=$((done_n + 1))
            fail_n=$((fail_n + 1))
        else
            fail_n=$((fail_n + 1))
        fi
    done <<EOF
$list
EOF
    [ "$done_n" -eq 0 ] && return 1
    [ "$fail_n" -gt 0 ] && return 2
    return 0
}

cmd_remove() {
    all="$(
        {
            [ -f "$managed" ] && cat "$managed"
            targets | awk -F'\t' '$1 == "ok" { print $4 }'
        } | awk 'NF && !seen[$0]++'
    )"
    [ -z "$all" ] && { rm -f "$managed"; return 0; }
    keep=""
    rc=0
    while IFS= read -r dir; do
        if [ ! -d "$dir" ]; then
            continue
        fi
        remove_one "$dir"
        r=$?
        if [ "$r" -ne 0 ]; then
            keep="$keep$dir
"
            [ "$r" -gt "$rc" ] && rc=$r
        else
            printf '%s\n' "zen: removed shoji content from $dir"
        fi
    done <<EOF
$all
EOF
    if [ -n "$keep" ]; then
        mkdir -p "$zdir" && printf '%s' "$keep" > "$managed"
    else
        rm -f "$managed"
    fi
    return "$rc"
}

case "$cmd" in
    detect) cmd_detect ;;
    status) cmd_status ;;
    apply) cmd_apply ;;
    remove) cmd_remove ;;
    *) usage ;;
esac
