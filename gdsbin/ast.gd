class_name Ast

## GDScript Transpiler Properties Class
##
## Properties for Transpiler
##
## Method to process input string and list of tokens

func to_output(token: Dictionary) -> Array:
	const Tc_rev: Array = ["NEWLINE", "INDENT", "DEDENT", "EOF", "IDENT", "KEYWORD", "NUMBER", "STRING", "FSTRING", "ANNOTATION", "NODEPATH", "COMMENT", "OP"]
	return [Tc_rev[token["tc_type"]], token["tc_value"], str(token["tc_line"]), str(token["tc_col"])]

func parse_statements(startunit: int, endunit: int, root, unit: Array):
	var i = startunit
	while (i<endunit):
		var input1 = unit[i]
		if input1[0] == "KEYWORD" and input1[1] == "class_name":
			i+=parse_class_name(root, unit, i)
		elif input1[0] == "KEYWORD" and input1[1] == "extends":
			i+=parse_extend(root, unit, i)
		elif input1[0] == "KEYWORD" and input1[1] == "var":
			i+=parse_variable(root, unit, i)
		elif input1[0] == "KEYWORD" and input1[1] == "const":
			i+=parse_constant(root, unit, i)
		elif input1[0] == "COMMENT":
			i+=parse_comment(root, input1[1])
		elif input1[0] == "NEWLINE":
			i+=parse_newline(root)
		i+=1
	return root

func parse_variable(root, unit, i):
	var variable = Variable.new()
	var input2 = unit[i+1]
	variable.name = input2[1]
	
	var input3 = unit[i+2]
	var shift: int = 0
	if input3[0] == "OP" and input3[1] == ":":
		shift = 2
		var input4 = unit[i+3]
		variable.type = input4[1]
	var length = unit.size()
	var arr: Array = []
	for r in range(i+3+shift, length):
		if unit[r][0] == "NEWLINE":
			break
		else:
			arr.append(unit[r])
	var expressions = Expressions.new()
	for u in arr:
		var res = eval_expression([u])
		expressions.elem.append(res)
	var size = arr.size()
	variable.value = expressions
	root.elem.append(variable)
	return 3+size+shift

func parse_constant(root, unit, i):
	var constant = Constant.new()
	var input2 = unit[i+1]
	constant.name = input2[1]
	
	var input3 = unit[i+2]
	var shift: int = 0
	if input3[0] == "OP" and input3[1] == ":":
		shift = 2
		var input4 = unit[i+3]
		constant.type = input4[1]
	var length = unit.size()
	var arr: Array = []
	for r in range(i+3+shift, length):
		if unit[r][0] == "NEWLINE":
			break
		else:
			arr.append(unit[r])
	var expressions = Expressions.new()
	for u in arr:
		var res = eval_expression([u])
		expressions.elem.append(res)
	var size = arr.size()
	constant.value = expressions
	root.elem.append(constant)
	return 3+size+shift

func eval_expression(unit):
	var length = unit.size()
	if length == 1:
		var input = unit[0]
		if input[0] == "STRING":
			var stringexpr = Stringexpr.new()
			stringexpr.value = input[1]
			return stringexpr
		elif input[0] == "NUMBER":
			var numberexpr = Numberexpr.new()
			numberexpr.value = input[1]
			return numberexpr
		elif input[0] == "KEYWORD":
			if input[1] == "true":
				var trueval = Trueval.new()
				return trueval 
			elif input[1] == "false":
				var falseval = Falseval.new()
				return falseval
			elif input[1] == "null":
				var nothingval = Nothingval.new()
				return nothingval
		elif input[0] == "IDENT":
			var ident = Ident.new()
			ident.value = input[1]
			return ident
		elif input[0] == "OP":
			if input[1] == "[":
				var lbracket = Lbracket.new()
				return lbracket
			elif input[1] == "]":
				var rbracket = Rbracket.new()
				return rbracket
			elif input[1] == "{":
				var lcurlybrace = Lcurlybrace.new()
				return lcurlybrace
			elif input[1] == "}":
				var rcurlybrace = Rcurlybrace.new()
				return rcurlybrace
			elif input[1] == "(":
				var lparen = Lparen.new()
				return lparen
			elif input[1] == ")":
				var rparen = Rparen.new()
				return rparen
			elif input[1] == ",":
				var comma = Comma.new()
				return comma
			elif input[1] == "+":
				var plus = Plus.new()
				return plus
			elif input[1] == "-":
				var minus = Minus.new()
				return minus
			elif input[1] == "*":
				var mul = Mul.new()
				return mul
			elif input[1] == "/":
				var div = Div.new()
				return div
			elif input[1] == ":":
				var colon = Colon.new()
				return colon
			else:
				var operation = Operation.new()
				operation.value = input[1]
				return operation


func parse_class_name(root, unit, i):
	var classname = Classname.new()
	var input2 = unit[i+1]
	classname.value = input2[1]
	root.elem.append(classname)
	return 2

func parse_extend(root, unit, i):
	var inherits = Inherits.new()
	var input2 = unit[i+1]
	inherits.value = input2[1]
	root.elem.append(inherits)
	return 2

func parse_comment(root, input):
	var comment = Comment.new()
	comment.value = input
	root.elem.append(comment)
	return 1

func parse_newline(root):
	var emptyline = Emptyline.new()
	root.elem.append(emptyline)
	return 0
