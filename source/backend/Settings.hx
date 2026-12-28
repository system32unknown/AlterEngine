package backend;

@:structInit
@:publicFields
class SaveVariables {
	// Note Offset And Combo Offsets
	var noteOffset:Int = 0;
	var comboOffset:Array<Array<Int>> = [[0, 0], [0, 0]];

	// Note Colors
	var arrowRGB:Array<Array<FlxColor>> = [
		[0xFFC24B99, 0xFFFFFFFF, 0xFF3C1F56],
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF1542B7],
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447],
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038]
	];
	var arrowRGBPixel:Array<Array<FlxColor>> = [
		[0xFFE276FF, 0xFFFFF9FF, 0xFF60008D],
		[0xFF3DCAFF, 0xFFF4FFFF, 0xFF003060],
		[0xFF71E300, 0xFFF6FFE6, 0xFF003100],
		[0xFFFF884E, 0xFFFFFAF5, 0xFF6C0000]
	];

	// Graphics
	var lowQuality:Bool = false;
	var antialiasing:Bool = true;
	var shaders:Bool = true;
	var noteShaders:Bool = true;
	var cacheOnGPU:Bool = false;
	var vsync:Bool = false;
	var framerate:Int = 60;

	// Visuals
	var noteSkin:String = 'Default';
	var splashSkin:String = 'Psych';
	var splashAlpha:Float = .6;
	var splashCount:Int = 2;
	var lightStrum:Bool = true;
	var holdAnim:Bool = false;
	var hideHud:Bool = false;
	var timeBarType:String = 'Name Time Position';
	var flashing:Bool = true;
	var iconBopType:String = 'Psych';
	var healthTypes:String = 'Psych';
	var smoothHealth:Bool = false;
	var healthBarAlpha:Float = 1;
	var camZooms:Bool = true;
	var showNPS:Bool = false;
	var ratingDisplay:String = 'Game';
	var pauseMusic:String = 'Tea Time';

	// Gameplay
	var downScroll:Bool = false;
	var middleScroll:Bool = false;
	var opponentStrums:Bool = true;
	var noteDiffTypes:String = "Simple";
	var accuracyType:String = 'Judgement';
	var updateStepLimit:Int = 1;
	var ghostTapping:Bool = true;
	var skipGhostNotes:Bool = false;
	var ghostRange:Float = .01;
	var autoPause:Bool = true;
	var autoPausePlayState:Bool = true;
	var noEpic:Bool = false;
	var noReset:Bool = false;
	var camMovement:Bool = false;
	var hitsoundTypes:String = 'Tick';
	var hitsoundVolume:Float = 0;
	var ratingOffset:Int = 0;
	var epicWindow:Int = 22;
	var sickWindow:Int = 45;
	var goodWindow:Int = 90;
	var okWindow:Int = 135;
	var safeFrames:Float = 10;

	// Miscellaneous
	var showFPS:Bool = true;
	var memCounterType:String = 'GC';
	var autoCleanAssets:Bool = true;
	var checkForUpdates:Bool = true;
	var discordRPC:Bool = false;

	// Languages
	var language:String = 'en-US';

	// Optimizer
	var processFirst:Bool = true;
	var optimizeSpawnNote:Bool = true;
	var skipSpawnNote:Bool = true;
	var disableGC:Bool = false;
	var updateSpawnNote:Bool = false;
	var comboStacking:Bool = false;
	var showComboCounter:Bool = false;

	var unlockedCharacters:Array<String> = ['bf', 'bf-pixel', 'bf-christmas', 'bs', 'bs-pixel', 'alter-holding-bs', 'pico-player', 'nate-player'];
	var gameplaySettings:Map<String, Dynamic> = [
		'scrollspeed' => 1.,
		'scrolltype' => 'multiplied',
		
		'songspeed' => 1.,
		'healthgain' => 1.,
		'healthloss' => 1.,
		'instakill' => false,
		'practice' => false,
		'botplay' => false,
	];
}

class Settings {
	public static final default_data:SaveVariables = {};
	public static var data:SaveVariables = {};

	public static function save() {
		for (key in Reflect.fields(data)) {
			// ignores variables with getters
			if (Reflect.hasField(data, 'get_$key')) continue;
			Reflect.setField(FlxG.save.data, key, Reflect.field(data, key));
		}
		FlxG.save.flush();
	}

	public static function load() {
		FlxG.save.bind('settings', Util.getSavePath());

		final fields:Array<String> = Type.getInstanceFields(SaveVariables);
		for (setting in Reflect.fields(FlxG.save.data)) {
			if (setting == 'gameplaySettings' || !fields.contains(setting)) continue;

			var dataField:Dynamic = Reflect.field(FlxG.save.data, setting);
			if (Reflect.hasField(data, 'set_$setting')) Reflect.setProperty(data, setting, dataField);
			else Reflect.setField(data, setting, dataField);
		}
		if (FlxG.save.data.gameplaySettings != null) {
			final map:Map<String, Dynamic> = FlxG.save.data.gameplaySettings;
			for (name => value in map) data.gameplaySettings.set(name, value);
		}

		if (Main.fpsVar != null) {
			Main.fpsVar.visible = data.showFPS;
			Main.fpsVar.memDisplay = data.memCounterType;
		}
		FlxG.autoPause = data.autoPause;

		if (FlxG.save.data.framerate == null) data.framerate = Std.int(FlxMath.bound(FlxG.stage.application.window.displayMode.refreshRate * 2, 60, 240));
		Util.changeFramerateCap(data.framerate);

		// flixel automatically saves your volume!
		if (FlxG.save.data.volume != null) FlxG.sound.volume = FlxG.save.data.volume;
		if (FlxG.save.data.mute != null) FlxG.sound.muted = FlxG.save.data.mute;

		#if FEATURE_DISCORD_RPC DiscordClient.check(); #end
	}

	public static inline function reset():Void {
		data = default_data;
	}

	inline public static function getGameplaySetting(name:String, defaultValue:Dynamic = null, ?customDefaultValue:Bool = false):Dynamic {
		if (!customDefaultValue) defaultValue = default_data.gameplaySettings[name];
		return (data.gameplaySettings.exists(name) ? data.gameplaySettings[name] : defaultValue);
	}
}