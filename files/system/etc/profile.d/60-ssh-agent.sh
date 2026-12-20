# For the desktop session: start-cosmic runs a login shell and passes this on to apps such as VS Code.
# Leave SSH logins alone, so they use the forwarded agent or none.
if [ -z "${SSH_AUTH_SOCK:-}" ] && [ -z "${SSH_CONNECTION:-}" ]; then
    export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
fi
