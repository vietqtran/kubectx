_kube_contexts()
{
  local cur;
  cur=${COMP_WORDS[COMP_CWORD]}
  # Reassemble context names split at colons, such as AWS EKS ARNs.
  if declare -F _get_comp_words_by_ref >/dev/null; then
    _get_comp_words_by_ref -n : cur
  fi
  COMPREPLY=( $(compgen -W "- $(kubectl config get-contexts --output='name')" -- "$cur" ) );
  if [[ $COMP_WORDBREAKS == *:* ]] && declare -F __ltrim_colon_completions >/dev/null; then
    __ltrim_colon_completions "$cur"
  fi
}

complete -F _kube_contexts kubectx kctx
