class_name = "Parsertree"


def printtree(element, level):
    match element.get_script().get_global_name():
        case "Root":
            dictionary = {}
            if len(element.elem) > 0:
                for i in range(0, len(element.elem)):
                    dictionary["Root " + str(i)] = printtree(element.elem[i], level)
            return dictionary
        case "Comment":
            return {"Comment": {"value": {element.value: None}}}
        case "Classname":
            return {"Classname": {"value": {element.value: None}}}
        case "Inherits":
            return {"Inherits": {"value": {element.value: None}}}
        case "Ident":
            return {"Ident": {"value": {element.value: None}}}
        case "Emptyline":
            return {"Emptyline": None}
        case "Variable":
            return {
                "Variable": {
                    "name": {element.name: None},
                    "type": {element.type: None},
                    "value": printtree(element.value, level),
                }
            }
        case "Constant":
            return {
                "Constant": {
                    "name": {element.name: None},
                    "type": {element.type: None},
                    "value": printtree(element.value, level),
                }
            }
        case "Stringexpr":
            return {"Stringexpr": {"value": {element.value: None}}}
        case "Numberexpr":
            return {"Numberexpr": {"value": {element.value: None}}}
        case "Expressions":
            dictionary = {}
            if len(element.elem) > 0:
                for i in range(0, len(element.elem)):
                    dictionary["Expression " + str(i)] = printtree(
                        element.elem[i], level
                    )
            return dictionary
        case "Operation":
            return {"Operation": {"value": {element.value: None}}}
        case "Lbracket":
            return {"Lbracket": None}
        case "Rbracket":
            return {"Rbracket": None}
        case "Lparen":
            return {"Lparen": None}
        case "Rparen":
            return {"Rparen": None}
        case "Lcurlybrace":
            return {"Lcurlybrace": None}
        case "Rcurlybrace":
            return {"Rcurlybrace": None}
        case "Comma":
            return {"Comma": None}
        case "Colon":
            return {"Colon": None}
        case "Plus":
            return {"Plus": None}
        case "Minus":
            return {"Minus": None}
        case "Mul":
            return {"Mul": None}
        case "Div":
            return {"Div": None}
        case "Trueval":
            return {"Trueval": None}
        case "Falseval":
            return {"Falseval": None}
        case "Nothingval":
            return {"Nothingval": None}
        case "Notval":
            return {"Notval": None}
        case "Andval":
            return {"Andval": None}
        case "Orval":
            return {"Orval": None}
        case "And2val":
            return {"And2val": None}
        case "Or2val":
            return {"Or2val": None}
        case "Paren":
            return {"Paren": {"child": printtree(element.child, level)}}
    return {"": None}


def printpt(element, level):
    match element.get_script().get_global_name():
        case "Root":
            out = ""
            if len(element.elem) > 0:
                for e in element.elem:
                    for i in range(level):
                        out += "	"
                    out += printpt(e, level)
            return out
        case "Comment":
            return element.value + "\n"
        case "Classname":
            return "class_name " + element.value + "\n"
        case "Inherits":
            return "extends " + element.value + "\n"
        case "Emptyline":
            return "\n"
        case "Variable":
            out = "var"
            out += " " + element.name
            if element.type != "Variant":
                out += ": " + element.type
            out += " = "
            out += eval_call(element.value)
            return out + "\n"
        case "Constant":
            out = "const"
            out += " " + element.name
            if element.type != "Variant":
                out += ": " + element.type
            out += " = "
            out += eval_call(element.value)
            return out + "\n"
    return ""


def eval_call(element):
    out = ""
    if element != None:
        if element.get_script().get_global_name() == "Stringexpr":
            out += '"'
            out += element.value
            out += '"'
        elif element.get_script().get_global_name() == "Numberexpr":
            out += element.value
        elif element.get_script().get_global_name() == "Operation":
            out += element.value
        elif element.get_script().get_global_name() == "Ident":
            out += element.value
        elif element.get_script().get_global_name() == "Lbracket":
            out += "["
        elif element.get_script().get_global_name() == "Rbracket":
            out += "]"
        elif element.get_script().get_global_name() == "Lparen":
            out += "("
        elif element.get_script().get_global_name() == "Rparen":
            out += ")"
        elif element.get_script().get_global_name() == "Lcurlybrace":
            out += "{"
        elif element.get_script().get_global_name() == "Rcurlybrace":
            out += "}"
        elif element.get_script().get_global_name() == "Comma":
            out += ", "
        elif element.get_script().get_global_name() == "Colon":
            out += ": "
        elif element.get_script().get_global_name() == "Plus":
            out += " + "
        elif element.get_script().get_global_name() == "Minus":
            out += " - "
        elif element.get_script().get_global_name() == "Mul":
            out += " * "
        elif element.get_script().get_global_name() == "Div":
            out += " / "
        elif element.get_script().get_global_name() == "Trueval":
            out += "true"
        elif element.get_script().get_global_name() == "Falseval":
            out += "false"
        elif element.get_script().get_global_name() == "Nothingval":
            out += "null"
        elif element.get_script().get_global_name() == "Notval":
            out += "not "
        elif element.get_script().get_global_name() == "Andval":
            out += " and "
        elif element.get_script().get_global_name() == "Orval":
            out += " or "
        elif element.get_script().get_global_name() == "And2val":
            out += " && "
        elif element.get_script().get_global_name() == "Or2val":
            out += " || "
        elif element.get_script().get_global_name() == "Expressions":
            for e in element.elem:
                out += eval_call(e)
        elif element.get_script().get_global_name() == "Paren":
            out += "(" + eval_call(element.child) + ")"
    return out


def printrec(e, ch):
    s = ""
    k = e.keys()
    i = len(k) - 1
    for item in k:
        s += ch
        s += "├─" if i != 0 else "└─" if ch != "" else "──"
        s += "┐ " if e[item] != None else "  "
        s += item
        s += "\n"
        if e[item] != None:
            s += printrec(e[item], ch + ("│ " if i != 0 else "  "))
        i -= 1
    return s


def get_script():
    class Script:
        def get_global_name():
            return class_name

    return Script
