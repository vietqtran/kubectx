#!/usr/bin/env bats

setup() {
  # Allow testing against a local bash-completion checkout as well as a package.
  BASH_COMPLETION_USER_FILE=/dev/null
  source "${BASH_COMPLETION_FILE:-/usr/share/bash-completion/bash_completion}"
  source "$BATS_TEST_DIRNAME/../completion/kubectx.bash"

  kubectl() {
    printf '%s\n' \
      'arn:aws:eks:us-east-2:112233445566:cluster/my-cluster-in-aws' \
      'arn:aws:eks:us-west-2:112233445566:cluster/my-cluster-in-aws-two' \
      'prod-east' 'prod-west'
  }
}

complete_contexts() {
  # BATS's run disables errexit, as in a normal interactive completion call.
  _kube_contexts
  printf '%s\n' "${COMPREPLY[@]}"
}

@test "context completion matches multiple ARNs after a colon" {
  COMP_LINE='kubectx arn:aws:eks:us-'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx arn : aws : eks : us-)
  COMP_CWORD=7

  run complete_contexts

  [ "${#lines[@]}" -eq 2 ]
  [ "${lines[0]}" = 'us-east-2:112233445566:cluster/my-cluster-in-aws' ]
  [ "${lines[1]}" = 'us-west-2:112233445566:cluster/my-cluster-in-aws-two' ]
}

@test "context completion narrows ARNs after more characters are typed" {
  COMP_LINE='kubectx arn:aws:eks:us-e'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx arn : aws : eks : us-e)
  COMP_CWORD=7

  run complete_contexts

  [ "${#lines[@]}" -eq 1 ]
  [ "${lines[0]}" = 'us-east-2:112233445566:cluster/my-cluster-in-aws' ]
}

@test "context completion handles a prefix ending at a colon" {
  COMP_LINE='kubectx arn:aws:eks:'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx arn : aws : eks :)
  COMP_CWORD=6

  run complete_contexts

  [ "${#lines[@]}" -eq 2 ]
  [ "${lines[0]}" = 'us-east-2:112233445566:cluster/my-cluster-in-aws' ]
  [ "${lines[1]}" = 'us-west-2:112233445566:cluster/my-cluster-in-aws-two' ]
}

@test "context completion preserves full ARNs when colon is not a word break" {
  COMP_WORDBREAKS=${COMP_WORDBREAKS//:}
  COMP_LINE='kubectx arn:aws:eks:us-'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx arn:aws:eks:us-)
  COMP_CWORD=1

  run complete_contexts

  [ "${#lines[@]}" -eq 2 ]
  [ "${lines[0]}" = 'arn:aws:eks:us-east-2:112233445566:cluster/my-cluster-in-aws' ]
  [ "${lines[1]}" = 'arn:aws:eks:us-west-2:112233445566:cluster/my-cluster-in-aws-two' ]
}

@test "context completion does not return ARNs from a different prefix" {
  COMP_LINE='kubectx arn:azure:eks:us-'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx arn : azure : eks : us-)
  COMP_CWORD=7

  run complete_contexts

  [ "${#lines[@]}" -eq 0 ]
}

@test "context completion still matches ordinary names" {
  COMP_LINE='kubectx prod-'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx prod-)
  COMP_CWORD=1

  run complete_contexts

  [ "${#lines[@]}" -eq 2 ]
  [ "${lines[0]}" = 'prod-east' ]
  [ "${lines[1]}" = 'prod-west' ]
}

@test "context completion still offers the previous-context shortcut" {
  COMP_LINE='kubectx -'
  COMP_POINT=${#COMP_LINE}
  COMP_WORDS=(kubectx -)
  COMP_CWORD=1

  run complete_contexts

  [ "${#lines[@]}" -eq 1 ]
  [ "${lines[0]}" = '-' ]
}

@test "context completion keeps working without bash-completion loaded" {
  unset -f _get_comp_words_by_ref __ltrim_colon_completions
  COMP_WORDS=(kubectx prod-)
  COMP_CWORD=1

  run complete_contexts

  [ "${#lines[@]}" -eq 2 ]
  [ "${lines[0]}" = 'prod-east' ]
  [ "${lines[1]}" = 'prod-west' ]
}
