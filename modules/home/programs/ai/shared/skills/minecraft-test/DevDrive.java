package REPLACE.client;

import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Objects;
import java.util.function.Supplier;

import com.mojang.logging.LogUtils;

import net.minecraft.client.KeyMapping;
import net.minecraft.client.Minecraft;
import net.minecraft.client.Screenshot;
import net.minecraft.client.gui.screens.AccessibilityOnboardingScreen;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.core.BlockPos;
import net.minecraft.core.registries.Registries;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.Difficulty;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.Items;
import net.minecraft.world.level.GameRules;
import net.minecraft.world.level.GameType;
import net.minecraft.world.level.LevelSettings;
import net.minecraft.world.level.WorldDataConfiguration;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.levelgen.WorldOptions;
import net.minecraft.world.level.levelgen.presets.WorldPresets;
import net.minecraft.world.phys.Vec3;
import net.minecraftforge.event.TickEvent;
import net.minecraftforge.eventbus.api.SubscribeEvent;

/** TEMPORARY scripted test (minecraft-test skill), deleted before the commit. DEVDRIVE */
public final class DevDrive {

    /** Top of a superflat world: the first air block above the grass. */
    static final int Y = -60;

    private record Step(int ticks, Runnable run) {}

    private final Minecraft mc = Minecraft.getInstance();
    private final Deque<Step> steps = new ArrayDeque<>();
    private int wait = 40, fails;
    private boolean started, inWorld;
    private String lastScreen = "";

    //---------------------------------------------------------------------
    // REPLACE: the test. Every line queues a step; nothing runs until its turn.
    //---------------------------------------------------------------------
    private void script() {
        hold("cobblestone 64");
        tp(0.5, Y, 0.5);
        look(2.5, Y, 0.5); // the top of the ground block to place on
        shot("before");
        use();
        check("one block placed", () -> count(at(1, Y, -2), at(4, Y + 3, 3), Blocks.COBBLESTONE), 1);
        check("one block used", () -> has(Items.COBBLESTONE), 63);
        info("holding", () -> sp().getMainHandItem());
    }

    //---------------------------------------------------------------------
    // Steps
    //---------------------------------------------------------------------
    static void log(String s) {
        LogUtils.getLogger().warn("DEVDRIVE {}", s);
    }

    /** Runs on the client thread, then waits. Read or set client state only in here. */
    void then(int ticks, Runnable r) {
        steps.add(new Step(ticks, r));
    }

    /** Runs on the server thread and waits for it. */
    void server(Runnable r) {
        then(2, () -> ask(() -> {
            r.run();
            return "";
        }));
    }

    /** Passes when the server's answer equals {@code want}. */
    void check(String name, Supplier<Object> got, Object want) {
        then(1, () -> verdict(name, ask(got), want));
    }

    /** As {@link #check}, answered on the client thread. */
    void checkClient(String name, Supplier<Object> got, Object want) {
        then(1, () -> verdict(name, got.get(), want));
    }

    /** Logs a value without judging it: use it to find out what to expect. */
    void info(String name, Supplier<Object> got) {
        then(1, () -> log("INFO " + name + ": " + ask(got)));
    }

    private void verdict(String name, Object got, Object want) {
        boolean ok = Objects.equals(got, want);
        if (!ok) fails++;
        log((ok ? "OK   " : "FAIL ") + name + ": " + got + (ok ? "" : " (want " + want + ")"));
    }

    private Object ask(Supplier<Object> got) {
        try {
            return srv().submit(got).get();
        } catch (Exception e) {
            LogUtils.getLogger().error("DEVDRIVE FAIL server step threw", e);
            fails++;
            return "threw " + e.getCause();
        }
    }

    //---------------------------------------------------------------------
    // Player
    //---------------------------------------------------------------------
    /** A command run as the player with full rights, no leading slash. */
    void cmd(String c) {
        server(() -> srv().getCommands().performPrefixedCommand(srv().createCommandSourceStack()
            .withSuppressedOutput().withEntity(sp()).withPosition(sp().position()).withLevel(lv()), c));
    }

    void tp(double x, double y, double z) {
        cmd("tp @s " + x + " " + y + " " + z);
        then(8, () -> {});
    }

