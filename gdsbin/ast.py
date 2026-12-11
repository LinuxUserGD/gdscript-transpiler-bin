class_name = "Ast"


def to_output(token):
    Tc_rev = [
        "NEWLINE",
        "INDENT",
        "DEDENT",
        "EOF",
        "IDENT",
        "KEYWORD",
        "NUMBER",
        "STRING",
        "FSTRING",
        "ANNOTATION",
        "NODEPATH",
        "COMMENT",
        "OP",
    ]
    return [
        Tc_rev[token["tc_type"]],
        token["tc_value"],
        str(token["tc_line"]),
        str(token["tc_col"]),
    ]


def parse_statements(startunit, endunit, root, unit):
    i = startunit
    while i < endunit:
        input1 = unit[i]
        if input1[0] == "KEYWORD" and input1[1] == "class_name":
            i += parse_class_name(root, unit, i)
        elif input1[0] == "KEYWORD" and input1[1] == "extends":
            i += parse_extend(root, unit, i)
        elif input1[0] == "KEYWORD" and input1[1] == "var":
            i += parse_variable(root, unit, i)
        elif input1[0] == "KEYWORD" and input1[1] == "const":
            i += parse_constant(root, unit, i)
        elif input1[0] == "COMMENT":
            i += parse_comment(root, input1[1])
        elif input1[0] == "NEWLINE":
            i += parse_newline(root)
        i += 1
    return root


def parse_variable(root, unit, i):
    import gdsbin.variable

    variable = type(gdsbin.variable)(gdsbin.variable.__name__, gdsbin.variable.__doc__)
    variable.__dict__.update(gdsbin.variable.__dict__)
    input2 = unit[i + 1]
    variable.name = input2[1]

    input3 = unit[i + 2]
    shift = 0
    if input3[0] == "OP" and input3[1] == ":":
        shift = 2
        input4 = unit[i + 3]
        variable.type = input4[1]
    length = len(unit)
    arr = []
    for r in range(i + 3 + shift, length):
        if unit[r][0] == "NEWLINE":
            break
        else:
            arr.append(unit[r])
    import gdsbin.expressions

    expressions = type(gdsbin.expressions)(
        gdsbin.expressions.__name__, gdsbin.expressions.__doc__
    )
    expressions.__dict__.update(gdsbin.expressions.__dict__)
    for u in arr:
        res = eval_expression([u])
        expressions.elem.append(res)
    size = len(arr)
    expressions.elem = optimize_expr(expressions.elem)
    variable.value = expressions
    root.elem.append(variable)
    return 3 + size + shift


def parse_constant(root, unit, i):
    import gdsbin.constant

    constant = type(gdsbin.constant)(gdsbin.constant.__name__, gdsbin.constant.__doc__)
    constant.__dict__.update(gdsbin.constant.__dict__)
    input2 = unit[i + 1]
    constant.name = input2[1]

    input3 = unit[i + 2]
    shift = 0
    if input3[0] == "OP" and input3[1] == ":":
        shift = 2
        input4 = unit[i + 3]
        constant.type = input4[1]
    length = len(unit)
    arr = []
    for r in range(i + 3 + shift, length):
        if unit[r][0] == "NEWLINE":
            break
        else:
            arr.append(unit[r])
    import gdsbin.expressions

    expressions = type(gdsbin.expressions)(
        gdsbin.expressions.__name__, gdsbin.expressions.__doc__
    )
    expressions.__dict__.update(gdsbin.expressions.__dict__)
    for u in arr:
        res = eval_expression([u])
        expressions.elem.append(res)
    size = len(arr)
    expressions.elem = optimize_expr(expressions.elem)
    constant.value = expressions
    root.elem.append(constant)
    return 3 + size + shift


def optimize_expr(unit):
    i = 0
    arr = []
    for u in unit:
        if u.get_script().get_global_name() == "Lparen":
            i += 1
            arr.append(i)
        elif u.get_script().get_global_name() == "Rparen":
            arr.append(-i)
            i -= 1
        else:
            arr.append(0)

    arr2 = []
    j = -1
    for ch in arr:
        if ch == 1:
            j += 1
        if j >= len(arr2):
            arr2.append([ch])
        else:
            if j == -1:
                j = 0
                arr2.append([ch])
            else:
                arr2[j].append(ch)
        if ch == -1:
            j += 1

    unit2 = []

    start = 0
    for cur_arr in arr2:
        size = len(cur_arr)
        arr3 = cut_expr(unit, start, start + size - 1)
        if arr3[0].get_script().get_global_name() == "Lparen":
            import gdsbin.expressions

            expressions = type(gdsbin.expressions)(
                gdsbin.expressions.__name__, gdsbin.expressions.__doc__
            )
            expressions.__dict__.update(gdsbin.expressions.__dict__)
            expressions.elem = cut_expr(arr3, 1, len(arr3) - 2)
            expressions.elem = optimize_expr(expressions.elem)
            import gdsbin.paren

            paren = type(gdsbin.paren)(gdsbin.paren.__name__, gdsbin.paren.__doc__)
            paren.__dict__.update(gdsbin.paren.__dict__)
            paren.child = expressions
            unit2.append(paren)
        else:
            for elem in arr3:
                unit2.append(elem)
        start += len(cur_arr)
    return unit2


