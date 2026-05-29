module RunnerJson

import Syntax;
import Parser;
import TypeChecker;

import ParseTree;
import IO;
import Set;
import List;
import String;

str esc(str s) =
    replaceAll(replaceAll(replaceAll(replaceAll(
        s, "\\", "\\\\"), "\"", "\\\""), "\n", "\\n"), "\t", "\\t");

str jsonArr(list[str] items) =
    "[<intercalate(", ", [ "\"<esc(i)>\"" | i <- items ])>]";

str jsonResult(
    bool success,
    str modName,
    bool parseOk,
    bool tcOk,
    bool semOk,
    list[str] tcErrs,
    list[str] semErrs,
    list[str] output,
    str err,
    str codigoFormateado,
    str resumen
) =
    "{\"success\":<success>,"
    + "\"module\":\"<esc(modName)>\","
    + "\"parseOk\":<parseOk>,"
    + "\"typeCheckOk\":<tcOk>,"
    + "\"semanticOk\":<semOk>,"
    + "\"typeErrors\":<jsonArr(tcErrs)>,"
    + "\"semanticErrors\":<jsonArr(semErrs)>,"
    + "\"output\":<jsonArr(output)>,"
    + "\"error\":\"<esc(err)>\","
    + "\"codigoFormateado\":\"<esc(codigoFormateado)>\","
    + "\"resumen\":\"<esc(resumen)>\"}";

str extractModuleName(start[Module] pt) {
    str name = "unknown";
    visit (pt) {
        case (Module)`defmodule <Id n> <ImportList _> <Declaration* _> end`:
            name = "<n>";
    }
    return name;
}

str buildResumen(start[Module] pt) {
    list[str] lines = [];

    // Imports
    list[str] imports = [];
    visit (pt) { case (UsingClause)`using <Id n>`: imports += ["<n>"]; }
    if (!isEmpty(imports))
        lines += ["Imports: <intercalate(", ", imports)>"];

    // Spaces
    list[str] spaces = [];
    visit (pt) {
        case (Declaration)`defspace <Id n> end`: spaces += ["<n>"];
        case (Declaration)`defspace <Id n> \< <Id p> end`: spaces += ["<n> \< <p>"];
    }
    if (!isEmpty(spaces))
        lines += ["Spaces: <intercalate(", ", spaces)>"];

    // Operators
    list[str] ops = [];
    visit (pt) {
        case (Declaration)`defoperator <Id n> : <Type t> end`: ops += ["<n>: <t>"];
    }
    if (!isEmpty(ops))
        lines += ["Operators: <intercalate(", ", ops)>"];

    // Variables
    list[str] vars = [];
    visit (pt) {
        case (Declaration)`defvar <Id n> : <Type t> end`: vars += ["<n>: <t>"];
        case (Declaration)`defvar <Id v> : <Type t> , <Id v2> : <Type t2> end`:
            vars += ["<v>: <t>", "<v2>: <t2>"];
    }
    if (!isEmpty(vars))
        lines += ["Variables: <intercalate(", ", vars)>"];

    // Relations
    list[str] rels = [];
    visit (pt) {
        case (Declaration)`defer <Id n> : <Type t> end`: rels += ["<n>: <t>"];
    }
    if (!isEmpty(rels))
        lines += ["Relations: <intercalate(", ", rels)>"];

    // Expressions
    int exprCount = 0;
    visit (pt) {
        case (Declaration)`defexpression <Expression _> end`: exprCount += 1;
    }
    if (exprCount > 0)
        lines += ["Expressions: <exprCount>"];

    // Rules
    int ruleCount = 0;
    visit (pt) {
        case (Declaration)`defrule <OperatorApplication _> -\> <OperatorApplication _> end`: ruleCount += 1;
    }
    if (ruleCount > 0)
        lines += ["Rules: <ruleCount>"];

    return intercalate(" | ", lines);
}

void main(list[str] args) {

    // 1. Leer archivo
    str src;
    loc file;
    try {
        file = isEmpty(args)
            ? |project://verilangproject/src/instance/test.vl|
            : (startsWith(args[0], "/") ? |file:///| + args[0] : |cwd:///| + args[0]);
        src = readFile(file);
    } catch e: {
        println(jsonResult(false, "", false, false, false, [], [], [], "No se pudo leer el archivo: <e>", "", ""));
        return;
    }

    // 2. Parsing
    start[Module] pt;
    try {
        pt = parse(#start[Module], src);
    } catch ParseError(loc at): {
        println(jsonResult(false, "", false, false, false, [], [], [], "Error de parsing en <at>", "", ""));
        return;
    } catch e: {
        println(jsonResult(false, "", false, false, false, [], [], [], "Error de parsing: <e>", "", ""));
        return;
    }

    // 3. Nombre del módulo y resumen
    str modName = extractModuleName(pt);
    str resumen = buildResumen(pt);

    // 4. Type checking (semántica)
    list[str] tcErrs = checkTree(pt);
    bool tcOk = isEmpty(tcErrs);

    // 5. Output: lista de declaraciones como "ejecución"
    list[str] output = [];
    visit (pt) {
        case (Declaration)`defexpression <Expression e> end`:
            output += ["expression: <trim("<e>")>"];
        case (Declaration)`defrule <OperatorApplication lhs> -\> <OperatorApplication rhs> end`:
            output += ["rule: <trim("<lhs>")> -\> <trim("<rhs>")>"];
    }

    println(jsonResult(
        tcOk,        // success
        modName,
        true,        // parseOk
        tcOk,        // typeCheckOk
        tcOk,        // semanticOk
        tcErrs,      // typeErrors
        [],          // semErrs (cubierto por tcErrs)
        output,
        "",
        src,         // codigoFormateado: el fuente original
        resumen
    ));
}