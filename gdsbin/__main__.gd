class_name __Main__
## GDScript Transpiler Script
##
## Wrapper script using transpiler for converting any GDScript code to Python
## (including the transpiler script)
## using search-and-replace syntax
##
##

## Runs once when executed, prints different output to console depending on argument
func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	var __init__ = preload("__init__.gd").new()
	var args: Array = OS.get_cmdline_args()
	var files: Array = []
	var flags_l: Array = []
	var flags_u: Array = []
	var start_i: int = 0
	if len(args) > 1 and args[0] == "-s" and args[1].ends_with(".gd"):
		start_i = 2
	for i in range(start_i, len(args)):
		if args[i].begins_with("--"):
			var arg: String = args[i].right(-2)
			flags_l.append(arg)
			continue
		if args[i].begins_with("-"):
			var arg: String = args[i].right(-1)
			flags_u.append(arg)
			continue
		if not args[i].ends_with(".py"):
			files.append(args[i])
		continue
	for flag in flags_u:
		if flag == "V":
			version_info()
			return
		if flag == "B":
			run_benchmark()
			return
		print("Unknown argument: -" + flag)
		help()
		return
	for flag in flags_l:
		if flag == "test=vector2":
			run_vector2()
			return
		if flag == "test=parser":
			run_parser()
			return
		if flag == "format":
			const format: bool = true
			const comp: bool = false
			var arg = files[0]
			var formatter: String = "ruff"
			if "ruff" in flags_l:
				formatter = "ruff"
			elif "black" in flags_l:
				formatter = "black"
			start(arg, formatter, format, comp, __init__.package_name)
			const ESCAPE: String = ''
			printraw(ESCAPE + "[2K\r")
			return
		if flag == "tok":
			var arg = files[0]
			start_tok(arg, __init__.package_name)
			print("")
			return
		if flag == "compile":
			const format: bool = true
			const comp: bool = true
			var arg = files[0]
			var formatter: String = "ruff"
			if "ruff" in flags_l:
				formatter = "ruff"
			elif "black" in flags_l:
				formatter = "black"
			start(arg, formatter, format, comp, __init__.package_name)
			const ESCAPE: String = ''
			printraw(ESCAPE + "[2K\r")
			return
		if flag == "setup":
			setup(__init__.setuptools_min_ver, __init__.package_name, __init__.author, __init__.author_email, __init__.project_url, __init__.download_url, __init__.documentation_url, __init__.source_url, __init__.tracker_url, __init__.description, __init__.proj_license)
			return
		print("Unknown argument: --" + flag)
		help()
		return
	help()
	return

## Function for compiling python script (by path)
func compile(arg: String) -> void:
	var path_end: String = arg.split("=")[1]
	var args = path_end.split(".")
	var c: int = args.size()
	var pathstr: String = ""
	for path_str in args:
		c -= 1
		if c != 0:
			pathstr += path_str + "."
	var nopt: Array = []
	nopt.append(pathstr + "py")
	nopt.append("--onefile")
	nopt.append("--no-progressbar")
	nopt.append("--show-scons")
	nopt.append("--quiet")
	nopt.append("--remove-output")
	nopt.append("--lto=yes")
	nopt.append("--deployment")
	nopt.append("--static-libpython=auto")
	nopt.append("--clang")
	nopt.append("--assume-yes-for-downloads")
	print()
	print("Compiling " + pathstr + "py...")
	print("Info: Running " + "'" + " ".join(nopt) + "'")
	var application = Application.new()
	application.execute_pipe("python", ['-c',nopttoarg(nopt)])

func nopttoarg(nopt: Array) -> String:
	var opts: Array = []
	opts.append("import nuitka.__main__")
	opts.append("import sys")
	var args: String = "sys.argv=[sys.executable,"
	for opt in nopt:
		args += "'%s'," % opt
	args += "]"
	opts.append(args)
	# AttributeError: module '__main__' has no attribute '__file__'. Did you mean: '__name__'?
	opts.append("sys.modules['__main__'].__file__=sys.modules['__main__'].__name__")
	opts.append("nuitka.__main__.main()")
	var out: String = ";".join(opts)
	return out
	
