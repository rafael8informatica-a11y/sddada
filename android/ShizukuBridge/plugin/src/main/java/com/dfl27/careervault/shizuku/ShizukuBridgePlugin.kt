package com.dfl27.careervault.shizuku

import android.content.Intent
import android.content.pm.PackageManager
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import rikka.shizuku.Shizuku

/**
 * Ponte nativa real entre Godot e a API Shizuku.
 * Esta classe solicita a autorização e informa o resultado ao GDScript.
 * Ela ainda não executa cópia privilegiada de arquivos: isso exige um
 * UserService/AIDL separado, descrito no README.
 */
class ShizukuBridgePlugin(godot: Godot) : GodotPlugin(godot) {
    companion object {
        private const val REQUEST_CODE = 2701
        private const val SHIZUKU_PACKAGE = "moe.shizuku.privileged.api"
    }

    @Volatile
    private var lastPermissionResult: String = "NONE"

    private val permissionResultListener = Shizuku.OnRequestPermissionResultListener { code, result ->
        if (code == REQUEST_CODE) {
            lastPermissionResult = if (result == PackageManager.PERMISSION_GRANTED) "GRANTED" else "DENIED"
        }
    }

    init {
        Shizuku.addRequestPermissionResultListener(permissionResultListener)
    }

    override fun getPluginName(): String = "ShizukuBridge"

    @UsedByGodot
    fun getStatus(): String {
        return try {
            if (!Shizuku.pingBinder()) {
                "NOT_RUNNING"
            } else if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) {
                "GRANTED"
            } else {
                "NOT_GRANTED"
            }
        } catch (_: Throwable) {
            "NOT_RUNNING"
        }
    }

    /** Abre o diálogo oficial de autorização do Shizuku. */
    @UsedByGodot
    fun requestPermission(): Boolean {
        return try {
            if (!Shizuku.pingBinder()) {
                lastPermissionResult = "SERVICE_NOT_RUNNING"
                return false
            }
            if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) {
                lastPermissionResult = "GRANTED"
                return true
            }
            lastPermissionResult = "PENDING"
            Shizuku.requestPermission(REQUEST_CODE)
            true
        } catch (_: Throwable) {
            lastPermissionResult = "REQUEST_FAILED"
            false
        }
    }

    @UsedByGodot
    fun getLastPermissionResult(): String = lastPermissionResult

    @UsedByGodot
    fun openShizuku(): Boolean {
        return try {
            val launch: Intent = activity.packageManager.getLaunchIntentForPackage(SHIZUKU_PACKAGE)
                ?: return false
            activity.startActivity(launch)
            true
        } catch (_: Throwable) {
            false
        }
    }
}
