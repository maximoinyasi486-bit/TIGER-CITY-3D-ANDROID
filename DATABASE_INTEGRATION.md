# TIGER CITY 3D — Local SQLite and Supabase Cloud Saves

## Current architecture

- Godot baseline: 4.4.1.
- Local SQLite: Godot-SQLite v4.5 (MIT), built for Godot 4.4.1. The upstream release declares Android arm64 and Linux x86_64 support.
- Local database: `user://tiger_city_local.db`.
- Legacy recovery: `user://tiger_city_save.json` and `user://tiger_city_save.bak` remain in place.
- Cloud provider: Supabase PostgreSQL through the authenticated `sync_city_save` RPC.
- Local writes are committed to SQLite and placed in a durable outbox. Cloud failures do not block gameplay or delete queued operations.
- The RPC uses per-player row security, idempotent operation IDs and optimistic version checks. Each successful cloud update archives the previous version in `city_save_backups`. A version mismatch stores both snapshots locally and stops automatic upload; it does not silently overwrite either city.

## SQLite addon bootstrap

The repository does not store the upstream approximately 70 MB addon package. Run:

```bash
python scripts/install_godot_sqlite.py
```

This fetches the pinned Godot-SQLite v4.5 demo package, validates its archive and platform declarations, then installs the addon under `addons/godot-sqlite`. Both gameplay-validation and Android-export workflows run this bootstrap before importing the project.

Upstream:
- Source and MIT license: https://github.com/2shady4u/godot-sqlite
- Exact release: https://github.com/2shady4u/godot-sqlite/releases/tag/v4.5
- Release notes identify Godot 4.4.1-stable and Android arm64 support.

## Save migration and safety

1. The existing JSON primary/backup reader remains the compatibility authority during rollout.
2. A valid JSON primary or backup is copied into SQLite only when the SQLite city slot does not already exist.
3. Every subsequent successful legacy atomic JSON save is also committed to SQLite and appended to the sync outbox.
4. If both JSON generations are invalid or absent, a validated SQLite payload can recover the city.
5. Never delete the JSON primary or backup as part of SQLite migration. Keep them until a separately reviewed release proves migration and physical-device recovery.

The SQLite module uses transactions, WAL mode and FULL synchronous durability. The legacy JSON atomic-write path is finalized before the SQLite write is attempted; therefore a SQLite failure cannot destroy the last known-good JSON save.

## Supabase setup

1. Create a Supabase project.
2. Apply `cloud/supabase/migrations/001_city_sync.sql` using the Supabase SQL editor or CLI.
3. Enable an authentication provider and create/sign in a player account.
4. Supply the project URL and public anon/publishable key using `CityCloudSync.configure_project(url, anon_key)`.
5. Sign in with the player's Supabase account using `CityCloudSync.sign_in_with_password(email, password)`. The password is sent only to Supabase Auth over HTTPS and is not saved by the game.
6. The client stores the returned per-user access/refresh tokens in the app-private `user://tiger_city_cloud.cfg` file and automatically refreshes the session before access-token expiry. Never ship a service-role key in the game client.

The runtime client rejects non-HTTPS URLs and service-role credentials. The anon key is a public client key; access/refresh tokens are per-user credentials and should be treated as secrets. The integration exposes project configuration and sign-in methods, but a player-facing sign-in/settings screen has not yet been added.

## Conflict policy

- The client sends the last acknowledged cloud version as `p_base_version`.
- The server serializes writes per player and city slot.
- Repeated operation IDs return the original result without applying the write twice.
- If the cloud version differs from the client's base version, the RPC returns the remote payload/version.
- The client preserves local and remote snapshots in `conflict_snapshots` and stops that sync attempt. Neither side is silently discarded.

## Verification status

The SQLite regression test is wired into Godot CI and covers local save/load, preservation of city money/building entries, outbox insertion and conflict snapshot retention. Passing CI is still required before marking this integration verified. Android export CI checks the extension is present, but a physical Android arm64 device test is still required.

Cloud sync cannot be marked live until a real Supabase project, authenticated player session and end-to-end RPC test are available. No credentials are committed to this repository.
