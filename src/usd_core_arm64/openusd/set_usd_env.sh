#!/usr/bin/env bash
# Usage: source /path/to/set_usd_env.sh

# Resolve this script's directory (works when sourced)
_usd_script="${BASH_SOURCE[0]:-$0}"
_usd_dir="$(cd "$(dirname "$_usd_script")" && pwd)"

export USD_ROOT="$_usd_dir"

# Prepend helper (avoid duplicates)
_prepend_path() {
  # $1 = var name, $2 = value
  local var="$1" val="$2" cur
  cur="$(eval "printf '%s' \"\${$var-}\"")"
  case ":$cur:" in
    *":$val:"*) : ;; # already present
    *) eval "export $var=\"$val${cur:+:$cur}\"" ;;
  esac
}

_prepend_path PATH        "$USD_ROOT/bin"
_prepend_path PYTHONPATH  "$USD_ROOT/lib/python"
_prepend_path LD_LIBRARY_PATH "$USD_ROOT/lib"

unset -f _prepend_path
unset _usd_script _usd_dir
