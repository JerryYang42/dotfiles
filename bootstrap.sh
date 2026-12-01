#!/bin/zsh

# vim:fdm=marker

# ENVS                                                                      {{{1
# ==============================================================================
source ~/.env

# Options                                                                   {{{1
# ==============================================================================

setopt EXTENDED_GLOB

# Constants                                                                 {{{1
# ==============================================================================

# Files to link to in $HOME
FILES=(
    "git/.gitconfig"
    "q/.qrc"
    "ripgrep/.ripgreprc"
    "zsh/.zprofile"
    "zsh/.zshrc"
    "zsh/.zshenv"
)

# Files to link to in $HOME/.config
CONFIG_DIRS=(
    "htop/htop"
)

# Files to link to in $HOME/.claude
CLAUDE_FILES=(
    "claude/CLAUDE.md"
    "claude/CodeGraph.md"
    "claude/RTK.md"
    "claude/settings.json"
)

# Directories to link to in $HOME/.claude/skills
CLAUDE_SKILL_DIRS=(
    "claude/skills/aws-sdk-v1-to-v2-migration"
)

RED='\033[0;31m'
GREEN='\033[0;32m'
NO_COLOR='\033[0m'
CLEAR_LINE='\r\033[K'

# Functions                                                                 {{{1
# ==============================================================================

# Display success message
# msg_success "Something succeeded"
function msg_success() {
    declare msg=$1
    printf "${CLEAR_LINE}${GREEN}✔ ${msg}${NO_COLOR}\n"
}

# Display a warning message
# msg_error "An error occurred"
function msg_error() {
    declare msg=$1
    printf "${CLEAR_LINE}${RED}✘ ${msg}${NO_COLOR}\n"
}

function relative-path() {
    [[ $1 = /* ]] && echo "$1" || echo "$PWD/${1#./}"
}

function create-link() {
    declare targetDir=$1 file=$2

    local localPath=$(relative-path $file)
    local homePath="$targetDir/$(basename $localPath)"

    if [[ -L "$homePath" ]]; then
        local linkTarget=$(readlink -- "$homePath")
        if [ $linkTarget = $localPath ]; then
            msg_success "Exists:  $homePath -> $localPath"
        else
            msg_error "Error:   $homePath -> $linkTarget exists (should point to $localPath)"
        fi
    elif [[ -e "$homePath" ]]; then
        msg_error "Error:   $homePath cannot be created because a file exists at that path"
    else 
        ln -s "$localPath" "$homePath"
        msg_success "Created: $homePath -> $localPath"
    fi
}

function create-links-for-files() {
    local targetDir=$1 
    shift
    local files=($@)

    for file in "${files[@]}"
    do
        if [[ -e $file ]]; then
            create-link $targetDir $file
        else
            msg_error "Error:   $file not found"
        fi
    done
}

function create-links-for-files-at-path() {
    local targetDir=$1 
    local sourceDir=$2 

    for file in $(find "${sourceDir}" -type f)
    do
        if [[ -e $file ]]; then
            create-link $targetDir $file
        else
            msg_error "Error:   $file not found"
        fi
    done
}

# Installation                                                              {{{1
# ==============================================================================

create-links-for-files $HOME         "$FILES[@]"

mkdir -p $HOME/.config/
create-links-for-files $HOME/.config "$CONFIG_DIRS[@]"

mkdir -p $HOME/.claude/skills
create-links-for-files $HOME/.claude        "$CLAUDE_FILES[@]"
create-links-for-files $HOME/.claude/skills "$CLAUDE_SKILL_DIRS[@]"

create-links-for-files-at-path ~/Library/Application\ Support/k9s k9s

# gh extensions                                                             {{{1
# ==============================================================================

# gh-ailabel is installed from this checkout (symlinked, so edits apply live)
if command -v gh >/dev/null && ! gh extension list 2>/dev/null | grep -q 'gh ailabel'; then
    (cd gh-ailabel && gh extension install . >/dev/null) \
        && msg_success "Installed: gh extension ailabel" \
        || msg_error "Error:   could not install gh extension ailabel"
fi