## Tokenize script (by path)
func start_tok(arg: String, _package_name: String) -> void:
	var path: String = "res://" + arg
	var transpiler = Transpiler.new()
	var content: String = transpiler.read(path)
	var lexer = Lexer.new()
	var tokens: Array = lexer.tokenize(content)
	var unit: Array = []
	var ast = Ast.new()
	for token in tokens:
		unit.append(ast.to_output(token))
		print(lexer.to_output(token))
	print("")
	var root = Root.new()
	var ast_res = ast.parse_statements(0, unit.size(), root, unit)
	var parsertree = Parsertree.new()
	var e = parsertree.printtree(ast_res, 0)
	var string_res = parsertree.printrec(e, "")
	print(string_res)
	string_res = parsertree.printpt(ast_res, 0)
	print(string_res)

## Function for saving setup.py
func setup(setuptools_min_ver: int, package_name: String, author: String, author_email: String, project_url: String, download_url: String, documentation_url: String, source_url: String, tracker_url: String, description: String, proj_license: String) -> void:
	var transpiler = Transpiler.new()
	const pyproject_path: String = "res://" + "pyproject" + "." + "toml"
	transpiler.generate_pyproject(pyproject_path, setuptools_min_ver)
	const setup_path = "res://" + "setup" + "." + "py"
	transpiler.generate_setup(setup_path, package_name, author, author_email, project_url, download_url, documentation_url, source_url, tracker_url, description, proj_license)


## Function for transpiling script (by path)
func start(arg: String, formatter: String, stage2: bool, stage3: bool, package_name: String) -> Array:
	var path: String = "res://" + arg
	var args = arg.split(".")
	var c: int = args.size()
	var pathstr: String = ""
	for path_str in args:
		c -= 1
		if c != 0:
			pathstr += path_str + "."
	if pathstr.contains("/.."):
		var paths: Array = pathstr.split("/")
		pathstr = ""
		var index: int = 0
		for path_arg in paths:
			if path_arg == ".." and index > 0:
				var path_size: int = pathstr.length()
				var previous: String = paths[index-1]
				var previous_size: int = previous.length()
				# remove "/"
				pathstr = pathstr.left(path_size-1)
				path_size = pathstr.length()
				# remove previous path
				pathstr = pathstr.left(path_size-previous_size)
			else:
				pathstr += path_arg
				pathstr += "/"
			index += 1
		pathstr = pathstr.left(pathstr.length()-1)
	if stage2:
		const ESCAPE: String = ''
		printraw(ESCAPE + "[2K\r" + "Transpiling " + pathstr + "gd...")
	var path2: String = "res://" + pathstr + "py"
	var transpiler = Transpiler.new()
	transpiler.set_def([])
	var content: String = transpiler.read(path)
	var out: String = transpiler.transpile(content, package_name)
	if transpiler.defs.verbose:
		print(out)
	transpiler.save(path2, out)
	var deps : Array = []
	for dep in transpiler.props.gds_deps:
		deps.append(dep)
	transpiler.props.gds_deps.clear()
	if stage2:
		var application = Application.new()
		if formatter == "ruff":
			application.execute('ruff',['format',pathstr+"py"])
		elif formatter == "black":
			application.execute('black',[pathstr+"py"])
	for dep in deps:
		if dep != deps[0]:
			var path_arr : Array = pathstr.split("/")
			var size : int = path_arr.size()
			path_arr[size-1] = dep.to_lower() + "."
			var result_str = ""
			for string in path_arr:
				result_str += string
				result_str += "/"
			result_str = result_str.left(result_str.length()-1)
			result_str += "gd"
			const comp = false
			transpiler.set_def(start(result_str, formatter, stage2, comp, package_name))
	if stage3:
		compile(arg)
	return transpiler.get_def()


