# Git Functions
function _gc { git add --all && git commit -am "$*"; }

# aws-role, then use the chosen profile in this shell
awsp() {
    "$HOME/.local/bin/scripts/aws/aws-role" "$@" || return
    unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
    export AWS_PROFILE="$(cat "$HOME/.aws/current-profile")"
}
