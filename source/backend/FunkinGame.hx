package backend;

class FunkinGame extends flixel.FlxGame {
	public static function init():FunkinGame {
		var framerate:Int = Main.game.framerate; // How many frames per second the game should run at.

		return new FunkinGame(Main.game.width, Main.game.height, Main.game.initialState, framerate, framerate, Main.game.skipSplash);
	}

	public function new(gameWidth:Int = 0, gameHeight:Int = 0, ?initialState:flixel.util.typeLimit.NextState.InitialState, updateFramerate:Int = 60, drawFramerate:Int = 60, skipSplash:Bool = false, startFullscreen:Bool = false) {
		super(gameWidth, gameHeight, initialState, updateFramerate, drawFramerate, skipSplash, startFullscreen);
	}
}