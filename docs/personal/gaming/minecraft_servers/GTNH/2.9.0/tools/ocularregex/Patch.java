import java.nio.file.Files;
import java.nio.file.Path;

import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.MethodVisitor;
import org.objectweb.asm.Opcodes;

// Usage: java -cp <asm> Patch.java <XMLConfigHandler.class in> <out>
// Bounds the lookbehind in TAG_BODY_REGEX so matching is linear, not quadratic.
// Same matches as long as no <init>, <line> or <setting> tag is over 512 chars.
public class Patch {
    static final String OLD = "(?<=<(init|line|setting)[^>]*>).*?(?=</\\1>)";
    static final String NEW = "(?<=<(init|line|setting)[^>]{0,512}>).*?(?=</\\1>)";

    public static void main(String[] args) throws Exception {
        ClassReader reader = new ClassReader(Files.readAllBytes(Path.of(args[0])));
        ClassWriter writer = new ClassWriter(reader, 0);
        int[] hits = {0};
        reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int acc, String name, String desc, String sig,
                    String[] exc) {
                MethodVisitor mv = super.visitMethod(acc, name, desc, sig, exc);
                return new MethodVisitor(Opcodes.ASM9, mv) {
                    @Override
                    public void visitLdcInsn(Object value) {
                        if (OLD.equals(value)) {
                            hits[0]++;
                            value = NEW;
                        }
                        super.visitLdcInsn(value);
                    }
                };
            }
        }, 0);
        if (hits[0] != 1) {
            throw new IllegalStateException("expected the regex once, found " + hits[0]);
        }
        Files.write(Path.of(args[1]), writer.toByteArray());
    }
}
