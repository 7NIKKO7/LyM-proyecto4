module Plugin

import IO;
import ParseTree;
import util::Reflective;
import util::IDEServices;
import util::LanguageServer;
import Relation;

import Syntax;
import TypeChecker;

PathConfig pcfg = getProjectPathConfig(|project://verilangproject|);

Language verilangLang = language(pcfg, "VeriLang", "vl", "Plugin", "contribs");

set[LanguageService] contribs() = {
    parser(start[Module] (str program, loc src) {
        return parse(#start[Module], program, src);
    }),

    checker(TModel (start[Module] pt, PathConfig _pcfg) {
        return checkTree(pt);
    }, rascalPathConfig(pcfg))
};

void main() {
    registerLanguage(verilangLang);
}
