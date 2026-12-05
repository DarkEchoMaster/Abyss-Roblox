# ABYSS

A multiplayer voxel-style underwater exploration game for Roblox.

## Current prototype
- Procedurally assembled block/voxel ocean floor, reef formations, coral, and sunken ruins.
- First voxel creature: Lanternjaw, built from Roblox Parts at runtime.
- Glowing lure, eyes, and body markings.
- Server-side proximity and line-of-sight discovery checks.
- Persistent discovery journal using Roblox DataStore.
- Client field journal with unknown and discovered species entries.

## Project layout
- `src/shared/CreatureDex.lua`: creature catalog data.
- `src/server/World.server.lua`: voxel world, Lanternjaw, and discovery persistence.
- `src/client/DiscoveryBook.client.lua`: field journal UI.
- `default.project.json`: Rojo project mapping.

## Build
Install Rojo 7.4.4, then run:

```sh
rojo build -o build/Abyss.rbxlx
```

Open the resulting place file in Roblox Studio.

## Studio setup
1. Publish the experience under your Roblox account.
2. In Studio, enable Game Settings → Security → Enable Studio Access to API Services for DataStore testing.
3. Test with multiple clients using Studio's Server & Clients test mode.
4. Tune the creature's discovery distance and world scale in the source before publishing.

This is a first playable prototype. It has not yet been runtime-tested or published to Roblox.