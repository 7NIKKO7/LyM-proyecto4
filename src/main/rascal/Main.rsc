module Main

import IO;
import ParseTree;
import Parser;
import Syntax;

void main() {
    loc file = |project://verilangproject/instance/test.vl|;
    println("Parsing <file>...");
    start[Module] tree = parseVeriLang(file);
    println("Parsing OK.");
    println("Result:");
    println(tree);
}