def cut_expr(unit, start, end):
    arr = []
    for i in range(start, end + 1):
        arr.append(unit[i])
    return arr


def eval_expression(unit):
    length = len(unit)
    if length == 1:
        input = unit[0]
        if input[0] == "STRING":
            import gdsbin.stringexpr

            stringexpr = type(gdsbin.stringexpr)(
                gdsbin.stringexpr.__name__, gdsbin.stringexpr.__doc__
            )
            stringexpr.__dict__.update(gdsbin.stringexpr.__dict__)
            stringexpr.value = input[1]
            return stringexpr
        elif input[0] == "NUMBER":
            import gdsbin.numberexpr

            numberexpr = type(gdsbin.numberexpr)(
                gdsbin.numberexpr.__name__, gdsbin.numberexpr.__doc__
            )
            numberexpr.__dict__.update(gdsbin.numberexpr.__dict__)
            numberexpr.value = input[1]
            return numberexpr
        elif input[0] == "KEYWORD":
            if input[1] == "true":
                import gdsbin.trueval

                trueval = type(gdsbin.trueval)(
                    gdsbin.trueval.__name__, gdsbin.trueval.__doc__
                )
                trueval.__dict__.update(gdsbin.trueval.__dict__)
                return trueval
            elif input[1] == "false":
                import gdsbin.falseval

                falseval = type(gdsbin.falseval)(
                    gdsbin.falseval.__name__, gdsbin.falseval.__doc__
                )
                falseval.__dict__.update(gdsbin.falseval.__dict__)
                return falseval
            elif input[1] == "null":
                import gdsbin.nothingval

                nothingval = type(gdsbin.nothingval)(
                    gdsbin.nothingval.__name__, gdsbin.nothingval.__doc__
                )
                nothingval.__dict__.update(gdsbin.nothingval.__dict__)
                return nothingval
            elif input[1] == "not":
                import gdsbin.notval

                notval = type(gdsbin.notval)(
                    gdsbin.notval.__name__, gdsbin.notval.__doc__
                )
                notval.__dict__.update(gdsbin.notval.__dict__)
                return notval
            elif input[1] == "and":
                import gdsbin.andval

                andval = type(gdsbin.andval)(
                    gdsbin.andval.__name__, gdsbin.andval.__doc__
                )
                andval.__dict__.update(gdsbin.andval.__dict__)
                return andval
            elif input[1] == "or":
                import gdsbin.orval

                orval = type(gdsbin.orval)(gdsbin.orval.__name__, gdsbin.orval.__doc__)
                orval.__dict__.update(gdsbin.orval.__dict__)
                return orval
        elif input[0] == "IDENT":
            import gdsbin.ident

            ident = type(gdsbin.ident)(gdsbin.ident.__name__, gdsbin.ident.__doc__)
            ident.__dict__.update(gdsbin.ident.__dict__)
            ident.value = input[1]
            return ident
        elif input[0] == "OP":
            if input[1] == "[":
                import gdsbin.lbracket

                lbracket = type(gdsbin.lbracket)(
                    gdsbin.lbracket.__name__, gdsbin.lbracket.__doc__
                )
                lbracket.__dict__.update(gdsbin.lbracket.__dict__)
                return lbracket
            elif input[1] == "]":
                import gdsbin.rbracket

                rbracket = type(gdsbin.rbracket)(
                    gdsbin.rbracket.__name__, gdsbin.rbracket.__doc__
                )
                rbracket.__dict__.update(gdsbin.rbracket.__dict__)
                return rbracket
            elif input[1] == "{":
                import gdsbin.lcurlybrace

                lcurlybrace = type(gdsbin.lcurlybrace)(
                    gdsbin.lcurlybrace.__name__, gdsbin.lcurlybrace.__doc__
                )
                lcurlybrace.__dict__.update(gdsbin.lcurlybrace.__dict__)
                return lcurlybrace
            elif input[1] == "}":
                import gdsbin.rcurlybrace

                rcurlybrace = type(gdsbin.rcurlybrace)(
                    gdsbin.rcurlybrace.__name__, gdsbin.rcurlybrace.__doc__
                )
                rcurlybrace.__dict__.update(gdsbin.rcurlybrace.__dict__)
                return rcurlybrace
            elif input[1] == "(":
                import gdsbin.lparen

                lparen = type(gdsbin.lparen)(
                    gdsbin.lparen.__name__, gdsbin.lparen.__doc__
                )
                lparen.__dict__.update(gdsbin.lparen.__dict__)
                return lparen
            elif input[1] == ")":
                import gdsbin.rparen

                rparen = type(gdsbin.rparen)(
                    gdsbin.rparen.__name__, gdsbin.rparen.__doc__
                )
                rparen.__dict__.update(gdsbin.rparen.__dict__)
                return rparen
            elif input[1] == ",":
                import gdsbin.comma

                comma = type(gdsbin.comma)(gdsbin.comma.__name__, gdsbin.comma.__doc__)
                comma.__dict__.update(gdsbin.comma.__dict__)
                return comma
            elif input[1] == "+":
                import gdsbin.plus

                plus = type(gdsbin.plus)(gdsbin.plus.__name__, gdsbin.plus.__doc__)
                plus.__dict__.update(gdsbin.plus.__dict__)
                return plus
            elif input[1] == "-":
                import gdsbin.minus

                minus = type(gdsbin.minus)(gdsbin.minus.__name__, gdsbin.minus.__doc__)
                minus.__dict__.update(gdsbin.minus.__dict__)
                return minus
            elif input[1] == "*":
                import gdsbin.mul

                mul = type(gdsbin.mul)(gdsbin.mul.__name__, gdsbin.mul.__doc__)
                mul.__dict__.update(gdsbin.mul.__dict__)
                return mul
            elif input[1] == "/":
                import gdsbin.div

                div = type(gdsbin.div)(gdsbin.div.__name__, gdsbin.div.__doc__)
                div.__dict__.update(gdsbin.div.__dict__)
                return div
            elif input[1] == ":":
                import gdsbin.colon

                colon = type(gdsbin.colon)(gdsbin.colon.__name__, gdsbin.colon.__doc__)
                colon.__dict__.update(gdsbin.colon.__dict__)
                return colon
            elif input[1] == "&&":
                import gdsbin.and2val

                and2val = type(gdsbin.and2val)(
                    gdsbin.and2val.__name__, gdsbin.and2val.__doc__
                )
                and2val.__dict__.update(gdsbin.and2val.__dict__)
                return and2val
            elif input[1] == "||":
                import gdsbin.or2val

                or2val = type(gdsbin.or2val)(
                    gdsbin.or2val.__name__, gdsbin.or2val.__doc__
                )
                or2val.__dict__.update(gdsbin.or2val.__dict__)
                return or2val
            else:
                import gdsbin.operation

                operation = type(gdsbin.operation)(
                    gdsbin.operation.__name__, gdsbin.operation.__doc__
                )
                operation.__dict__.update(gdsbin.operation.__dict__)
                operation.value = input[1]
                return operation


