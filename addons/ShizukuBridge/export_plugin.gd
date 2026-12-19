@tool
extends EditorPlugin

var _export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
    _export_plugin = AndroidExportPlugin.new()
    add_export_plugin(_export_plugin)

func _exit_tree() -> void:
    if _export_plugin != null:
        remove_export_plugin(_export_plugin)
        _export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
    func _supports_platform(platform: EditorExportPlatform) -> bool:
        return platform is EditorExportPlatformAndroid

    func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
        var aar_path := "res://addons/ShizukuBridge/bin/debug/ShizukuBridge-debug.aar" if debug else "res://addons/ShizukuBridge/bin/release/ShizukuBridge-release.aar"
        if FileAccess.file_exists(aar_path):
            return PackedStringArray([aar_path])
        return PackedStringArray()

    func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
        return PackedStringArray([
            "dev.rikka.shizuku:api:13.1.5",
            "dev.rikka.shizuku:provider:13.1.5"
        ])

    func _get_name() -> String:
        return "ShizukuBridge"
