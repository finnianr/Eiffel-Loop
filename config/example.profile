# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.
# see /usr/share/doc/bash/examples/startup-files for examples.
# the files are located in the bash-doc package.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# if running bash
if [ -n "$BASH_VERSION" ]; then
    # include .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
	. "$HOME/.bashrc"
    fi
fi

# Language Eiffel
export EIFFEL=$HOME/Dev/Eiffel
export ISE_VERSION=26.09
export ISE_EIFFEL=/usr/local/Eiffel_$ISE_VERSION
export ISE_LIBRARY=$ISE_EIFFEL
export ISE_PLATFORM=linux-x86-64
export ISE_PRECOMP=$HOME/.es/eiffel_user_files/$ISE_VERSION/precomp/spec/$ISE_PLATFORM

# Search path
# Mimic MS Windows distinction between user path and system path

export USER_PATH=$ISE_EIFFEL/studio/spec/$ISE_PLATFORM/bin:$ISE_EIFFEL/tools/spec/$ISE_PLATFORM/bin:$ISE_EIFFEL/library/gobo/spec/$ISE_PLATFORM/bin

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    USER_PATH="$HOME/.local/bin:$USER_PATH"
fi

export SYSTEM_PATH=$PATH
export PATH=$SYSTEM_PATH:$USER_PATH