## Prints Python and Godot Engine version information to console
func version_info() -> void:
	var info: Dictionary = Engine.get_version_info()
	var major: int = info.get("major")
	var minor: int = info.get("minor")
	var patch: int = info.get("patch")
	var status: String = info.get("status")
	var build: String = info.get("build")
	var id: String = info.get("hash")
	var version = Version.new()
	const ESCAPE: String = ''
	const COLOR_RESET: String = "[0m"
	const CYAN: String = "[0;36m";
	const WHITE_BOLD: String = "[1;37m";
	print(CYAN + "GDScript Transpiler " + version.__version__ + ESCAPE + COLOR_RESET + "\n")
	var GDV: String = str(major) + "." + str(minor) + "." + str(patch)
	print(WHITE_BOLD + "Compatible with Godot" + ESCAPE + COLOR_RESET)
	print(GDV + "." + status + "." + build + "." + id.left(9))
	var out: Array = []
	var application = Application.new()
	print(WHITE_BOLD + "Python" + ESCAPE + COLOR_RESET)
	out = application.execute("python", ['-c','import sys;print(sys.version)'])
	if (out[0].split("\n")[0] != ""):
		print(out[0].split("\n")[0])
	else:
		print("[not installed]")
	print(WHITE_BOLD + "Nuitka" + ESCAPE + COLOR_RESET)
	out = application.execute("python", ['-c',"from nuitka import Version;print(Version.getNuitkaVersion())"])
	if (out[0].split("\n")[0] != ""):
		print(out[0].split("\n")[0])
	else:
		print("[not installed]")
	print(WHITE_BOLD + "Ruff" + ESCAPE + COLOR_RESET)
	out = application.execute('ruff',['version'])
	var resout = out[0].split("\n")[0].split(" ")
	var resout_s = resout.size()
	if resout_s > 1:
		print(out[0].split("\n")[0].split(" ")[1])
	else:
		print("[not installed]")
	print(WHITE_BOLD + "Zig" + ESCAPE + COLOR_RESET)
	out = application.execute('zig',['version'])
	if (out[0].split("\n")[0] != ""):
		print(out[0].split("\n")[0])
	else:
		print("[not installed]")

## Help function which prints all possible commands
func help() -> void:
	const VER_DESC: String = "show program's version number and exit"
	const FMT_DESC: String = "transpile and format GDScript files recursively"
	const COMP_DESC: String = "compile GDScript file to binary using Clang/Nuitka"
	const TOK_DESC: String = "experimental option to tokenize GDScript file"
	const SETUP_DESC: String = "generate a setup.py and pyproject.toml file to install Python project"
	const VEC2_DESC: String = "testing Vector2 implementation"
	const PARSER_DESC: String = "running GDScript tests (not working yet)"
	const BENCH_DESC: String = "running benchmark to compare performance"
	const ESCAPE: String = ''
	const COLOR_RESET: String = "[0m"
	const GREEN: String = "[0;32m";
	const CYAN: String = "[0;36m";
	print("Usage: " + CYAN + "gds" + ESCAPE + COLOR_RESET + " [ " + GREEN + "options" + ESCAPE + COLOR_RESET + " ]" + "\n")
	print("Options:")
	print("  " + GREEN + "-V" + ESCAPE + COLOR_RESET + "                                " + VER_DESC)
	print("  " + GREEN + "--format" + ESCAPE + COLOR_RESET + " " + CYAN + "../path/to/file.gd" + ESCAPE + COLOR_RESET + "       " + FMT_DESC)
	print("  " + GREEN + "--compile" + ESCAPE + COLOR_RESET + " " + CYAN + "../path/to/file.gd" + ESCAPE + COLOR_RESET + "      " + COMP_DESC)
	print("  " + GREEN + "--tok" + ESCAPE + COLOR_RESET + " " + CYAN + "../path/to/file.gd" + ESCAPE + COLOR_RESET + "          " + TOK_DESC)
	print("  " + GREEN + "--setup" + ESCAPE + COLOR_RESET + " " + CYAN + "../path/setup.py" + ESCAPE + COLOR_RESET + "          " + SETUP_DESC)
	print("  " + GREEN + "--test" + ESCAPE + COLOR_RESET + " " + CYAN + "vector2" + ESCAPE + COLOR_RESET + "                    " + VEC2_DESC)
	print("  " + GREEN + "--test" + ESCAPE + COLOR_RESET + " " + CYAN + "parser" + ESCAPE + COLOR_RESET + "                     " + PARSER_DESC)
	print("  " + GREEN + "-B" + ESCAPE + COLOR_RESET + "                                " + BENCH_DESC)

## Testing benchmark
func run_benchmark() -> void:
	var gdsbin: Dictionary = {"test": {}}
	gdsbin.test.benchmark = Benchmark.new()
	gdsbin.test.benchmark.run()

