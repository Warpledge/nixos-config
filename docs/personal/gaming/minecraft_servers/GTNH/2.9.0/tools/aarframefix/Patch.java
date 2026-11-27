import java.nio.file.Files;
import java.nio.file.Path;

import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.Opcodes;
import org.objectweb.asm.tree.AbstractInsnNode;
import org.objectweb.asm.tree.ClassNode;
import org.objectweb.asm.tree.MethodInsnNode;
import org.objectweb.asm.tree.MethodNode;

// Usage: java -cp <asm>:<asm-tree> Patch.java <MTE_AAR.class in> <out>
// Wraps the Iodine getFrameBox(1) result in <clinit> with AARFrameFix.orPtfe.
public class Patch {
    public static void main(String[] args) throws Exception {
        ClassNode cn = new ClassNode();
        new ClassReader(Files.readAllBytes(Path.of(args[0]))).accept(cn, 0);
        int hits = 0;
        for (MethodNode m : cn.methods) {
            if (!m.name.equals("<clinit>")) continue;
            for (AbstractInsnNode i : m.instructions.toArray()) {
                if (i instanceof MethodInsnNode mi && mi.name.equals("getFrameBox")
                        && mi.owner.equals("gtPlusPlus/core/material/Material")) {
                    m.instructions.insert(i, new MethodInsnNode(Opcodes.INVOKESTATIC,
                        "com/gtnh/processingplus/machines/AARFrameFix", "orPtfe",
                        "(Lnet/minecraft/item/ItemStack;)Lnet/minecraft/item/ItemStack;", false));
                    hits++;
                }
            }
        }
        if (hits != 1) throw new IllegalStateException("expected 1 getFrameBox call, found " + hits);
        ClassWriter cw = new ClassWriter(ClassWriter.COMPUTE_MAXS);
        cn.accept(cw);
        Files.write(Path.of(args[1]), cw.toByteArray());
    }
}
