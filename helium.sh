#!/bin/sh
# Helium downloads Widevine itself once the user agrees to it (Helium >= 0.23.1.1).
# Zypak still has to expose the CDM directory to the sandboxed processes, or the
# CDM downloads but never loads. Zypak skips the path if it doesn't exist yet;
# the CDM only loads after a restart anyway. The resolved path must match the
# one Chromium writes into its hint file.
_REAL_CONFIG="$(realpath "${XDG_CONFIG_HOME}" 2>/dev/null || printf '%s' "${XDG_CONFIG_HOME}")"
export ZYPAK_EXPOSE_WIDEVINE_PATH="${_REAL_CONFIG}/net.imput.helium/WidevineCdm"

# Merge the policies with the host ones.
for proot in "etc/chromium/policies" "etc/static/chromium/policies"; do
  for ptype in managed recommended enrollment; do
    if [ -d "/run/host/$proot/$ptype" ]; then
      mkdir -p "/etc/chromium/policies/$ptype"
      ln -sf "/run/host/$proot/$ptype"/*.json "/etc/chromium/policies/$ptype" 2>/dev/null
    fi
  done
done

if [ -n "${XDG_DATA_HOME}" ]; then
  mkdir -p "${HOME}/.local/share/icons"
  if [ -d "${XDG_DATA_HOME}/icons" ] && [ ! -L "${XDG_DATA_HOME}/icons" ]; then
    cp -an "${XDG_DATA_HOME}/icons"/. "${HOME}/.local/share/icons"/ 2>/dev/null
    rm -rf "${XDG_DATA_HOME}/icons"
  fi
  [ -L "${XDG_DATA_HOME}/icons" ] || ln -s "${HOME}/.local/share/icons" "${XDG_DATA_HOME}/icons"
  [ -L "${XDG_DATA_HOME}/applications" ] && rm -f "${XDG_DATA_HOME}/applications"
  mkdir -p "${XDG_DATA_HOME}/applications"
fi

exec zypak-wrapper /app/lib/helium/helium.real --class=net.imput.helium "$@" --no-default-browser-check
