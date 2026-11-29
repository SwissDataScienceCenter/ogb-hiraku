#!/bin/bash

# Coding agents are optional for sessions built from this repository.
if [[ "${HIRAKU_INSTALL_AGENTS:-}" != "1" ]]; then
    return 0 2>/dev/null || exit 0
fi

setup_node_tools() {
    local -a packages=()
    export NVM_DIR="${HOME}/.nvm"

    if [ ! -s "${NVM_DIR}/nvm.sh" ]; then
        (
            set -o pipefail
            curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh |
                PROFILE=/dev/null bash
        ) || return 1
    fi

    # shellcheck source=/dev/null
    . "${NVM_DIR}/nvm.sh" || return 1
    nvm use --silent 24 >/dev/null 2>&1 || nvm install 24 || return 1

    command -v pi >/dev/null 2>&1 || packages+=("@earendil-works/pi-coding-agent")
    command -v claude >/dev/null 2>&1 || packages+=("@anthropic-ai/claude-code")
    command -v codex >/dev/null 2>&1 || packages+=("@openai/codex")

    if ((${#packages[@]})); then
        npm install --global "${packages[@]}" || return 1
    fi
}

append_bashrc_line() {
    grep -Fqx -- "$1" "${HOME}/.bashrc" 2>/dev/null || printf '\n%s\n' "$1" >> "${HOME}/.bashrc"
}

setup_agent_configuration() {
    local work_dir="${RENKU_WORKING_DIR:-/home/renku/work}"
    local extension_dir="${work_dir}/.pi/agent/extensions"

    mkdir -p "${extension_dir}" "${work_dir}/.claude" "${work_dir}/.codex" || return 1
    append_bashrc_line 'export NVM_DIR="$HOME/.nvm"' || return 1
    append_bashrc_line 'if [ -s "$NVM_DIR/nvm.sh" ]; then . "$NVM_DIR/nvm.sh" && nvm use --silent 24; fi' || return 1
    append_bashrc_line 'export PI_CODING_AGENT_DIR="${RENKU_WORKING_DIR:-/home/renku/work}/.pi/agent"' || return 1
    append_bashrc_line 'export CLAUDE_CONFIG_DIR="${RENKU_WORKING_DIR:-/home/renku/work}/.claude"' || return 1
    append_bashrc_line 'export CODEX_HOME="${RENKU_WORKING_DIR:-/home/renku/work}/.codex"' || return 1
    append_bashrc_line 'export BROWSER=true' || return 1
    append_bashrc_line 'if [[ -f /secrets/.env && -r /secrets/.env ]]; then case $- in *a*) source /secrets/.env ;; *) set -a; source /secrets/.env; set +a ;; esac; fi' || return 1

    cp /workspace/source/sdsc-llm.ts "${extension_dir}/"
}

if ! setup_node_tools; then
    echo "WARNING: Coding agent installation failed; continuing Renku session startup" >&2
fi
if ! setup_agent_configuration; then
    echo "WARNING: Coding agent configuration failed; continuing Renku session startup" >&2
fi
