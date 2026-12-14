#!/bin/sh
root="$(cd "$(dirname "$0")/.." && pwd)"
zen="$root/scripts/zen.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
pass=0
fail=0

assert() {
    desc="$1"
    shift
    if "$@"; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        printf 'FAIL: %s\n' "$desc"
    fi
}

eq() { [ "$1" = "$2" ]; }
count() { grep -cxF "$1" "$2" 2>/dev/null; }
has_text() { printf '%s' "$out" | grep -q -- "$1"; }
absent() { for p in "$@"; do [ ! -e "$p" ] && [ ! -L "$p" ] || return 1; done; }

n=0
fresh() {
    n=$((n + 1))
    HOME="$work/h$n"
    export HOME
    unset XDG_CONFIG_HOME XDG_STATE_HOME
    state="$HOME/.local/state/shoji"
    X="$HOME/.config/zen"
    mkdir -p "$state/zen" "$X"
    printf ':root { --shoji-zen-primary: #112233; }\n' > "$state/zen/shoji-zen.css"
}

run() {
    out="$(sh "$zen" "$@" 2>&1)"
    rc=$?
}

single() {
    mkdir -p "$X/Profiles/abc.Default (release)" "$X/Profiles/other"
    cat > "$X/profiles.ini" <<INI
[Install4F96D1932A9F858E]
Default=Profiles/abc.Default (release)
Locked=1

[Profile1]
Name=Default (release)
IsRelative=1
Path=Profiles/abc.Default (release)
Default=1

[Profile0]
Name=other
IsRelative=1
Path=Profiles/other

[General]
StartWithLastProfile=1
Version=2
INI
    P="$X/Profiles/abc.Default (release)"
}

simple() {
    mkdir -p "$X/p1"
    printf '[Profile0]\nName=a\nIsRelative=1\nPath=p1\nDefault=1\n' > "$X/profiles.ini"
    P="$X/p1"
}

fresh
rmdir "$X"
run detect
assert "detect fails without install" eq "$rc" 1
assert "detect message" has_text 'no Zen installation'
run apply
assert "apply fails without install" eq "$rc" 1

fresh
single
run detect
assert "detect finds native root" eq "$rc" 0
run apply
assert "apply ok" eq "$rc" 0
assert "css installed" test -f "$P/chrome/shoji-zen.css"
assert "css content" cmp -s "$state/zen/shoji-zen.css" "$P/chrome/shoji-zen.css"
assert "other profile untouched" absent "$X/Profiles/other/chrome"
assert "userChrome import once" eq "$(count '@import url("shoji-zen.css");' "$P/chrome/userChrome.css")" 1
assert "user.js pref" grep -q 'legacyUserProfileCustomizations.stylesheets", true' "$P/user.js"
assert "managed list" grep -qxF "$P" "$state/zen/managed"
before="$(cksum "$P/chrome/shoji-zen.css" "$P/chrome/userChrome.css" "$P/user.js")"
run apply
assert "second apply ok" eq "$rc" 0
assert "idempotent" eq "$before" "$(cksum "$P/chrome/shoji-zen.css" "$P/chrome/userChrome.css" "$P/user.js")"
assert "no backup for fresh files" absent "$P/chrome/userChrome.css.shoji-backup"
printf ':root { --shoji-zen-primary: #445566; }\n' > "$state/zen/shoji-zen.css"
run apply
assert "regeneration updates css" cmp -s "$state/zen/shoji-zen.css" "$P/chrome/shoji-zen.css"
run status
assert "status ok" eq "$rc" 0
assert "status says installed" has_text 'stylesheet: installed$'
assert "status mentions restart" has_text 'Restart Zen'
assert "status mentions pref" has_text 'enabled by shoji block'
printf 'x\n' > "$state/zen/shoji-zen.css"
run status
assert "status shows stale" has_text 'differs'
run remove
assert "remove ok" eq "$rc" 0
assert "files removed" absent "$P/chrome/shoji-zen.css" "$P/chrome/userChrome.css" "$P/user.js"
assert "managed cleared" absent "$state/zen/managed"
run remove
assert "remove twice ok" eq "$rc" 0

