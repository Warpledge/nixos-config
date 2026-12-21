# Distant Horizons Chunk Retention Fix

Distant Horizons 3.4.1 for Forge 1.20.1 leaks unloaded chunks after fast
exploration or chunk generation. The game stays playable at first, then the heap
fills with old `LevelChunk` objects and memory pressure or swap use grows until
GC stalls or the game slows down.

GTO hit this on 2026-12-20: GTO's LeakMonitor logged 26,549 retained
`LevelChunk[minecraft:overworld]` objects with `postGC=10876/12288MB` (88%), and
another session reached 50,126 objects with `postGC=11160/12288MB` (90%).
AllTheLeaks also listed over 38,000 `LevelChunk` objects.

## Cause

The Forge 1.20.1 `ChunkUpdateQueueManager` keeps recent chunk wrappers in a
Guava cache, `queuedChunkWrapperByChunkPos`, that expires entries 10 seconds
after their last access. Each `ChunkWrapper_forge` holds its `ChunkAccess`.

`runQueueingLoop()` only called `queuedChunkWrapperByChunkPos.cleanUp()` when
both update queues were empty, then called `queueThreadNotifier.wait()` with no
timeout. Fast chunk loading kept the queues non-empty, so cleanup never ran. If
the queues did empty after a burst, the thread cleaned once and slept forever,
leaving expired entries in the cache until another chunk load woke it.

Chunks that had already fired `ChunkEvent.Unload` therefore stayed reachable
from the cache, so they could not be garbage collected.

## Patch

GTO's replacement class is
[`tools/classpatch/distanthorizons/com/seibel/distanthorizons/core/api/internal/chunkUpdating/ChunkUpdateQueueManager.java`](./GregTech-Odyssey/tools/classpatch/distanthorizons/com/seibel/distanthorizons/core/api/internal/chunkUpdating/ChunkUpdateQueueManager.java),
registered in [`tools/classpatch.py`](./GregTech-Odyssey/tools/classpatch.py). It
is decompiled from Distant Horizons 3.4.1 (LGPL-3.0, see the class header) and
changes only `runQueueingLoop()`:

```java
private void runQueueingLoop() {
    long lastCleanUpNanos = System.nanoTime();
    while (!Thread.interrupted()) {
        try {
            this.processQueue();
            long now = System.nanoTime();
            if (now - lastCleanUpNanos >= 1_000_000_000L) {
                this.queuedChunkWrapperByChunkPos.cleanUp();
                lastCleanUpNanos = now;
            }
            if (!this.updateQueue.isEmpty() || !this.preUpdateQueue.isEmpty()) continue;
            Object object = this.queueThreadNotifier;
            synchronized (object) {
                this.queueThreadNotifier.wait(1000L);
            }
        }
        catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
        catch (Exception e) {
            LOGGER.error("Unexpected error in chunk update queueing thread, error: [" + e.getMessage() + "].", e);
        }
    }
}
```

It cleans expired wrappers once a second while queues are active and wakes the
idle queue thread once a second so expired wrappers are removed there too. All
other methods and the 10 second cache lifetime are unchanged.

## Porting To Another Pack

1. Check the pack's Distant Horizons jar. This source targets
   `DistantHorizons-3.4.1-1.20.1-fabric-forge.jar`. For another version or
   loader, decompile that jar's `ChunkUpdateQueueManager` with CFR, carry the
   `runQueueingLoop()` change into its source, and update the jar name in the
   patch tool.
2. Copy `tools/classpatch/distanthorizons/` into the pack's classpatch folder
   and add the jar and folder to its class patch table. Compiling this class
   needs Forge, FML, SRG Minecraft, Guava and failureaccess jars from Prism's
   libraries; GTO's `classpatch.py` adds the Guava jars for this patch.
3. With the game closed, run
   `python3 -I <tools>/classpatch.py <instance>/minecraft/mods`. The script
   stamps `META-INF/warpledge-classpatch.sha256` in the jar and skips it on later
   runs once the source is unchanged.
4. Copy the same patched jar to the dedicated server if the pack has one, and
   rebuild any server archive that includes it.
5. On a test world, load a 16x16 chunk area with `/forceload add 1024 1024 1279
   1279`, remove it with `/forceload remove 1024 1024 1279 1279`, wait 25
   seconds, then check with
   `jcmd <pid> GC.class_histogram | grep 'net.minecraft.world.level.chunk.LevelChunk ('`.
   The count should return to its pre-test baseline (49 in GTO's test world).
   GTO's LeakMonitor and AllTheLeaks should report no retained `LevelChunk`s.

On GTO's 6 GB staging server, 16x16 `/forceload` chunks left 196 unloaded chunks
retained after GC without the patch (245 `LevelChunk`s against the 49 baseline).
With the patch, the 449 loaded chunks fell back to 49 after 25 seconds, the
wrapper cache emptied, and there were no LeakMonitor or Distant Horizons errors.

If upstream Distant Horizons fixes this in a later release, check the loop in
the new jar before keeping the patch; remove the class patch once the cache is
cleaned periodically without it.

## Related GTO Settings

GTO also runs its Dev 36 client with 4 GB min and 12 GB max heap, ZGC,
compact object headers and `-XX:SoftMaxHeapSize=10g` (no `+` before
`SoftMaxHeapSize`), which lowers idle committed heap after the leak fix. See
[`0.6.0/java-and-launch.md`](./GregTech-Odyssey/0.6.0/java-and-launch.md) and
[`0.6.0/mods.md`](./GregTech-Odyssey/0.6.0/mods.md#dev-36-structure-and-exploration-mods-2026-12-20).
