# youtubedl-android ships no rules of its own.
-keep class com.yausername.** { *; }

# commons-compress creates the zip extra fields by reflection while Python and
# FFmpeg are unpacked.
-keep class org.apache.commons.compress.archivers.zip.** { *; }

# The yt-dlp updater reads the GitHub release with Jackson.
-keep class com.fasterxml.jackson.** { *; }
-keepattributes *Annotation*,Signature,InnerClasses
-dontwarn com.fasterxml.jackson.databind.ext.**
-dontwarn org.apache.commons.compress.**
