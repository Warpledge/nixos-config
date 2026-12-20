package warpledge.gtoleakmute;

import net.minecraftforge.api.distmarker.Dist;
import net.minecraftforge.client.event.ClientChatReceivedEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;
import net.minecraftforge.fml.common.Mod;

// Cancels GTOCore's automatic MemoryLeakMonitor chat warnings (hardcoded Chinese, no
// config toggle). The fullwidth colon leaves manual /gtocorec leak detail lines alone.
@Mod.EventBusSubscriber(
        modid = GTOCoreLeakMute.MODID,
        bus = Mod.EventBusSubscriber.Bus.FORGE,
        value = Dist.CLIENT)
public class LeakChatFilter {
    private static final String[] WARNING_PREFIXES = {
        "[GTOCore] 检测到疑似内存泄漏：",
        "[GTOCore] 疑似内存泄漏：",
        "[GTOCore] 检测到内存占用过高：",
        "[GTOCore] GC 后内存占用持续偏高：",
        "[GTOCore] 排查工具：",
    };

    @SubscribeEvent
    public static void onChat(ClientChatReceivedEvent event) {
        if (!event.isSystem()) {
            return;
        }
        String text = event.getMessage().getString();
        for (String prefix : WARNING_PREFIXES) {
            if (text.startsWith(prefix)) {
                event.setCanceled(true);
                return;
            }
        }
    }
}