fresh
simple
mkdir -p "$P/chrome"
printf 'toolbar { color: red; }' > "$P/chrome/userChrome.css"
printf 'user_pref("a.b", 1);' > "$P/user.js"
cp "$P/chrome/userChrome.css" "$work/uc.orig"
cp "$P/user.js" "$work/uj.orig"
printf 'keep\n' > "$P/chrome/own.css"
run apply
assert "apply preserves ok" eq "$rc" 0
assert "existing css kept" grep -qF 'toolbar { color: red; }' "$P/chrome/userChrome.css"
assert "import comes first" eq "$(head -n 1 "$P/chrome/userChrome.css")" '/* shoji-zen:begin */'
assert "existing user.js kept" grep -qF 'user_pref("a.b", 1);' "$P/user.js"
assert "user.js block once" eq "$(count '// shoji-zen:begin' "$P/user.js")" 1
assert "css backup" cmp -s "$work/uc.orig" "$P/chrome/userChrome.css.shoji-backup"
assert "js backup" cmp -s "$work/uj.orig" "$P/user.js.shoji-backup"
run apply
assert "still one import" eq "$(count '@import url("shoji-zen.css");' "$P/chrome/userChrome.css")" 1
assert "still one js block" eq "$(count '// shoji-zen:begin' "$P/user.js")" 1
run remove
assert "remove restores css exactly" cmp -s "$work/uc.orig" "$P/chrome/userChrome.css"
assert "remove restores user.js exactly" cmp -s "$work/uj.orig" "$P/user.js"
assert "backups dropped" absent "$P/chrome/userChrome.css.shoji-backup" "$P/user.js.shoji-backup"
assert "foreign css kept" test -f "$P/chrome/own.css"

fresh
simple
mkdir -p "$P/chrome"
printf 'a { b: c; }\n' > "$P/chrome/userChrome.css"
printf 'user_pref("a.b", 1);\n' > "$P/user.js"
cp "$P/chrome/userChrome.css" "$work/uc.orig"
cp "$P/user.js" "$work/uj.orig"
run apply
run remove
assert "newline-terminated css restored" cmp -s "$work/uc.orig" "$P/chrome/userChrome.css"
assert "newline-terminated user.js restored" cmp -s "$work/uj.orig" "$P/user.js"

fresh
simple
mkdir -p "$P/chrome"
printf '@charset "UTF-8";\nbody { x: y; }\n' > "$P/chrome/userChrome.css"
cp "$P/chrome/userChrome.css" "$work/uc.orig"
run apply
assert "charset stays first" eq "$(head -n 1 "$P/chrome/userChrome.css")" '@charset "UTF-8";'
assert "import after charset" eq "$(sed -n 2p "$P/chrome/userChrome.css")" '/* shoji-zen:begin */'
run remove
assert "charset file restored" cmp -s "$work/uc.orig" "$P/chrome/userChrome.css"

fresh
mkdir -p "$HOME/elsewhere/abs prof"
printf '[Profile0]\nName=a\nIsRelative=0\nPath=%s/elsewhere/abs prof\nDefault=1\n' "$HOME" > "$X/profiles.ini"
run apply
assert "absolute path profile" test -f "$HOME/elsewhere/abs prof/chrome/shoji-zen.css"

fresh
mkdir -p "$X/a" "$X/b"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=a\nDefault=1\n\n[Install1]\nDefault=b\n\n[Profile1]\nName=b\nIsRelative=1\nPath=b\n' > "$X/profiles.ini"
run apply
assert "install default wins" test -f "$X/b/chrome/shoji-zen.css"
assert "default flag loses to install" absent "$X/a/chrome"

fresh
mkdir -p "$X/a" "$X/b"
printf '[Install1]\nDefault=a\n' > "$X/installs.ini"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=a\n\n[Install9]\nDefault=b\n' > "$X/profiles.ini"
run apply
assert "installs.ini wins over profiles.ini" test -f "$X/a/chrome/shoji-zen.css"
assert "profiles.ini install loses" absent "$X/b/chrome"

fresh
mkdir -p "$X/a"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=a\n' > "$X/profiles.ini"
run apply
assert "single profile fallback" test -f "$X/a/chrome/shoji-zen.css"

fresh
mkdir -p "$X/a" "$X/b"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=a\n\n[Profile1]\nName=b\nIsRelative=1\nPath=b\n' > "$X/profiles.ini"
run apply
assert "no default is an error" eq "$rc" 1
assert "no default writes nothing" absent "$X/a/chrome" "$X/b/chrome"
assert "no default message" has_text 'no default profile'

fresh
mkdir -p "$X/a" "$X/b"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=a\nDefault=1\n\n[Profile1]\nName=b\nIsRelative=1\nPath=b\nDefault=1\n' > "$X/profiles.ini"
run apply
assert "two defaults is an error" eq "$rc" 1
assert "two defaults writes nothing" absent "$X/a/chrome" "$X/b/chrome"

fresh
printf '[Profile0]\nName=a\nIsRelative=1\nPath=gone\nDefault=1\n' > "$X/profiles.ini"
run apply
assert "missing profile dir is an error" eq "$rc" 1
assert "missing profile message" has_text 'does not exist'
printf '[Profile0]\nName=a\nIsRelative=0\nPath=relative/oops\nDefault=1\n' > "$X/profiles.ini"
run apply
assert "relative path without IsRelative is an error" eq "$rc" 1

