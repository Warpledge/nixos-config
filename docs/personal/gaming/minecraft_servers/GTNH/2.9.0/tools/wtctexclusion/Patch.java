import java.nio.file.Files;
import java.nio.file.Path;

import org.objectweb.asm.AnnotationVisitor;
import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.Opcodes;

// Usage: java -cp <asm> Patch.java <WtctCore.class in> <out>
// WtctCore excludes all of com.asdflj.wtct.coremod from class transformers, which
// includes its mixin package, so every WTCT mixin fails with
// PACKAGE_TRANSFORMER_EXCLUSION. Exclude everything in it except mixin/ instead.
public class Patch {
    static final String ANNOTATION =
            "Lcpw/mods/fml/relauncher/IFMLLoadingPlugin$TransformerExclusions;";
    static final String OLD = "com.asdflj.wtct.coremod";
    static final String[] NEW = {
        "com.asdflj.wtct.coremod.WtctCore",
        "com.asdflj.wtct.coremod.ClassTransformer",
        "com.asdflj.wtct.coremod.Mixins",
        "com.asdflj.wtct.coremod.AE2LatePlugin",
        "com.asdflj.wtct.coremod.transform.",
        "com.asdflj.wtct.coremod.hooker.",
    };

    public static void main(String[] args) throws Exception {
        ClassReader reader = new ClassReader(Files.readAllBytes(Path.of(args[0])));
        ClassWriter writer = new ClassWriter(reader, 0);
        int[] hits = {0};
        reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public AnnotationVisitor visitAnnotation(String desc, boolean visible) {
                AnnotationVisitor av = super.visitAnnotation(desc, visible);
                if (!ANNOTATION.equals(desc)) {
                    return av;
                }
                return new AnnotationVisitor(Opcodes.ASM9, av) {
                    @Override
                    public AnnotationVisitor visitArray(String name) {
                        AnnotationVisitor arr = super.visitArray(name);
                        return new AnnotationVisitor(Opcodes.ASM9, arr) {
                            @Override
                            public void visit(String n, Object value) {
                                if (!OLD.equals(value)) {
                                    super.visit(n, value);
                                    return;
                                }
                                hits[0]++;
                                for (String v : NEW) {
                                    super.visit(n, v);
                                }
                            }
                        };
                    }
                };
            }
        }, 0);
        if (hits[0] != 1) {
            throw new IllegalStateException("expected the exclusion once, found " + hits[0]);
        }
        Files.write(Path.of(args[1]), writer.toByteArray());
    }
}
