class_name Parsertree

## GDScript Transpiler Properties Class
##
## Properties for Transpiler
##

## Method to process input string and list of tokens

func printtree(element, level: int) -> Dictionary:
	match element.get_script().get_global_name():
		"Root":
			var dictionary: Dictionary = {}
			if element.elem.size() > 0:
				for i in range (0, element.elem.size()):
					dictionary["Root " + str(i)] = printtree(element.elem[i], level)
			return dictionary
		"Comment":
			return {"Comment": {"value": {element.value: null}}}
		"Classname":
			return {"Classname": {"value": {element.value: null}}}
		"Inherits":
			return {"Inherits": {"value": {element.value: null}}}
		"Ident":
			return {"Ident": {"value": {element.value: null}}}
		"Emptyline":
			return {"Emptyline": null}
		"Variable":
			return {"Variable": {"name": {element.name: null}, "type": {element.type: null}, "value": printtree(element.value, level)}}
		"Constant":
			return {"Constant": {"name": {element.name: null}, "type": {element.type: null}, "value": printtree(element.value, level)}}
		"Stringexpr":
			return {"Stringexpr": {"value": {element.value: null}}}
		"Numberexpr":
			return {"Numberexpr": {"value": {element.value: null}}}
		"Expressions":
			var dictionary: Dictionary = {}
			if element.elem.size() > 0:
				for i in range (0, element.elem.size()):
					dictionary["Expression " + str(i)] = printtree(element.elem[i], level)
			return dictionary
		"Operation":
			return {"Operation": {"value": {element.value: null}}}
		"Lbracket":
			return {"Lbracket": null}
		"Rbracket":
			return {"Rbracket": null}
		"Lparen":
			return {"Lparen": null}
		"Rparen":
			return {"Rparen": null}
		"Lcurlybrace":
			return {"Lcurlybrace": null}
		"Rcurlybrace":
			return {"Rcurlybrace": null}
		"Comma":
			return {"Comma": null}
		"Colon":
			return {"Colon": null}
		"Plus":
			return {"Plus": null}
		"Minus":
			return {"Minus": null}
		"Mul":
			return {"Mul": null}
		"Div":
			return {"Div": null}
		"Trueval":
			return {"Trueval": null}
		"Falseval":
			return {"Falseval": null}
		"Nothingval":
			return {"Nothingval": null}
		"Notval":
			return {"Notval": null}
		"Andval":
			return {"Andval": null}
		"Orval":
			return {"Orval": null}
		"And2val":
			return {"And2val": null}
		"Or2val":
			return {"Or2val": null}
		"Paren":
			return {"Paren": {"child": printtree(element.child, level)}}
	return {"": null}

func printpt(element, level: int) -> String:
	match element.get_script().get_global_name():
		"Root":
			var out: String = ""
			if element.elem.size() > 0:
				for e in element.elem:
					for i in range(level):
						out += "	"
					out += printpt(e, level)
			return out
		"Comment":
			return element.value + "\n"
		"Classname":
			return "class_name " + element.value + "\n"
		"Inherits":
			return "extends " + element.value + "\n"
		"Emptyline":
			return "\n"
		"Variable":
			var out = "var"
			out += " " + element.name
			if element.type != "Variant":
				out += ": " + element.type
			out += " = "
			out += eval_call(element.value)
			return out + "\n"
		"Constant":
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
