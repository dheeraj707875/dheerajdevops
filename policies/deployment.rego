package deployment

# Deny Kubernetes deployments that do not include required metadata labels.

required_labels := ["app", "environment", "owner"]

deny[msg] {
  input.kind == "Deployment"
  label := required_labels[_]
  not input.metadata.labels[label]
  msg = sprintf("deployment missing required label '%s'", [label])
}
