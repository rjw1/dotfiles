#!/usr/bin/env bash
#script to set up my dotfile symlinks


# Make sure dirs exist
mkdir -p ~/.bundle ~/.bundles ~/.ssh ~/.config/powerline-shell ~/.config/ghostty ~/.config/coc/extensions

# Make sure .bashrc.local.d exists
mkdir -p ~/.bashrc.local.d

# Make dotfile symlinks exist
for dotfile in bashrc mrconfig gemrc ssh/config ackrc bashrc.d bundle/config fabricrc gitconfig vimrc config/nvim config/ghostty/config config/powerline-shell/config.json config/coc/extensions/package.json
do
  if [ ! -h ~/.${dotfile} ]
  then
    echo "$dotfile not a symlink"
    rm -f ~/.${dotfile}
    ln -s ~/git/rjw1/dotfiles/_${dotfile} ~/.${dotfile}
  else
    echo "$dotfile is a symlink"
  fi
done

# Make files symlinks exist
# ingore shellcheck because I'm optimizing prematurely here.
# can be removed if more than one file
# shellcheck disable=SC2043
for file in Brewfile
do
  if [ ! -h ~/${file} ]
  then
    echo "$file not a symlink"
    rm -f ~/${file}
    ln -s ~/git/rjw1/dotfiles/${file} ~/${file}
  else
    echo "$file is a symlink"
  fi
done

# Install LaunchAgents: Homebrew's ssh-agent, and forgetting old GPG
# passphrases. Copied rather than symlinked so launchd loads a plain file
# owned by the user.
if [ "$(uname)" = "Darwin" ]; then
  mkdir -p ~/Library/LaunchAgents
  for plist in local.homebrew.ssh-agent.plist local.gpg-forget.plist
  do
    if ! cmp -s ~/git/rjw1/dotfiles/_Library/LaunchAgents/${plist} ~/Library/LaunchAgents/${plist}
    then
      echo "$plist installing"
      launchctl bootout gui/"$(id -u)" ~/Library/LaunchAgents/${plist} 2>/dev/null
      cp ~/git/rjw1/dotfiles/_Library/LaunchAgents/${plist} ~/Library/LaunchAgents/${plist}
      launchctl bootstrap gui/"$(id -u)" ~/Library/LaunchAgents/${plist}
    else
      echo "$plist is installed"
    fi
  done
fi
