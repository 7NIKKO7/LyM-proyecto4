module Main

import IO;
import ParseTree;

import Parser;
import Syntax;
import TypeChecker;

void main() {
    loc file = |project://verilangproject/src/instance/testerrors.vl|;

    println("=== Parsing <file> ===");
    start[Module] tree = parseVeriLang(file);
    println("Parse OK.");
    println(tree);
    println();

    runCheck(file);
}