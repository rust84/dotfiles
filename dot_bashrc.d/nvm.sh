# Put nvm's default Node on PATH for bash.
#
# Fish selects Node itself (nvm.fish, default version in conf.d/00_env.fish).
# When bash is started from fish it inherits that PATH, so if any nvm-managed
# Node is already on PATH, respect it (including an explicit `nvm use`) and
# change nothing. Otherwise pick the newest installed release matching
# nvm_default_version (e.g. 24 -> newest v24.x.y).

_nvm_data="${nvm_data:-${XDG_DATA_HOME:-$HOME/.local/share}/nvm}"
_nvm_ver="${nvm_default_version:-24}"
_nvm_ver="${_nvm_ver#v}"

_nvm_on_path=
IFS=: read -ra _nvm_path_parts <<<"$PATH"
for _p in "${_nvm_path_parts[@]}"; do
    case "$_p" in
        "$_nvm_data"/v*/bin)
            if [ -x "$_p/node" ]; then
                _nvm_on_path=1
                break
            fi
            ;;
    esac
done

if [ -z "$_nvm_on_path" ] && [ -d "$_nvm_data" ]; then
    _nvm_dir=$(
        printf '%s\n' "$_nvm_data/v$_nvm_ver" "$_nvm_data/v$_nvm_ver".* |
            sort -V |
            while IFS= read -r _d; do
                [ -x "$_d/bin/node" ] && printf '%s\n' "$_d"
            done |
            tail -n 1
    )
    if [ -n "$_nvm_dir" ]; then
        export PATH="$_nvm_dir/bin:$PATH"
    fi
fi

unset _nvm_data _nvm_ver _nvm_on_path _nvm_path_parts _p _nvm_dir