## GDScript parser tests
func run_parser() -> void:
	var gdsbin: Dictionary = {"test": {}}
	gdsbin.test.arrays_dictionaries_nested_const = Arrays_dictionaries_nested_const.new()
	gdsbin.test.arrays_dictionaries_nested_const.test()
	gdsbin.test.concatenation = Concatenation.new()
	gdsbin.test.concatenation.test()
	gdsbin.test.function_default_parameter_type_inference = Function_default_parameter_type_inference.new()
	gdsbin.test.function_default_parameter_type_inference.test()
	gdsbin.test.matches = Matches.new()
	gdsbin.test.matches.test()
	gdsbin.test.match_bind_unused = Match_bind_unused.new()
	gdsbin.test.match_bind_unused.test()
	gdsbin.test.match_multiple_patterns_with_array = Match_multiple_patterns_with_array.new()
	gdsbin.test.match_multiple_patterns_with_array.test()
	gdsbin.test.multiline_arrays = Multiline_arrays.new()
	gdsbin.test.multiline_arrays.test()
	gdsbin.test.nested_arithmetic = Nested_arithmetic.new()
	gdsbin.test.nested_arithmetic.test()
	gdsbin.test.nested_array = Nested_array.new()
	gdsbin.test.nested_array.test()
	gdsbin.test.nested_function_calls = Nested_function_calls.new()
	gdsbin.test.nested_function_calls.test()
	gdsbin.test.nested_parentheses = Nested_parentheses.new()
	gdsbin.test.nested_parentheses.test()
	gdsbin.test.operator_assign = Operator_assign.new()
	gdsbin.test.operator_assign.test()
	gdsbin.test.semicolon_as_terminator = Semicolon_as_terminator.new()
	gdsbin.test.semicolon_as_terminator.test()
	gdsbin.test.str_preserves_case = Str_preserves_case.new()
	gdsbin.test.str_preserves_case.test()
	gdsbin.test.trailing_comma_in_function_args = Trailing_comma_in_function_args.new()
	gdsbin.test.trailing_comma_in_function_args.test()
	gdsbin.test.typed_arrays = Typed_arrays.new()
	gdsbin.test.typed_arrays.test()
	gdsbin.test.whiles = Whiles.new()
	gdsbin.test.whiles.test()

## Testing Vector2 implementation
func run_vector2() -> void:
	var vector2 = VECTOR2.new()
	vector2.x = 3
	vector2.y = 5
	print("x -> " + str(vector2.x))
	print("y -> " + str(vector2.y))
	print("angle() -> " + str(vector2.angle(vector2)))
	var vector2_res = vector2.from_angle(30)
	print("from_angle(30) -> " + "(" + str(vector2_res.x) + ", " + str(vector2_res.y) + ")")
	print("vec_length() -> " + str(vector2.vec_length(vector2)))
	print("length_squared() -> " + str(vector2.length_squared(vector2)))
	var vector2_res2 = vector2.normalized(vector2)
	print("normalized() -> " + "(" + str(vector2_res2.x) + ", " + str(vector2_res2.y) + ")")
	print("is_normalized() -> " + str(vector2_res2.is_normalized(vector2)))
	print("distance_to() -> " + str(vector2.distance_to(vector2, vector2)))
	print("distance_squared_to() -> " + str(vector2.distance_squared_to(vector2, vector2)))
	print("angle_to() -> " + str(vector2.angle_to(vector2, vector2)))
	print("angle_to_point() -> " + str(vector2.angle_to_point(vector2, vector2)))
	print("dot() -> " + str(vector2.dot(vector2, vector2)))
	print("cross() -> " + str(vector2.cross(vector2, vector2)))
	var vec_rot = vector2.rotated(vector2, 1)
	print("rotated() -> " + "(" + str(vec_rot.x) + ", " + str(vec_rot.y) + ")")
	var vec_proj = vector2.project(vector2, vector2)
	print("project() -> " + "(" + str(vec_proj.x) + ", " + str(vec_proj.y) + ")")
	var vec_lim = vector2.limit_length(vector2, 2, vector2)
	print("limit_length() -> " + "(" + str(vec_lim.x) + ", " + str(vec_lim.y) + ")")
