module TypeChecker

import IO;
import ParseTree;
import String;
import Set;

import Syntax;
import Parser;

set[str] collectDefinitions(start[Module] pt) {
    set[str] defs = {};

    visit(pt) {
        case (Declaration)`defspace <Id name> end`:
            defs += {"<name>"};
        case (Declaration)`defspace <Id name> \< <Id parent> end`:
            defs += {"<name>"};
        case (Declaration)`defoperator <Id name> : <Type _> end`:
            defs += {"<name>"};
        case (Declaration)`defer <Id name> : <Type _> end`:
            defs += {"<name>"};
        case (Declaration)`defvar <Id name> : <Type _> end`:
            defs += {"<name>"};
    }
    return defs;
}

list[str] checkAnnotations(start[Module] pt) {
    list[str] errors = [];

    visit(pt) {
        case (Value)`<IntLiteral lit> : <TypeAnnotation ann>`: {
        if ("<ann>" != "Int") {
            errors += ["Error: literal entero <lit> anotado como <ann>, se esperaba Int"];
            }
        }

        case (Value)`<BoolLiteral lit> : <TypeAnnotation ann>`: {
        if ("<ann>" != "Bool") {
            errors += [
                "Error: literal booleano <lit> anotado como <ann>, se esperaba Bool"
            ];
        }
    }

        case (Value)`<CharLiteral lit> : <TypeAnnotation ann>`: {
        if ("<ann>" != "Char") {
            errors += [
                "Error: literal char <lit> anotado como <ann>, se esperaba Char"
            ];
        }
    }

        case (Value)`<StringLiteral lit> : <TypeAnnotation ann>`: {
        if ("<ann>" != "String") {
            errors += [
                "Error: literal string <lit> anotado como <ann>, se esperaba String"
            ];
            }
        }
    }
    return errors;
}

list[str] checkAttributes(start[Module] pt, set[str] defs) {
    list[str] errors = [];
    visit(pt) {
        case (Attribute)`<Id name>`:
            if ("<name>" notin defs)
                errors += ["Error: elemento <name> no esta definido"];
        case (Attribute)`<Id name> : <Id _>`:
            if ("<name>" notin defs)
                errors += ["Error: elemento <name> no esta definido"];
    }
    return errors;
}

list[str] checkTree(start[Module] pt) {
    set[str] defs = collectDefinitions(pt);

    return
        checkAnnotations(pt)
        + checkAttributes(pt, defs);
}

void runCheck(loc file) {
    start[Module] pt = parseVeriLang(file);
    println("=== Type checking <file> ===");
    list[str] errors = checkTree(pt);
    if (errors == [])
        println("OK - sin errores.");
    else {
        for (str e <- errors) {
            println(e);
        }
    }
}