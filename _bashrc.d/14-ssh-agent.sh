# Homebrew's agent, not Apple's: Apple's LibreSSL build can't load ML-DSA keys
if [ -S ~/.ssh/agent.sock ]; then
  export SSH_AUTH_SOCK=~/.ssh/agent.sock
fi