fresh
mkdir -p "$HOME/.zen/n" "$X/x"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=n\nDefault=1\n' > "$HOME/.zen/profiles.ini"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=x\nDefault=1\n' > "$X/profiles.ini"
run apply
assert "legacy ~/.zen wins" test -f "$HOME/.zen/n/chrome/shoji-zen.css"
assert "xdg ignored when ~/.zen exists" absent "$X/x/chrome"

fresh
FP="$HOME/.var/app/app.zen_browser.zen/.zen"
mkdir -p "$X/n" "$FP/f"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=n\nDefault=1\n' > "$X/profiles.ini"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=f\nDefault=1\n' > "$FP/profiles.ini"
run apply
assert "native themed" test -f "$X/n/chrome/shoji-zen.css"
assert "flatpak themed" test -f "$FP/f/chrome/shoji-zen.css"
run remove
assert "both removed" absent "$X/n/chrome/shoji-zen.css" "$FP/f/chrome/shoji-zen.css"

fresh
FP="$HOME/.var/app/app.zen_browser.zen/config/zen"
mkdir -p "$FP/f"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=f\nDefault=1\n' > "$FP/profiles.ini"
run apply
assert "flatpak xdg layout" test -f "$FP/f/chrome/shoji-zen.css"

fresh
mkdir -p "$X/n" "$HOME/.var/app/app.zen_browser.zen/.zen"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=n\nDefault=1\n' > "$X/profiles.ini"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=gone\nDefault=1\n' > "$HOME/.var/app/app.zen_browser.zen/.zen/profiles.ini"
run apply
assert "partial failure exit" eq "$rc" 2
assert "healthy install still themed" test -f "$X/n/chrome/shoji-zen.css"

fresh
single
mkdir -p "$P/chrome" "$work/t$n"
printf 'target\n' > "$work/t$n/uc"
ln -s "$work/t$n/uc" "$P/chrome/userChrome.css"
run apply
assert "symlinked userChrome refused" eq "$rc" 1
assert "symlink target untouched" eq "$(cat "$work/t$n/uc")" target
assert "nothing else written on conflict" absent "$P/chrome/shoji-zen.css" "$P/user.js"
assert "conflict message names symlink" has_text 'symlink'

fresh
single
mkdir -p "$work/tc$n"
ln -s "$work/tc$n" "$P/chrome"
run apply
assert "symlinked chrome refused" eq "$rc" 1
assert "symlinked chrome untouched" test -z "$(ls -A "$work/tc$n")"

fresh
single
mkdir -p "$P/chrome"
printf 'mine\n' > "$work/mine$n"
ln -s "$work/mine$n" "$P/chrome/shoji-zen.css"
run apply
assert "symlinked stylesheet refused" eq "$rc" 1
assert "symlinked stylesheet untouched" eq "$(cat "$work/mine$n")" mine

fresh
single
printf 'user_pref("x", 1);\n' > "$work/uj$n"
ln -s "$work/uj$n" "$P/user.js"
run apply
assert "symlinked user.js refused" eq "$rc" 1
assert "symlinked user.js untouched" eq "$(cat "$work/uj$n")" 'user_pref("x", 1);'
assert "no stylesheet when user.js is a symlink" absent "$P/chrome/shoji-zen.css"

fresh
single
printf 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", false);\n' > "$P/user.js"
run apply
assert "pref disabled by user warns" eq "$rc" 2
assert "css still installed" test -f "$P/chrome/shoji-zen.css"
assert "user.js left alone" eq "$(count '// shoji-zen:begin' "$P/user.js")" 0
assert "warning text" has_text 'false'
run status
assert "status shows disabled pref" has_text 'disabled in user.js'

fresh
single
printf 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);\n' > "$P/user.js"
run apply
assert "user enabled pref accepted" eq "$rc" 0
assert "no duplicate pref block" eq "$(count '// shoji-zen:begin' "$P/user.js")" 0
run remove
assert "user pref survives remove" grep -q 'stylesheets", true' "$P/user.js"

fresh
single
mkdir -p "$P/chrome"
printf '/* shoji-zen:begin */\n@import url("shoji-zen.css");\n' > "$P/chrome/userChrome.css"
run apply
assert "damaged block refused" eq "$rc" 1
assert "damaged block untouched" eq "$(wc -l < "$P/chrome/userChrome.css" | tr -d ' ')" 2

fresh
single
run apply
mv "$P/chrome/userChrome.css" "$work/real$n"
ln -s "$work/real$n" "$P/chrome/userChrome.css"
run remove
assert "remove refuses symlink target" eq "$rc" 2
assert "symlink target keeps block" eq "$(count '/* shoji-zen:begin */' "$work/real$n")" 1
assert "other managed files removed" absent "$P/chrome/shoji-zen.css"
assert "failed profile stays managed" grep -qxF "$P" "$state/zen/managed"

