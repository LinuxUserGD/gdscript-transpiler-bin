class_name Parsertree

## GDScript Transpiler Properties Class
##
## Properties for Transpiler
##

## Method to process input string and list of tokens
func isinstanceof(element, classname: String):
	return element.get_script().get_global_name() == classname


func printtree(element, level: int) -> Dictionary:
	if isinstanceof(element, "Root"):
		var dictionary: Dictionary = {}
		if element.elem.size() > 0:
			for i in range (0, element.elem.size()):
				dictionary["Root " + str(i)] = printtree(element.elem[i], level)
		return dictionary
	elif isinstanceof(element, "Comment"):
		return {"Comment": {"value": {element.value: null}}}
	elif isinstanceof(element, "Classname"):
		return {"Classname": {"value": {element.value: null}}}
	elif isinstanceof(element, "Inherits"):
		return {"Inherits": {"value": {element.value: null}}}
	elif isinstanceof(element, "Ident"):
		return {"Ident": {"value": {element.value: null}}}
	elif isinstanceof(element, "Emptyline"):
		return {"Emptyline": null}
	elif isinstanceof(element, "Variable"):
		return {"Variable": {"name": {element.name: null}, "type": {element.type: null}, "value": printtree(element.value, level)}}
	elif isinstanceof(element, "Constant"):
		return {"Constant": {"name": {element.name: null}, "type": {element.type: null}, "value": printtree(element.value, level)}}
	elif isinstanceof(element, "Stringexpr"):
		return {"Stringexpr": {"value": {element.value: null}}}
	elif isinstanceof(element, "Numberexpr"):
		return {"Numberexpr": {"value": {element.value: null}}}
	elif isinstanceof(element, "Expressions"):
		var dictionary: Dictionary = {}
		if element.elem.size() > 0:
			for i in range (0, element.elem.size()):
				dictionary["Expression " + str(i)] = printtree(element.elem[i], level)
		return dictionary
	elif isinstanceof(element, "Operation"):
		return {"Operation": {"value": {element.value: null}}}
	elif isinstanceof(element, "Lbracket"):
		return {"Lbracket": null}
	elif isinstanceof(element, "Rbracket"):
		return {"Rbracket": null}
	elif isinstanceof(element, "Lparen"):
		return {"Lparen": null}
	elif isinstanceof(element, "Rparen"):
		return {"Rparen": null}
	elif isinstanceof(element, "Lcurlybrace"):
		return {"Lcurlybrace": null}
	elif isinstanceof(element, "Rcurlybrace"):
		return {"Rcurlybrace": null}
	elif isinstanceof(element, "Comma"):
		return {"Comma": null}
	elif isinstanceof(element, "Colon"):
		return {"Colon": null}
	elif isinstanceof(element, "Plus"):
		return {"Plus": null}
	elif isinstanceof(element, "Minus"):
		return {"Minus": null}
	elif isinstanceof(element, "Mul"):
		return {"Mul": null}
	elif isinstanceof(element, "Div"):
		return {"Div": null}
	elif isinstanceof(element, "Trueval"):
		return {"Trueval": null}
	elif isinstanceof(element, "Falseval"):
		return {"Falseval": null}
	elif isinstanceof(element, "Nothingval"):
		return {"Nothingval": null}
	elif isinstanceof(element, "Notval"):
		return {"Notval": null}
	elif isinstanceof(element, "Andval"):
		return {"Andval": null}
	elif isinstanceof(element, "Orval"):
		return {"Orval": null}
	elif isinstanceof(element, "And2val"):
		return {"And2val": null}
	elif isinstanceof(element, "Or2val"):
		return {"Or2val": null}
	elif isinstanceof(element, "Paren"):
		return {"Paren": {"child": printtree(element.child, level)}}
	return {"": null}

func printpt(element, level: int) -> String:
	if isinstanceof(element, "Root"):
		var out: String = ""
		if element.elem.size() > 0:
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
		var out = "var"
		out += " " + element.name
		if element.type != "Variant":
			out += ": " + element.type
		out += " = "
		out += eval_call(element.value)
		return out + "\n"
	elif isinstanceof(element, "Constant"):
		var out = "const"
		out += " " + element.name
		if element.type != "Variant":
			out += ": " + element.type
		out += " = "
		out += eval_call(element.value)
		return out + "\n"
	return ""

func eval_call(element):
	var out: String = ""
	if element != null:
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

func printrec(e: Dictionary, ch: String) -> String:
	var s: String = ""
	var k: Array = e.keys()
	var i: int = k.size() - 1
	for item in k:
		s += ch
		s += ("├─" if i != 0 else "└─" if ch != "" else "──")
		s += ("┐ " if e[item] != null else "  ")
		s += item
		s += "\n"
		if e[item] != null:
			s += printrec(e[item], ch + ("│ " if i != 0 else "  "))
		i -= 1
	return s
