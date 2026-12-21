// Maid Storage Manager Extension 1.4.5's ExploredTerrainStore, decompiled from the
// jar. Its save() built a TreeMap and wrote the whole 77 MB terrain cache on the
// render thread after 1200 dirty ticks, causing a ~1 s freeze in Dev 36. Keep the
// same file format but snapshot the thread-safe map and write on one daemon thread.
package io.github.maidstorageextension.client;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.EOFException;
import java.io.IOException;
import java.nio.file.AtomicMoveNotSupportedException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ConcurrentSkipListMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.logging.Level;
import java.util.logging.Logger;

final class ExploredTerrainStore {
    static final int CHUNK_WIDTH = 16;
    static final int SAMPLES_PER_CHUNK = 256;
    private static final int MAGIC = 1297304916;
    private static final int FORMAT_VERSION = 1;
    private static final int MAX_CHUNKS = 1000000;
    private static final int MAX_MAP_COLOR_ID = 63;
    private static final Logger LOGGER =
            Logger.getLogger(ExploredTerrainStore.class.getName());
    private static final ExecutorService SAVER =
            Executors.newSingleThreadExecutor(runnable -> {
                Thread thread = new Thread(runnable, "maid-terrain-cache-save");
                thread.setDaemon(true);
                return thread;
            });
    private final Map<Long, int[]> chunks = new ConcurrentSkipListMap<>();

    ExploredTerrainStore() {
    }

    void putChunk(int chunkX, int chunkZ, int[] samples) {
        if (samples.length != SAMPLES_PER_CHUNK) {
            throw new IllegalArgumentException(
                    "A terrain chunk must contain 256 samples");
        }
        chunks.put(chunkKey(chunkX, chunkZ), samples.clone());
    }

    Sample sample(int blockX, int blockZ) {
        int[] samples = chunks.get(chunkKey(
                Math.floorDiv(blockX, CHUNK_WIDTH),
                Math.floorDiv(blockZ, CHUNK_WIDTH)));
        if (samples == null) {
            return Sample.UNKNOWN;
        }
        int x = Math.floorMod(blockX, CHUNK_WIDTH);
        int z = Math.floorMod(blockZ, CHUNK_WIDTH);
        int packed = samples[z * CHUNK_WIDTH + x];
        return new Sample(true, unpackHeight(packed), packed & 255);
    }

    int chunkCount() {
        return chunks.size();
    }

    void save(Path file) throws IOException {
        SAVER.execute(() -> write(file));
    }

    private void write(Path file) {
        try {
            writeTo(file);
        } catch (IOException e) {
            LOGGER.log(Level.WARNING,
                    "Could not save explored terrain cache " + file, e);
        }
    }

    private void writeTo(Path file) throws IOException {
        Path parent = file.getParent();
        if (parent != null) {
            Files.createDirectories(parent);
        }
        Path tmp = file.resolveSibling(file.getFileName() + ".tmp");
        Map<Long, int[]> snapshot = new TreeMap<>(chunks);
        try (DataOutputStream out = new DataOutputStream(
                new BufferedOutputStream(Files.newOutputStream(tmp)))) {
            out.writeInt(MAGIC);
            out.writeInt(FORMAT_VERSION);
            out.writeInt(snapshot.size());
            for (Map.Entry<Long, int[]> entry : snapshot.entrySet()) {
                out.writeLong(entry.getKey());
                for (int sample : entry.getValue()) {
                    out.writeInt(sample);
                }
            }
        }
        try {
            Files.move(tmp, file, StandardCopyOption.REPLACE_EXISTING,
                    StandardCopyOption.ATOMIC_MOVE);
        } catch (AtomicMoveNotSupportedException e) {
            Files.move(tmp, file, StandardCopyOption.REPLACE_EXISTING);
        }
    }

    static ExploredTerrainStore load(Path file) throws IOException {
        ExploredTerrainStore store = new ExploredTerrainStore();
        if (!Files.isRegularFile(file)) {
            return store;
        }
        try (DataInputStream in = new DataInputStream(
                new BufferedInputStream(Files.newInputStream(file)))) {
            if (in.readInt() != MAGIC) {
                throw new IOException("Unknown terrain cache file");
            }
            int version = in.readInt();
            if (version != FORMAT_VERSION) {
                throw new IOException("Unsupported terrain cache version " + version);
            }
            int count = in.readInt();
            if (count < 0 || count > MAX_CHUNKS) {
                throw new IOException("Invalid terrain cache chunk count " + count);
            }
            for (int i = 0; i < count; i++) {
                long key = in.readLong();
                int[] samples = new int[SAMPLES_PER_CHUNK];
                for (int j = 0; j < samples.length; j++) {
                    int packed = in.readInt();
                    if ((packed & 255) > MAX_MAP_COLOR_ID) {
                        throw new IOException("Invalid terrain map color");
                    }
                    samples[j] = packed;
                }
                store.chunks.put(key, samples);
            }
        } catch (EOFException e) {
            throw new IOException("Truncated terrain cache file", e);
        }
        return store;
    }

    static int pack(int height, int mapColorId) {
        if (mapColorId < 0 || mapColorId > MAX_MAP_COLOR_ID) {
            throw new IllegalArgumentException(
                    "Invalid terrain map color " + mapColorId);
        }
        return (height & 0xFFFFFF) << 8 | (mapColorId & 255);
    }

    private static int unpackHeight(int packed) {
        return packed >> 8;
    }

    private static long chunkKey(int chunkX, int chunkZ) {
        return Integer.toUnsignedLong(chunkX) | ((long) chunkZ << 32);
    }

    record Sample(boolean known, int height, int mapColorId) {
        static final Sample UNKNOWN = new Sample(false, 0, 0);
    }
}
