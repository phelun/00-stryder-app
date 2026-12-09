# Bootstrap root

Phase 1 will create the remote-state resources, budget alerts, and GitHub OIDC
identity prerequisites. This root must use local state for its first deployment;
afterwards, migrate its state to the backend it created.

Destroy this root last.
