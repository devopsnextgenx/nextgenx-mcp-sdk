# Decisions

## Phase 8

- Defer the optional 2025-11-25 experimental legacy tasks model. The required
  2026-07-28 `io.modelcontextprotocol/tasks` extension is implemented; legacy
  `tasks/list`, `tasks/result`, and the legacy core Tasks protocol are not
  implemented. The current extension's `notifications/tasks` are supported
  through opted-in `subscriptions/listen` task-ID filters.
- Task authorization rechecks the verified base MCP scope on each method and
  binds access to `issuer|subject`; the original tool-specific scope is not
  re-evaluated after task creation. This avoids changing authorization
  semantics for an already-created operation; deployments requiring original
  scope revocation must add that policy at their authorization/store boundary.
- `InMemoryTaskStore` is process-local and not restart-durable. The interface
  permits shared implementations; multi-instance deployments remain
  responsible for persistent storage, work recovery, and routing to an
  executor. The SDK's two-instance test proves shared-store visibility, not
  distributed job recovery.
- Task status subscriptions are an opt-in stream feature. Notification
  listeners are process-local; task-ID routing headers support external
  affinity, but a multi-process subscription broker/fan-out is not provided.
