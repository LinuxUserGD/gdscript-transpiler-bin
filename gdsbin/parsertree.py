class_name = "Parsertree"


def isinstanceof(element, classname):
    return element.get_script().get_global_name() == classname


def printtree(element, level):
    if isinstanceof(element, "Root"):
        dictionary = {}
        if len(element.elem) > 0:
            for i in range(0, len(element.elem)):
                dictionary["Root " + str(i)] = printtree(element.elem[i], level)
        return dictionary
    elif isinstanceof(element, "Comment"):
        return {"Comment": {"value": {element.value: None}}}
    elif isinstanceof(element, "Classname"):
        return {"Classname": {"value": {element.value: None}}}
    elif isinstanceof(element, "Inherits"):
        return {"Inherits": {"value": {element.value: None}}}
    elif isinstanceof(element, "Ident"):
        return {"Ident": {"value": {element.value: None}}}
    elif isinstanceof(element, "Emptyline"):
        return {"Emptyline": None}
    elif isinstanceof(element, "Variable"):
        return {
            "Variable": {
                "name": {element.name: None},
                "type": {element.type: None},
                "value": printtree(element.value, level),
            }
        }
    elif isinstanceof(element, "Constant"):
        return {
            "Constant": {
                "name": {element.name: None},
                "type": {element.type: None},
                "value": printtree(element.value, level),
            }
        }
    elif isinstanceof(element, "Stringexpr"):
        return {"Stringexpr": {"value": {element.value: None}}}
    elif isinstanceof(element, "Numberexpr"):
        return {"Numberexpr": {"value": {element.value: None}}}
    elif isinstanceof(element, "Expressions"):
        dictionary = {}
        if len(element.elem) > 0:
            for i in range(0, len(element.elem)):
                dictionary["Expression " + str(i)] = printtree(element.elem[i], level)
        return dictionary
    elif isinstanceof(element, "Operation"):
        return {"Operation": {"value": {element.value: None}}}
    elif isinstanceof(element, "Lbracket"):
        return {"Lbracket": None}
    elif isinstanceof(element, "Rbracket"):
        return {"Rbracket": None}
    elif isinstanceof(element, "Lparen"):
        return {"Lparen": None}
    elif isinstanceof(element, "Rparen"):
        return {"Rparen": None}
    elif isinstanceof(element, "Lcurlybrace"):
        return {"Lcurlybrace": None}
    elif isinstanceof(element, "Rcurlybrace"):
        return {"Rcurlybrace": None}
    elif isinstanceof(element, "Comma"):
        return {"Comma": None}
    elif isinstanceof(element, "Colon"):
        return {"Colon": None}
    elif isinstanceof(element, "Plus"):
        return {"Plus": None}
    elif isinstanceof(element, "Minus"):
        return {"Minus": None}
    elif isinstanceof(element, "Mul"):
        return {"Mul": None}
    elif isinstanceof(element, "Div"):
        return {"Div": None}
    elif isinstanceof(element, "Trueval"):
        return {"Trueval": None}
    elif isinstanceof(element, "Falseval"):
        return {"Falseval": None}
    elif isinstanceof(element, "Nothingval"):
        return {"Nothingval": None}
    elif isinstanceof(element, "Notval"):
        return {"Notval": None}
    elif isinstanceof(element, "Andval"):
        return {"Andval": None}
    elif isinstanceof(element, "Orval"):
        return {"Orval": None}
    elif isinstanceof(element, "And2val"):
        return {"And2val": None}
    elif isinstanceof(element, "Or2val"):
        return {"Or2val": None}
    elif isinstanceof(element, "Paren"):
        return {"Paren": {"child": printtree(element.child, level)}}
    return {"": None}


def printpt(element, level):
    if isinstanceof(element, "Root"):
        out = ""
        if len(element.elem) > 0:
            for e in element.elem:
                for i in range(level):
                    out += "	"
                out += printpt(e, level)
        return out
    elif isinstanceof(element, "Comment"):
        return element.value + "\n"
    elif isinstanceof(element, "Classname"):
        return "class_name " + element.value + "\n"
    elif isinstanceof(element, "Inherits"):
        return "extends " + element.value + "\n"
    elif isinstanceof(element, "Emptyline"):
        return "\n"
    elif isinstanceof(element, "Variable"):
        out = "var"
        out += " " + element.name
        if element.type != "Variant":
            out += ": " + element.type
        out += " = "
        out += eval_call(element.value)
        return out + "\n"
    elif isinstanceof(element, "Constant"):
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
        if isinstanceof(element, "Stringexpr"):
            out += '"'
            out += element.value
            out += '"'
        elif isinstanceof(element, "Numberexpr"):
            out += element.value
        elif isinstanceof(element, "Operation"):
            out += element.value
        elif isinstanceof(element, "Ident"):
            out += element.value
        elif isinstanceof(element, "Lbracket"):
            out += "["
        elif isinstanceof(element, "Rbracket"):
            out += "]"
        elif isinstanceof(element, "Lparen"):
            out += "("
        elif isinstanceof(element, "Rparen"):
            out += ")"
        elif isinstanceof(element, "Lcurlybrace"):
            out += "{"
        elif isinstanceof(element, "Rcurlybrace"):
            out += "}"
        elif isinstanceof(element, "Comma"):
            out += ", "
        elif isinstanceof(element, "Colon"):
            out += ": "
        elif isinstanceof(element, "Plus"):
            out += " + "
        elif isinstanceof(element, "Minus"):
            out += " - "
        elif isinstanceof(element, "Mul"):
            out += " * "
        elif isinstanceof(element, "Div"):
            out += " / "
        elif isinstanceof(element, "Trueval"):
            out += "true"
        elif isinstanceof(element, "Falseval"):
            out += "false"
        elif isinstanceof(element, "Nothingval"):
            out += "null"
        elif isinstanceof(element, "Notval"):
            out += "not "
        elif isinstanceof(element, "Andval"):
            out += " and "
        elif isinstanceof(element, "Orval"):
            out += " or "
        elif isinstanceof(element, "And2val"):
            out += " && "
        elif isinstanceof(element, "Or2val"):
            out += " || "
        elif isinstanceof(element, "Expressions"):
            for e in element.elem:
                out += eval_call(e)
        elif isinstanceof(element, "Paren"):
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
