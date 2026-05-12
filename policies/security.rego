package security

# Deny deployments that run as root or allow privilege escalation.

denied[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.runAsNonRoot == false
  msg = sprintf("container '%s' must not run as root", [container.name])
}

denied[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.allowPrivilegeEscalation == true
  msg = sprintf("container '%s' allows privilege escalation", [container.name])
}
