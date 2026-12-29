package utils.system;

import lime.system.System;
import utils.system.Ansi;

/**
 * Class for functions that talk to a lower level than haxe, such as message boxes, and more.
 * Some functions might not have effect on some platforms.
 */
class NativeUtil {
	/**
	 * Allocates a new console. The console will automatically be opened
	 */
	public static function allocConsole():Void {
		#if windows
		PlatformUtil.allocConsole();
		PlatformUtil.clearScreen();
		#end
	}

	/**
	 * Forces the window header to redraw, causes a small visual jitter so use it sparingly.
	 */
	public static function redrawWindowHeader():Void {
		#if windows
		FlxG.stage.window.borderless = true;
		FlxG.stage.window.borderless = false;
		#end
	}

	/**
	 * Can be used to check if your using a specific version of an OS (or if your using a certain OS).
	 */
	public static function hasVersion(ver:String):Bool
		return System.platformLabel.toLowerCase().indexOf(ver.toLowerCase()) != -1;

	/**
	 * Sets the console foreground and background colors using ANSI escape codes.
	 *
	 * - On Windows (non-hl targets), colors are applied using `PlatformUtil`.
	 * - On other `sys` targets, ANSI escape sequences are written directly to stdout.
	 * - If `Main.noTerminalColor` is enabled, no color changes will be applied.
	 *
	 * Passing `NONE` will:
	 * - Reset to default behavior on non-Windows platforms.
	 * - Use LIGHTGRAY (foreground) and BLACK (background) as defaults on Windows.
	 *
	 * @param foregroundColor The desired text (foreground) color.
	 * @param backgroundColor Optional background color.
	 */
	public static function setAnsiColors(foregroundColor:AnsiColor = NONE, ?backgroundColor:AnsiColor = NONE):Void {
		if (Main.noTerminalColor) return;

		#if sys
		Sys.print("\x1b[0m");
		if (foregroundColor != NONE) Sys.print("\x1b[" + Std.int(Ansi.colorToANSI(foregroundColor)) + "m");
		if (backgroundColor != NONE) Sys.print("\x1b[" + Std.int(Ansi.colorToANSI(backgroundColor) + 10) + "m");
		#end
	}
}