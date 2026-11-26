import subprocess
from powerline_shell.utils import BasicSegment


def run(cmd, stdin=b""):
    try:
        return subprocess.run(cmd, input=stdin, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL, timeout=2)
    except (OSError, subprocess.TimeoutExpired):
        return None


def can_sign(key):
    # The agent's per-keygrip cached flag doesn't track whether signing will
    # prompt (a cached subkey can unlock the signing key), so do a throwaway
    # signature instead. --pinentry-mode error fails at once rather than
    # prompting.
    p = run(["gpg", "--batch", "--no-tty", "--no-autostart",
             "--pinentry-mode", "error", "--local-user", key,
             "--detach-sign", "--output", "/dev/null", "-"], b"test")
    return p is not None and p.returncode == 0


class Segment(BasicSegment):
    def add_to_powerline(self):
        p = run(["git", "config", "--get", "user.signingkey"])
        key = p.stdout.decode("utf-8").strip() if p else ""
        if not key:
            return
        p = run(["gpg", "--batch", "--list-secret-keys", key])
        if p is None or p.returncode != 0:
            return
        theme = self.powerline.theme
        if can_sign(key):
            self.powerline.append(' \U0001F513 gpg ',
                                  theme.GPG_CACHED_FG, theme.GPG_CACHED_BG)
        else:
            self.powerline.append(' \U0001F512 gpg ',
                                  theme.GPG_LOCKED_FG, theme.GPG_LOCKED_BG)
