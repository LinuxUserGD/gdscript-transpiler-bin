class_name = "Constant"
name = ""
type = "Variant"
value = None


def get_script():
    class Script:
        def get_global_name():
            return class_name

    return Script