    /** Puts "id count" in the main hand. */
    void hold(String item) {
        cmd("item replace entity @s weapon.mainhand with " + item);
        then(4, () -> {});
    }

    void look(double x, double y, double z) {
        then(5, () -> {
            Vec3 e = mc.player.getEyePosition();
            double dx = x - e.x, dy = y - e.y, dz = z - e.z;
            mc.player.setYRot((float) (Math.toDegrees(Math.atan2(dz, dx)) - 90));
            mc.player.setXRot((float) -Math.toDegrees(Math.atan2(dy, Math.sqrt(dx * dx + dz * dz))));
        });
    }

    /** Taps a key binding, the mod's own included. Skips the keyboard, so conflicts don't show. */
    void press(Supplier<KeyMapping> key) {
        down(key);
        up(key);
    }

    void down(Supplier<KeyMapping> key) {
        then(2, () -> {
            KeyMapping.set(key.get().getKey(), true);
            KeyMapping.click(key.get().getKey());
        });
    }

    void up(Supplier<KeyMapping> key) {
        then(6, () -> KeyMapping.set(key.get().getKey(), false));
    }

    void use() {
        press(() -> mc.options.keyUse);
    }

    void attack() {
        press(() -> mc.options.keyAttack);
    }

    /** Keys held by {@link #type}; SKILL.md's mixin makes InputConstants.isKeyDown see them. */
    public static final java.util.Set<Integer> DOWN = new java.util.HashSet<>();

    /** Types a GLFW key through the game's keyboard handler, so every mod hears it; {@code with}: 340 Shift, 341 Ctrl. */
    void type(String name, int key, int... with) {
        then(4, () -> mc.tell(() -> {
            for (int w : with) key(w, true);
            key(key, true);
        }));
        then(1, () -> {
            StringBuilder b = new StringBuilder();
            for (KeyMapping k : mc.options.keyMappings)
                if (k.getKey().getValue() == key && k.isDown()) b.append(' ').append(k.getName());
            log("INFO " + name + " screen " + (mc.screen == null ? "none" : mc.screen.getClass().getName())
                + ", bindings down:" + b);
        });
        then(6, () -> mc.tell(() -> {
            key(key, false);
            for (int w : with) key(w, false);
        }));
    }

    private void key(int key, boolean on) {
        if (on) DOWN.add(key);
        int mods = (DOWN.contains(340) ? 1 : 0) | (DOWN.contains(341) ? 2 : 0) | (DOWN.contains(342) ? 4 : 0);
        mc.keyboardHandler.keyPress(mc.getWindow().getWindow(), key,
            org.lwjgl.glfw.GLFW.glfwGetKeyScancode(key), on ? 1 : 0, mods);
        if (!on) DOWN.remove(key);
    }

    /** Clicks a mouse button (0 left, 1 right) through the game's mouse handler. */
    void mouse(int button) {
        for (int action = 1; action >= 0; action--) {
            int a = action;
            then(6, () -> mc.tell(() -> handler("m_91530_", new Class<?>[] { long.class, int.class, int.class, int.class },
                mc.getWindow().getWindow(), button, a, 0)));
        }
    }

    void scroll(double by) {
        then(6, () -> mc.tell(() -> handler("m_91526_", new Class<?>[] { long.class, double.class, double.class },
            mc.getWindow().getWindow(), 0.0, by)));
    }

    private void handler(String srg, Class<?>[] types, Object... args) {
        try {
            net.minecraftforge.fml.util.ObfuscationReflectionHelper
                .findMethod(net.minecraft.client.MouseHandler.class, srg, types).invoke(mc.mouseHandler, args);
        } catch (ReflectiveOperationException e) {
            throw new RuntimeException(e);
        }
    }

    /** Left-clicks the open screen, in GUI-scaled pixels. */
    void click(double x, double y) {
        then(2, () -> {
            mc.screen.mouseClicked(x, y, 0);
            mc.screen.mouseReleased(x, y, 0);
        });
    }

    /** Saves screenshots/devdrive-name.png in the game folder. */
    void shot(String name) {
        then(5, () -> {});
        then(3, () -> Screenshot.grab(mc.gameDirectory, "devdrive-" + name + ".png",
            mc.getMainRenderTarget(), c -> {}));
    }

