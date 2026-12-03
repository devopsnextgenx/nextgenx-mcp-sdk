# Publish subscriptions and list changes

Use subscriptions when clients should receive resource-update notifications
without repeatedly polling every resource. The SDK can notify clients when
the tools, prompts, or resources list changes and when an individual resource
is updated. Choose the narrowest notification: a list-changed notification
means the catalog changed, while a resource-updated notification identifies a
URI whose content should be re-read.

Subscription routing depends on transport and protocol era. Modern HTTP
clients may use the server event stream/listen endpoint; legacy clients use
session-bound stream behavior. The registry applies selector, stream, queue,
and subscriber limits. A slow or disconnected consumer must not cause
unbounded memory growth. Call the relevant server notification method only
after a committed change, and do not emit one event per internal write when a
single coalesced update is sufficient.

On the client, register callbacks and retain the listen handle for as long as
the subscription should remain active. Reconnect and restore desired
subscriptions after a transient transport loss. Notifications are hints, not
a durable event log: clients should re-read state and tolerate duplicate or
missed updates. Avoid placing private data in a broadcast event.

The client reconnect behavior and the server's selectors are covered in the
[subscription client guide](../client/subscriptions.md). See
[scaling](../operations/scaling.md) before running multiple server instances.
