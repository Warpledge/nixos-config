package warpledge.youkairegionfix;

import net.minecraft.resources.ResourceLocation;
import net.minecraftforge.event.server.ServerAboutToStartEvent;
import net.minecraftforge.eventbus.api.EventPriority;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.ModList;
import net.minecraftforge.fml.common.Mod;
import terrablender.api.RegionType;
import terrablender.api.Regions;

// Runs before TerraBlender's LOWEST-priority server start handler, which
// reads the registered regions when it initializes biome parameters.
@Mod.EventBusSubscriber(
        modid = YoukaiRegionFix.MODID,
        bus = Mod.EventBusSubscriber.Bus.FORGE)
public final class RegionReplacer {
    private static final ResourceLocation ORIGINAL =
            new ResourceLocation("youkaishomecoming", "overworld");
    private static final ResourceLocation REPLACEMENT =
            new ResourceLocation(YoukaiRegionFix.MODID, "overworld");
    private static boolean replaced;

    private RegionReplacer() {
    }

    @SubscribeEvent(priority = EventPriority.HIGH)
    public static void onServerAboutToStart(ServerAboutToStartEvent event) {
        if (replaced || !ModList.get().isLoaded("youkaishomecoming")) {
            return;
        }
        if (Regions.get(RegionType.OVERWORLD).stream()
                .noneMatch(region -> region.getName().equals(ORIGINAL))) {
            return;
        }
        Regions.remove(RegionType.OVERWORLD, ORIGINAL);
        Regions.register(new SakuraRegion(REPLACEMENT));
        replaced = true;
    }
}
