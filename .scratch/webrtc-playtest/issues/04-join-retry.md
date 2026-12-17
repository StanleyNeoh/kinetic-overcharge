# A disconnected guest lands on an unrelated pause menu

Status: needs-triage

Claimed by: Codex

Resolution: Closed

A player joining by code had no direct retry after the host connection dropped during play.

## Comments

The guest now returns to the join screen with the code selected. The local test drops one guest while Settings is open, verifies the other guest stays connected and rejoins with the retained code.
