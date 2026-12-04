# Shell prompt for bash and zsh. install.sh adds a line to ~/.zshrc or ~/.bashrc
# that sets DEV_CONFIG and sources this file.

# Branch name, or short commit hash when detached. Nothing outside a repo.
_git_branch() {
  local b
  b=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) && printf ' (%s)' "$b"
}
_aws_profile() { [ -n "$AWS_PROFILE" ] && printf ' [%s]' "$AWS_PROFILE"; }
_tf_workspace() { [ -f .terraform/environment ] && printf ' [tf:%s]' "$(cat .terraform/environment)"; }

if [ -n "$ZSH_VERSION" ]; then
  setopt PROMPT_SUBST
  PS1='[%n@%m %c$(_git_branch)%F{cyan}$(_aws_profile)%f%F{yellow}$(_tf_workspace)%f]%# '
else
  PS1='[\u@\h \W$(_git_branch)\[\e[36m\]$(_aws_profile)\[\e[33m\]$(_tf_workspace)\[\e[0m\]]\$ '
fi
