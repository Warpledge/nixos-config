package com.gtnh.processingplus.machines;

import gregtech.api.enums.Materials;
import gregtech.api.enums.OrePrefixes;
import gregtech.api.util.GTOreDictUnificator;
import net.minecraft.item.ItemStack;

// Injected into GT:NH Processing+'s MTE_AAR by Patch.java. GT 5.09.54.277 dropped GT++'s
// Iodine frame box, so the AAR's corner posts fall back to PTFE (upstream issue #3).
public final class AARFrameFix {
    private AARFrameFix() {}

    public static ItemStack orPtfe(ItemStack frame) {
        return frame != null
            ? frame
            : GTOreDictUnificator.get(OrePrefixes.frameGt, Materials.Polytetrafluoroethylene, 1L);
    }
}
