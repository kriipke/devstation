# Kubernetes helper functions

kpod() {
  kubectl get pods "$@" -o wide
}

klogs() {
  local pod
  pod="$(kubectl get pods -o name | fzf --prompt='Pod: ' | cut -d/ -f2)"
  [[ -n "$pod" ]] && kubectl logs -f "$pod" "$@"
}

kexec() {
  local pod
  pod="$(kubectl get pods -o name | fzf --prompt='Pod: ' | cut -d/ -f2)"
  [[ -n "$pod" ]] && kubectl exec -it "$pod" -- "${@:-/bin/sh}"
}

kctx-switch() {
  local ctx
  ctx="$(kubectx | fzf --prompt='Context: ')"
  [[ -n "$ctx" ]] && kubectx "$ctx"
}

kns-switch() {
  local ns
  ns="$(kubens | fzf --prompt='Namespace: ')"
  [[ -n "$ns" ]] && kubens "$ns"
}
