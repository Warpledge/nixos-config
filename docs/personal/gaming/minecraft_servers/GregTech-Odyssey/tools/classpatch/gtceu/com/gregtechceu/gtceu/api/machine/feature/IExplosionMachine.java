package com.gregtechceu.gtceu.api.machine.feature;

import com.gregtechceu.gtceu.api.machine.steam.SteamBoilerMachine;
import com.gregtechceu.gtceu.common.machine.multiblock.steam.LargeBoilerMachine;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;

import java.lang.reflect.Field;

// GTCEu 26.12.5's class with explosions disabled. The world rules cover weather and
// terrain explosions; overvoltage and dry-boiler explosions are hardcoded in
// NotifiableEnergyContainer, the energy traits and the boilers and always run. Remove
// the explosion and block removal, and clear hasNoWater when a dry boiler is refilled.
// GTO's own Fission Reactor and Stellar Forge machines override doExplosion, so this
// does not cover them.
public interface IExplosionMachine extends IMachineFeature {
    default void checkWeatherOrTerrainExplosion(
            ServerLevel level, float explosionPower, double additionalFireChance) {
    }

    default void executeExplosion(ServerLevel serverLevel, float explosionPower) {
    }

    default void doExplosion(float explosionPower) {
        resetBoilerWater(this);
    }

    default void doExplosion(BlockPos pos, float explosionPower) {
        resetBoilerWater(this);
    }

    default void setOnFire(double additionalFireChance) {
    }

    default boolean shouldWeatherOrTerrainExplosion() {
        return false;
    }

    private static void resetBoilerWater(Object machine) {
        try {
            Field field = null;
            if (machine instanceof SteamBoilerMachine) {
                field = SteamBoilerMachine.class.getDeclaredField("hasNoWater");
            } else if (machine instanceof LargeBoilerMachine) {
                field = LargeBoilerMachine.class.getDeclaredField("hasNoWater");
            }
            if (field != null) {
                field.setAccessible(true);
                field.setBoolean(machine, false);
            }
        } catch (ReflectiveOperationException | RuntimeException ignored) {
        }
    }
}
