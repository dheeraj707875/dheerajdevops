package container

# Enforce semantic image tagging and disallow privileged containers.

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  not endswith(container.image, ":latest")
  not contains(container.image, ":")
  msg = sprintf("container '%s' image '%s' must include an explicit tag", [container.name, container.image])
}

deny[msg] {
  input.kind == "Deployment"
  container := input.spec.template.spec.containers[_]
  container.securityContext.privileged == true
  msg = sprintf("container '%s' is privileged", [container.name])
}
