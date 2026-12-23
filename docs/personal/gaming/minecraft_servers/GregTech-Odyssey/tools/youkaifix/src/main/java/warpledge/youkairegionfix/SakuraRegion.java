package warpledge.youkairegionfix;

import com.mojang.datafixers.util.Pair;
import java.util.function.Consumer;
import net.minecraft.core.Registry;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.ResourceKey;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.level.biome.Biome;
import net.minecraft.world.level.biome.Biomes;
import net.minecraft.world.level.biome.Climate;
import terrablender.api.Region;
import terrablender.api.RegionType;

// Youkai's GensokyoRegion maps plains to Animal Path. Copy its six Sakura
// swaps only, so plains stays plains inside the region.
public final class SakuraRegion extends Region {
    public SakuraRegion(ResourceLocation name) {
        super(name, RegionType.OVERWORLD, 2);
    }

    @Override
    public void addBiomes(Registry<Biome> registry,
            Consumer<Pair<Climate.ParameterPoint, ResourceKey<Biome>>> mapper) {
        addModifiedVanillaOverworldBiomes(mapper, builder -> {
            builder.replaceBiome(Biomes.f_48205_, key("sakura_forest"));
            builder.replaceBiome(Biomes.f_48179_, key("sakura_forest"));
            builder.replaceBiome(Biomes.f_48149_, key("sakura_birch_forest"));
            builder.replaceBiome(Biomes.f_186762_, key("sakura_birch_forest"));
            builder.replaceBiome(Biomes.f_48206_, key("sakura_taiga"));
            builder.replaceBiome(Biomes.f_186764_, key("sakura_taiga"));
        });
    }

    private static ResourceKey<Biome> key(String path) {
        return ResourceKey.m_135785_(Registries.f_256952_,
                new ResourceLocation("youkaishomecoming", path));
    }
}
