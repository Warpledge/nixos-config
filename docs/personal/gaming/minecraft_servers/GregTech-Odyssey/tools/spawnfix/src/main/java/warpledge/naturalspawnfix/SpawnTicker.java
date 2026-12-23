package warpledge.naturalspawnfix;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.WeakHashMap;

import net.minecraft.server.level.ChunkHolder;
import net.minecraft.server.level.ChunkMap;
import net.minecraft.server.level.DistanceManager;
import net.minecraft.server.level.ServerChunkCache;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.level.ChunkPos;
import net.minecraft.world.level.GameRules;
import net.minecraft.world.level.LocalMobCapCalculator;
import net.minecraft.world.level.NaturalSpawner;
import net.minecraft.world.level.chunk.LevelChunk;
import net.minecraftforge.event.TickEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;

// GTO's ServerChunkCacheMixin cancels tickChunks on nine of every ten ticks.
// The spawn state identity changes only when tickChunks really runs, so on the
// cancelled ticks run the natural spawner and custom spawners ourselves.
@Mod.EventBusSubscriber(
        modid = NaturalSpawnFix.MODID,
        bus = Mod.EventBusSubscriber.Bus.FORGE)
public final class SpawnTicker {
    private static final Map<ServerLevel, NaturalSpawner.SpawnState> LAST_STATE =
            new WeakHashMap<>();
    private static final Field DISTANCE_MANAGER;
    private static final Field SPAWN_ENEMIES;
    private static final Field SPAWN_FRIENDLIES;
    private static final Method GET_CHUNKS;
    private static final Method ANY_PLAYER_CLOSE_ENOUGH;

    static {
        try {
            DISTANCE_MANAGER = field("f_8327_");
            SPAWN_ENEMIES = field("f_8335_");
            SPAWN_FRIENDLIES = field("f_8336_");
            GET_CHUNKS = method("m_140416_");
            ANY_PLAYER_CLOSE_ENOUGH = method("m_183879_", ChunkPos.class);
        } catch (ReflectiveOperationException e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private SpawnTicker() {
    }

    private static Field field(String name) throws NoSuchFieldException {
        Field f = ServerChunkCache.class.getDeclaredField(name);
        f.setAccessible(true);
        return f;
    }

    private static Method method(String name, Class<?>... args)
            throws NoSuchMethodException {
        Method m = ChunkMap.class.getDeclaredMethod(name, args);
        m.setAccessible(true);
        return m;
    }

    @SubscribeEvent
    @SuppressWarnings("unchecked")
    public static void onLevelTick(TickEvent.LevelTickEvent event) {
        if (event.phase != TickEvent.Phase.END
                || !(event.level instanceof ServerLevel level)) {
            return;
        }
        ServerChunkCache cache = level.m_7726_();
        NaturalSpawner.SpawnState state = cache.m_8485_();
        NaturalSpawner.SpawnState previous = LAST_STATE.put(level, state);
        // On a tick tickChunks ran, GTO replaced the spawn state; on the
        // cancelled ticks the same instance remains and the spawners are ours.
        if (state == null || state != previous) {
            return;
        }
        if (level.m_46659_()
                || !level.m_46469_().m_46207_(GameRules.f_46134_)) {
            return;
        }
        try {
            boolean spawnEnemies = SPAWN_ENEMIES.getBoolean(cache);
            boolean spawnFriendlies = SPAWN_FRIENDLIES.getBoolean(cache);
            if (spawnEnemies || spawnFriendlies) {
                spawnNatural(level, cache, spawnEnemies, spawnFriendlies);
            }
            level.m_8799_(spawnEnemies, spawnFriendlies);
        } catch (ReflectiveOperationException e) {
            throw new RuntimeException("Natural Spawn Fix reflection failed", e);
        }
    }

    @SuppressWarnings("unchecked")
    private static void spawnNatural(ServerLevel level, ServerChunkCache cache,
                                     boolean spawnEnemies, boolean spawnFriendlies)
            throws ReflectiveOperationException {
        DistanceManager distanceManager = (DistanceManager) DISTANCE_MANAGER.get(cache);
        int spawnableChunks = distanceManager.m_140816_();
        NaturalSpawner.ChunkGetter getter = (pos, consumer) -> {
            LevelChunk chunk = cache.m_7131_((int) pos, (int) (pos >> 32));
            if (chunk != null) {
                consumer.accept(chunk);
            }
        };
        NaturalSpawner.SpawnState state = NaturalSpawner.m_186524_(spawnableChunks,
                level.m_8583_(), getter, new LocalMobCapCalculator(cache.f_8325_));
        List<LevelChunk> chunks = new ArrayList<>();
        for (ChunkHolder holder : (Iterable<ChunkHolder>) GET_CHUNKS.invoke(cache.f_8325_)) {
            LevelChunk chunk = holder.m_140085_();
            if (chunk != null) {
                chunks.add(chunk);
            }
        }
        Collections.shuffle(chunks);
        boolean passiveTick = level.m_46467_() % 400L == 0L;
        for (LevelChunk chunk : chunks) {
            ChunkPos pos = chunk.m_7697_();
            if (!level.m_201916_(pos)
                    || !(Boolean) ANY_PLAYER_CLOSE_ENOUGH.invoke(cache.f_8325_, pos)
                    || !level.m_6857_().m_61927_(pos)) {
                continue;
            }
            NaturalSpawner.m_47029_(level, chunk, state, spawnFriendlies,
                    spawnEnemies, passiveTick);
        }
    }
}
