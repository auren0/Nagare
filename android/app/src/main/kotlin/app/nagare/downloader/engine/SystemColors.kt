package app.nagare.downloader.engine

import android.content.Context
import android.os.Build

/**
 * Material You colors of the device. Android 14 exposes every role; 12 and 13
 * only give a "seed" for Dart to build a scheme from. Empty below Android 12.
 */
object SystemColors {
    fun read(context: Context, dark: Boolean): Map<String, Long> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return emptyMap()
        val suffix = if (dark) "dark" else "light"
        val names = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            ROLES.associateWith { "system_${it}_$suffix" }
        } else {
            mapOf("seed" to "system_accent1_500")
        }
        return names.mapNotNull { (role, name) ->
            val id = context.resources.getIdentifier(name, "color", "android")
            if (id == 0) null else role to (context.getColor(id).toLong() and 0xFFFFFFFFL)
        }.toMap()
    }

    private val ROLES = listOf(
        "primary", "on_primary", "primary_container", "on_primary_container",
        "secondary", "on_secondary", "secondary_container", "on_secondary_container",
        "tertiary", "on_tertiary", "tertiary_container", "on_tertiary_container",
        "surface", "on_surface", "on_surface_variant", "surface_container_lowest",
        "surface_container_low", "surface_container", "surface_container_high",
        "surface_container_highest", "outline", "outline_variant",
    )
}
