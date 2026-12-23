package warpledge.entitykeepfix;

import it.unimi.dsi.fastutil.longs.LongOpenHashSet;

import java.util.Map;
import java.util.WeakHashMap;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.entity.AreaEffectCloud;
import net.minecraft.world.entity.Entity;
import net.minecraft.world.entity.ExperienceOrb;
import net.minecraft.world.entity.LightningBolt;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.entity.OwnableEntity;
import net.minecraft.world.entity.animal.horse.AbstractHorse;
import net.minecraft.world.entity.item.FallingBlockEntity;
import net.minecraft.world.entity.item.ItemEntity;
import net.minecraft.world.entity.item.PrimedTnt;
import net.minecraft.world.entity.npc.Villager;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.entity.projectile.Projectile;
import net.minecraft.world.level.ChunkPos;
import net.minecraftforge.event.TickEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;

// GTO saves a chunk, and the entities in it, only once a player has changed it, it
// holds a structure or it was force-loaded. Pets and vehicles left anywhere else are
// gone after the chunk unloads. A force-load that ends at once makes the chunk count.
@Mod.EventBusSubscriber(
        modid = EntityKeepFix.MODID,
        bus = Mod.EventBusSubscriber.Bus.FORGE)
public final class KeepTicker {
    private static final int EVERY_TICKS = 20;
    /** Chunks already done this session; GTO remembers them in the world. */
    private static final Map<ServerLevel, LongOpenHashSet> DONE = new WeakHashMap<>();

    private KeepTicker() {
    }

    @SubscribeEvent
    public static void onLevelTick(TickEvent.LevelTickEvent event) {
        if (event.phase != TickEvent.Phase.END
                || !(event.level instanceof ServerLevel level)
                || level.m_46467_() % EVERY_TICKS != 0) { // getGameTime
            return;
        }
        LongOpenHashSet done = DONE.computeIfAbsent(level, l -> new LongOpenHashSet());
        LongOpenHashSet found = new LongOpenHashSet();
        for (Entity entity : level.m_8583_()) { // getAllEntities
            if (worthKeeping(entity)) {
                long pos = entity.m_146902_().m_45588_(); // chunkPosition().toLong()
                if (!done.contains(pos)) {
                    found.add(pos);
                }
            }
        }
        for (long key : found) {
            ChunkPos pos = new ChunkPos(key);
            if (!level.m_7232_(pos.f_45578_, pos.f_45579_)) { // hasChunk(x, z)
                continue;
            }
            done.add(key);
            if (!level.m_8902_().contains(key)) { // getForcedChunks
                level.m_8602_(pos.f_45578_, pos.f_45579_, true); // setChunkForced
                level.m_8602_(pos.f_45578_, pos.f_45579_, false);
            }
        }
    }

    private static boolean worthKeeping(Entity entity) {
        if (entity.m_213877_() || entity instanceof Player) { // isRemoved
            return false;
        }
        if (entity instanceof Mob mob) {
            return mob.m_8077_() // hasCustomName
                    || mob.m_21532_() // isPersistenceRequired
                    || mob.m_21523_() // isLeashed
                    || mob instanceof Villager
                    || mob instanceof OwnableEntity owned && owned.m_21805_() != null
                    || mob instanceof AbstractHorse horse && horse.m_30614_(); // isTamed
        }
        // Everything else a player can leave behind: boats, minecarts, rockets, stands
        return !(entity instanceof ItemEntity
                || entity instanceof ExperienceOrb
                || entity instanceof Projectile
                || entity instanceof FallingBlockEntity
                || entity instanceof PrimedTnt
                || entity instanceof LightningBolt
                || entity instanceof AreaEffectCloud);
    }
}