fresh
single
rm "$state/zen/shoji-zen.css"
run apply
assert "missing generated css is an error" eq "$rc" 1
assert "nothing written without css" absent "$P/chrome"

fresh
run bogus
assert "unknown command" eq "$rc" 64

fake="$work/fakebin"
mkdir -p "$fake"
cat > "$fake/matugen" <<'FAKE'
#!/bin/sh
cfg=""
while [ $# -gt 0 ]; do
    [ "$1" = "--config" ] && cfg="$2"
    shift
done
awk -F' = ' '/^input_path/ { gsub(/["\047]/, "", $2); i = $2 } /^output_path/ { gsub(/["\047]/, "", $2); print i "\t" $2 }' "$cfg" | while IFS="	" read -r in out; do
    mkdir -p "$(dirname "$out")"
    sed -E 's/\{\{ *colors\.[a-z_]+\.(default|dark|light)\.hex *\}\}/#123456/g' "$in" > "$out"
done
FAKE
chmod +x "$fake/matugen"
saved="$PATH"

fresh
single
PATH="$fake:$saved"
sh "$root/scripts/theme.sh" "$root" "$state" /dev/null zen 12 scheme-tonal-spot dark true >/dev/null 2>&1
rc=$?
PATH="$saved"
assert "theme.sh exits 0 with zen" eq "$rc" 0
assert "theme.sh installs stylesheet" test -f "$P/chrome/shoji-zen.css"
assert "rendered css has no unresolved variables" test -z "$(grep -F '{{' "$P/chrome/shoji-zen.css")"
assert "rendered css has prefix" grep -q -- '--shoji-zen-primary: #123456;' "$P/chrome/shoji-zen.css"
assert "theme.sh wires import" eq "$(count '@import url("shoji-zen.css");' "$P/chrome/userChrome.css")" 1
PATH="$fake:$saved"
sh "$root/scripts/theme.sh" "$root" "$state" /dev/null "" 12 scheme-tonal-spot dark true >/dev/null 2>&1
rc=$?
PATH="$saved"
assert "theme.sh disable exits 0" eq "$rc" 0
assert "theme.sh disable removes content" absent "$P/chrome/shoji-zen.css" "$P/chrome/userChrome.css" "$P/user.js"

fresh
mkdir -p "$X"
printf '[Profile0]\nName=a\nIsRelative=1\nPath=gone\nDefault=1\n' > "$X/profiles.ini"
PATH="$fake:$saved"
sh "$root/scripts/theme.sh" "$root" "$state" /dev/null zen 12 scheme-tonal-spot dark true >/dev/null 2>&1
rc=$?
PATH="$saved"
assert "zen failure does not fail theme.sh" eq "$rc" 0

fresh
PATH="$fake:$saved"
sh "$root/scripts/theme.sh" "$root" "$state" /dev/null zen 12 scheme-tonal-spot dark true >/dev/null 2>&1
rc=$?
PATH="$saved"
assert "theme.sh skips absent Zen" eq "$rc" 0
assert "no zen output without install" absent "$state/zen/shoji-zen.css.managed"

used="$(grep -oE 'colors\.[a-z_]+\.default\.hex' "$root/matugen/templates/zen.css" | sort -u)"
known="$(cat "$root"/matugen/templates/*.json "$root"/matugen/templates/*.conf "$root"/matugen/templates/gtk*.css "$root"/matugen/templates/equicord.css 2>/dev/null | grep -oE 'colors\.[a-z_]+\.default\.hex' | sort -u)"
unknown="$(printf '%s\n' "$used" | while read -r name; do printf '%s\n' "$known" | grep -qxF "$name" || printf '%s\n' "$name"; done)"
assert "template uses only color roles seen in other templates" test -z "$unknown"
assert "template sets renamed toolbar tokens" test -n "$(grep -E '^ +--toolbar-background-color:' "$root/matugen/templates/zen.css")"
assert "template still sets the legacy toolbar token" test -n "$(grep -E '^ +--toolbar-bgcolor:' "$root/matugen/templates/zen.css")"
assert "template overrides the Space background element" test -n "$(grep -E '^#zen-browser-background,' "$root/matugen/templates/zen.css")"
assert "template paints the sidebar container directly" test -n "$(grep -E '^#zen-tabbox-wrapper,' "$root/matugen/templates/zen.css")"
assert "template reaches the Zen wrapper elements" test -n "$(grep -E '^#zen-main-app-wrapper,' "$root/matugen/templates/zen.css")"
assert "template has no jinja comment or block openers" test -z "$(grep -E '\{#|\{%' "$root/matugen/templates/zen.css")"
assert "template variables use the prefix" test -z "$(grep -oE '^ +--shoji-[a-z-]+' "$root/matugen/templates/zen.css" | grep -v -- '--shoji-zen-')"

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
