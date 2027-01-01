import java.io.*;
import java.util.*;
import com.jpexs.decompiler.flash.SWF;
import com.jpexs.decompiler.flash.abc.*;
import com.jpexs.decompiler.flash.abc.avm2.AVM2Code;
import com.jpexs.helpers.MemoryInputStream;

/** Report input-related property usage in AVM2 methods. Feed with scan_ui.py --abc. */
class InspectInput {
    private static final Set<String> direct = Set.of("shiftKey", "SHIFT", "MODIFIER_SHIFT",
        "ctrlKey", "modShift", "modifiers", "KeyModifiers", "keyModifiers", "modifierKeys");
    private static final Set<String> keyboard = Set.of("keyCode", "charCode", "FromKeyBinding",
        "Keyboard", "KeyCodes", "KeyboardEvent", "keyDown", "keyUp", "inputTrigger");

    static int inspect(String key, ABC abc) {
        var pool = abc.constants;
        String[] names = new String[pool.getMultinameCount()];
        for (int i = 1; i < names.length; i++) {
            int id = pool.getMultiname(i).name_index;
            if (id > 0) names[i] = pool.getString(id);
        }
        for (var body : abc.bodies) {
            Set<String> refs = new LinkedHashSet<>();
            boolean numeric = false;
            for (var ins : body.getCode().code) {
                var ops = ins.definition.operands;
                if (ops.length == 0) continue;
                if (ops[0] == AVM2Code.DAT_MULTINAME_INDEX) {
                    var name = names[ins.operands[0]];
                    if (name != null) refs.add(name);
                }
                long value = -1;
                switch (ins.definition.instructionName) {
                    case "pushbyte": case "pushshort": value = ins.operands[0]; break;
                    case "pushint": value = pool.getInt(ins.operands[0]); break;
                    case "pushuint": value = pool.getUInt(ins.operands[0]); break;
                }
                if (value == 16 || value == 160 || value == 161) numeric = true;
            }
            boolean code = numeric && !Collections.disjoint(refs, keyboard);
            if (code || !Collections.disjoint(refs, direct)) {
                System.out.println(key + " " + body.method_info + (code ? " numeric " : " named ")
                    + String.join(" ", refs));
            }
        }
        return abc.bodies.size();
    }

    public static void main(String[] args) throws IOException {
        var in = new DataInputStream(new BufferedInputStream(System.in));
        var swf = new SWF();
        int blocks = 0, methods = 0;
        for (int n; (n = in.readInt()) > 0;) {
            String key = in.readUTF();
            var stream = new ABCInputStream(new MemoryInputStream(in.readNBytes(n)));
            methods += inspect(key, new ABC(stream, swf, null));
            blocks++;
        }
        System.err.printf("%d ABC blocks, %d method bodies%n", blocks, methods);
    }
}
