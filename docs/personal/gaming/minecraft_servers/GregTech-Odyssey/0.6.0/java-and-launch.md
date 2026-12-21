# GTO 0.6.0 Java & Launch

## Java

The system `java` is OpenJDK 25 (25.0.5.1+2 on 2026-12-20), like the GTNH instances;
[GTNH's notes](../../GTNH/2.9.0/java-and-launch.md#java) say why it's the link and not a
`/nix/store` path. Dev 36's Prism override still points at the store path
`/nix/store/cdbj4c00cd82cg5sysnzb38z6b0cqpcn-openjdk-25.0.5.1+2/bin/java`, the same build
as the system link, so repoint it if that store path is collected. The 0.6 guide
supports Java 21, 25 and 26 and recommends 25. Prism's Java compatibility check is
skipped for the instance.

## JVM args

`OverrideJavaArgs=true` with `-XX:+UseZGC -XX:+UseCompactObjectHeaders
-XX:+SoftMaxHeapSize=10g` (set 2026-12-20; Dev 36 had been `OverrideJavaArgs=false`
with no soft cap). These replace Prism's global args instead of adding to them.

The instance overrides memory (`OverrideMemory=true`) with 4096 MB min and 12288 MB max.
Dev 36 had been 12288 MB min and max, so ZGC committed all 12 GB at launch, ran with
`-XX:-ZUncommit` and a 12 GB SoftMaxHeapSize, and RSS reached 14.5 GB. With 4 GB min,
12 GB max and a 10 GB soft cap, `java -XX:+PrintFlagsFinal` reports InitialHeapSize 4 GB,
MaxHeapSize 12 GB, SoftMaxHeapSize 10 GB and `ZUncommit=true`: idle heap can be returned
while 2 GB above the soft cap stays available for bursts. On 2026-11-14 staging, `jcmd`
histograms after a full GC measured about 2.6 GB live heap at the title screen and
4.8 GB in a world, plus about 3 GB native (direct buffers, GPU driver, metaspace). Yes
Steve Model loads every model in `config/yes_steve_model/custom/` into the heap, about
800 MB for 80 models. Main and staging now keep only the 45 starred ones; copies of those
and the star list (`starred.txt`) are in the gitignored `minecraft_servers/ysm-backup/`.
The 2026-12-20 Distant Horizons chunk-retention fix removes the earlier multi-gigabyte
retained-chunk growth
([mods.md](./mods.md#dev-36-structure-and-exploration-mods-2026-12-20)).
To check the heap size, log GC in the running client with the instance's JDK:

```bash
jcmd <pid> VM.log output=file=<path> what=gc,gc+heap=info decorators=uptime,level,tags
```

`Allocation Stall` lines mean the heap is too small for that session.

## Sources

- [0.6 guide](https://gtodyssey.com/articles/en/c1f8b283-dbe1-433f-aaaf-ec023e90379f)
- `instance.cfg` and `prismlauncher.cfg`, read 2026-11-07 and 2026-12-20
- `jcmd` `GC.heap_info`, `GC.class_histogram` and `VM.native_memory summary` on the
  staging client, 2026-11-14; `jcmd VM.flags` on the Dev 36 client and
  `java -XX:+PrintFlagsFinal`, 2026-12-20
