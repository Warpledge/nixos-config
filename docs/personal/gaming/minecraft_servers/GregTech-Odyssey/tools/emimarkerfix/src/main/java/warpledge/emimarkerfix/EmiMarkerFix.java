package warpledge.emimarkerfix;

import java.lang.reflect.Field;

import com.gregtechceu.gtceu.api.data.DimensionMarker;
import com.gregtechceu.gtceu.api.registry.GTRegistries;

import net.minecraft.world.item.Items;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.event.lifecycle.FMLLoadCompleteEvent;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Dev 37 registers the solar surface's dimension marker without an icon, so GTO's EMI
 * plugin throws on its satellite recipe and never adds GregTech's machines to EMI's
 * recipe pages. Gives any marker without an icon one; does nothing once GTO has it.
 */
@Mod(EmiMarkerFix.MODID)
@Mod.EventBusSubscriber(modid = EmiMarkerFix.MODID, bus = Mod.EventBusSubscriber.Bus.MOD)
public class EmiMarkerFix {
    public static final String MODID = "emi_marker_fix";
    private static final Logger LOG = LoggerFactory.getLogger(MODID);

    @SubscribeEvent
    public static void onLoadComplete(FMLLoadCompleteEvent event) {
        event.enqueueWork(EmiMarkerFix::fillIcons);
    }

    private static void fillIcons() {
        try {
            Field supplier = DimensionMarker.class.getDeclaredField("iconSupplier");
            supplier.setAccessible(true);
            for (DimensionMarker marker : GTRegistries.DIMENSION_MARKERS.values()) {
                if (!marker.getIcon().m_41619_()) continue; // isEmpty; the icon below is a magma block
                supplier.set(marker, supplier.get(new DimensionMarker(0, () -> Items.f_42258_, null)));
                LOG.info("gave dimension marker {} an icon",
                        GTRegistries.DIMENSION_MARKERS.getKey(marker));
            }
        } catch (ReflectiveOperationException e) {
            LOG.error("dimension markers have changed; EMI may miss machines", e);
        }
    }
}
