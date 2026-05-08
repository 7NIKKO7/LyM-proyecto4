module Parser

import ParseTree;
import Syntax;

start[Module] parseVeriLang(loc file) {
    return parse(#start[Module], file);
}

// Parses a string directly (useful for testing)
start[Module] parseVeriLangStr(str program) {
    return parse(#start[Module], program);
}
