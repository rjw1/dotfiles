import json
import os
from powerline_shell.utils import BasicSegment

CONFIG_DIR = os.path.expanduser("~/.config/dalmatian")
# The link dalmatian-tools-use re-points; its variables aren't exported.
TOOLS_ACTIVE = os.path.expanduser("~/git/dxw/dalmatian-tools-active")


def read_key(name, key):
    try:
        with open(os.path.join(CONFIG_DIR, name)) as f:
            return json.load(f).get(key) or ""
    except (OSError, ValueError, AttributeError):
        return ""


def tools_branch():
    """Branch of the checkout dalmatian runs from, or a short SHA if detached.

    Reads HEAD rather than running git, following a worktree's .git file.
    """
    gitdir = os.path.join(os.path.realpath(TOOLS_ACTIVE), ".git")
    try:
        if os.path.isfile(gitdir):
            with open(gitdir) as f:
                gitdir = f.read().strip().split("gitdir: ", 1)[1]
        with open(os.path.join(gitdir, "HEAD")) as f:
            head = f.read().strip()
    except (OSError, IndexError):
        return ""
    if head.startswith("ref: refs/heads/"):
        return head[len("ref: refs/heads/"):]
    return head[:7]


class Segment(BasicSegment):
    def add_to_powerline(self):
        version = read_key("version.json", "version")
        # Mirrors dalmatian-tools' resolve_installation precedence.
        installation = (os.environ.get("DALMATIAN_INSTALLATION")
                        or read_key("installations.json", "default"))
        parts = [p for p in (version, installation) if p]
        if not parts:
            return
        theme = self.powerline.theme
        fg, bg = theme.DALMATIAN_FG, theme.DALMATIAN_BG
        branch = tools_branch()
        if branch and branch != "main":
            parts.append('\u2387 %s' % branch)
            fg, bg = theme.DALMATIAN_BRANCH_FG, theme.DALMATIAN_BRANCH_BG
        self.powerline.append(' \U0001F415 %s ' % ' '.join(parts), fg, bg)