    //---------------------------------------------------------------------
    // World, for the suppliers of check and info
    //---------------------------------------------------------------------
    MinecraftServer srv() {
        return mc.getSingleplayerServer();
    }

    ServerPlayer sp() {
        return srv().getPlayerList().getPlayers().get(0);
    }

    ServerLevel lv() {
        return sp().serverLevel();
    }

    static BlockPos at(int x, int y, int z) {
        return new BlockPos(x, y, z);
    }

    int has(Item item) {
        return sp().getInventory().countItem(item);
    }

    int count(BlockPos from, BlockPos to, Block block) {
        int n = 0;
        for (BlockPos p : BlockPos.betweenClosed(from, to)) if (lv().getBlockState(p).is(block)) n++;
        return n;
    }

    //---------------------------------------------------------------------
    // Driver: title screen, new flat survival world, the steps, quit
    //---------------------------------------------------------------------
    @SubscribeEvent
    public void onTick(TickEvent.ClientTickEvent e) {
        if (e.phase != TickEvent.Phase.START) return;
        ignoreUser();
        String screen = mc.screen == null ? "none" : mc.screen.getClass().getName();
        if (!screen.equals(lastScreen)) log("SCREEN " + (lastScreen = screen));
        if (mc.level != null && mc.player != null && !inWorld) {
            inWorld = true;
            wait = 100;
            setup();
            script();
            then(5, () -> {
                log("DONE fails=" + fails);
                mc.stop();
            });
        }
        if (wait-- > 0) return;
        if (!started) {
            if (atTitle(screen)) newWorld();
            return;
        }
        if (!inWorld || steps.isEmpty()) return;
        Step s = steps.poll();
        wait = s.ticks;
        try {
            s.run.run();
        } catch (Throwable t) {
            fails++;
            LogUtils.getLogger().error("DEVDRIVE FAIL step threw", t);
        }
    }

    /** Cuts the window off from the real mouse and keyboard, and leaves the user's cursor free. */
    private void ignoreUser() {
        long w = mc.getWindow().getWindow();
        org.lwjgl.glfw.GLFW.glfwSetCursorPosCallback(w, null);
        org.lwjgl.glfw.GLFW.glfwSetMouseButtonCallback(w, null);
        org.lwjgl.glfw.GLFW.glfwSetScrollCallback(w, null);
        org.lwjgl.glfw.GLFW.glfwSetKeyCallback(w, null);
        org.lwjgl.glfw.GLFW.glfwSetCharModsCallback(w, null);
        org.lwjgl.glfw.GLFW.glfwSetInputMode(w, org.lwjgl.glfw.GLFW.GLFW_CURSOR, org.lwjgl.glfw.GLFW.GLFW_CURSOR_NORMAL);
    }

    /** Packs replace the title screen, so its name counts too. */
    private boolean atTitle(String screen) {
        if (mc.getOverlay() != null || mc.screen == null) return false;
        if (mc.screen instanceof AccessibilityOnboardingScreen) { // a first launch
            mc.options.onboardAccessibility = false;
            mc.setScreen(new TitleScreen());
            return false;
        }
        String s = screen.toLowerCase();
        return mc.screen instanceof TitleScreen || s.contains("title") || s.contains("menu");
    }

    private void newWorld() {
        started = true;
        var settings = new LevelSettings("devdrive", GameType.SURVIVAL, false, Difficulty.PEACEFUL,
            true, new GameRules(), WorldDataConfiguration.DEFAULT);
        mc.createWorldOpenFlows().createFreshLevel("devdrive" + System.currentTimeMillis(), settings,
            new WorldOptions(1, false, false), r -> r.registryOrThrow(Registries.WORLD_PRESET)
                .getHolderOrThrow(WorldPresets.FLAT).value().createWorldDimensions());
    }

    private void setup() {
        then(60, () -> {
            mc.setScreen(null);
            mc.options.pauseOnLostFocus = false;
        });
        cmd("gamerule doMobSpawning false");
        cmd("gamerule doDaylightCycle false");
        cmd("time set 6000");
        cmd("effect give @s resistance infinite 5 true");
        cmd("clear @s");
    }
}