def parse_class_name(root, unit, i):
    import gdsbin.classname

    classname = type(gdsbin.classname)(
        gdsbin.classname.__name__, gdsbin.classname.__doc__
    )
    classname.__dict__.update(gdsbin.classname.__dict__)
    input2 = unit[i + 1]
    classname.value = input2[1]
    root.elem.append(classname)
    return 2


def parse_extend(root, unit, i):
    import gdsbin.inherits

    inherits = type(gdsbin.inherits)(gdsbin.inherits.__name__, gdsbin.inherits.__doc__)
    inherits.__dict__.update(gdsbin.inherits.__dict__)
    input2 = unit[i + 1]
    inherits.value = input2[1]
    root.elem.append(inherits)
    return 2


def parse_comment(root, input):
    import gdsbin.comment

    comment = type(gdsbin.comment)(gdsbin.comment.__name__, gdsbin.comment.__doc__)
    comment.__dict__.update(gdsbin.comment.__dict__)
    comment.value = input
    root.elem.append(comment)
    return 1


def parse_newline(root):
    import gdsbin.emptyline

    emptyline = type(gdsbin.emptyline)(
        gdsbin.emptyline.__name__, gdsbin.emptyline.__doc__
    )
    emptyline.__dict__.update(gdsbin.emptyline.__dict__)
    root.elem.append(emptyline)
    return 0


def get_script():
    class Script:
        def get_global_name():
            return class_name

    return Script
