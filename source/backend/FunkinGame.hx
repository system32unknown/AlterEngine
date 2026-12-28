package backend;

class FunkinGame extends flixel.FlxGame {
	public static function init():FunkinGame {
		var gameWidth:Int = Main.game.width; // Width of the game in pixels.
		var gameHeight:Int = Main.game.height; // Height of the game in pixels.
		var initialState:Class<flixel.FlxState> = Init; // The FlxState the game starts with.
		var skipSplash:Bool = true; // Whether to skip the flixel splash screen that appears in release mode.
		var framerate:Int = 60; // How many frames per second the game should run at.

		return new FunkinGame(gameWidth, gameHeight, initialState, framerate, framerate, skipSplash);
	}

	public function new(gameWidth:Int = 0, gameHeight:Int = 0, ?initialState:flixel.util.typeLimit.NextState.InitialState, updateFramerate:Int = 60, drawFramerate:Int = 60, skipSplash:Bool = false, startFullscreen:Bool = false) {
		super(gameWidth, gameHeight, initialState, updateFramerate, drawFramerate, skipSplash, startFullscreen);
	}
}