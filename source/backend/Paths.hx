package backend;

import flixel.graphics.frames.FlxAtlasFrames;
import flixel.graphics.frames.FlxFramesCollection;
import flixel.graphics.FlxGraphic;
import animate.FlxAnimateFrames;
import openfl.utils.AssetType;
import openfl.display.BitmapData;
import openfl.media.Sound;
import lime.utils.Assets;
import utils.system.MemoryUtil;

@:access(openfl.display.BitmapData)
class Paths {
	inline public static final CHART_PATH :String = "charts";
	inline public static final SOUND_EXT:String = "ogg";
	inline public static final VIDEO_EXT:String = "mp4";

	public static var popUpFramesMap:Map<String, FlxFramesCollection> = new Map<String, FlxFramesCollection>();

	public static function excludeAsset(key:String) {
		if (!dumpExclusions.contains(key)) dumpExclusions.push(key);
	}

	public static var dumpExclusions:Array<String> = ['assets/shared/music/freakyMenu.$SOUND_EXT',];

	public static var currentTrackedAssets:Map<String, FlxGraphic> = [];
	public static var localTrackedAssets:Array<String> = [];

	// haya I love you for the base cache dump I took to the max
	public static function clearUnusedMemory() {
		for (key => asset in currentTrackedAssets) {
			if (localTrackedAssets.contains(key) || dumpExclusions.contains(key)) continue;	
			destroyGraphic(asset); // get rid of the graphic
			currentTrackedAssets.remove(key); // and remove the key from local cache map
		}

		if (Settings.data.disableGC) {
			MemoryUtil.enable();
			MemoryUtil.collect(true);
			if ((cast FlxG.state) is PlayState) MemoryUtil.enable(false);
		} else MemoryUtil.clearMajor(true);
	}

	@:access(flixel.system.frontEnds.BitmapFrontEnd._cache)
	public static function clearStoredMemory() {
		// clear anything not in the tracked assets list
		for (key in FlxG.bitmap._cache.keys())
			if (!currentTrackedAssets.exists(key))
				destroyGraphic(FlxG.bitmap.get(key));

		// clear all sounds that are cached
		for (key => asset in currentTrackedSounds) {
			if (!localTrackedAssets.contains(key) && !dumpExclusions.contains(key) && asset != null) {
				Assets.cache.clear(key);
				currentTrackedSounds.remove(key);
			}
		}
		// flags everything to be cleared out next unused memory clear
		localTrackedAssets = [];
		openfl.utils.Assets.cache.clear("songs");
	}

	public static function freeGraphicsFromMemory() {
		var protectedGfx:Array<FlxGraphic> = [];
		function checkForGraphics(spr:Dynamic) {
			try {
				var grp:Array<Dynamic> = Reflect.getProperty(spr, 'members');
				if (grp != null) {
					for (member in grp) checkForGraphics(member);
					return;
				}
			}

			try {
				var gfx:FlxGraphic = Reflect.getProperty(spr, 'graphic');
				if (gfx != null) protectedGfx.push(gfx);
			}
		}

		for (member in FlxG.state.members) checkForGraphics(member);
		if (FlxG.state.subState != null) for (member in FlxG.state.subState.members) checkForGraphics(member);

		for (key in currentTrackedAssets.keys()) {
			// if it is not currently contained within the used local assets
			if (!dumpExclusions.contains(key)) {
				var graphic:FlxGraphic = currentTrackedAssets.get(key);
				if (!protectedGfx.contains(graphic)) {
					destroyGraphic(graphic); // get rid of the graphic
					currentTrackedAssets.remove(key); // and remove the key from local cache map
				}
			}
		}
	}

	inline static function destroyGraphic(graphic:FlxGraphic) {
		// free some gpu memory
		if (graphic != null && graphic.bitmap != null && graphic.bitmap.__texture != null)
			graphic.bitmap.__texture.dispose();
		FlxG.bitmap.remove(graphic);
	}

	public static var currentLevel:String;
	public static function setCurrentLevel(name:String)
		currentLevel = name.toLowerCase();

	public static function getPath(file:String, ?type:AssetType = TEXT, ?parentfolder:Null<String> = null, ?modsAllowed:Bool = true):String {
		#if MODS_ALLOWED
		if (modsAllowed) {
			var customFile:String = file;
			if (parentfolder != null) customFile = '$parentfolder/$file';

			var modded:String = modFolders(customFile);
			if (NativeFileSystem.exists(modded)) return modded;
		}
		#end

		if (parentfolder != null) return getFolderPath(file, parentfolder);

		if (currentLevel != null && currentLevel != 'shared') {
			var levelPath:String = getFolderPath(file, currentLevel);
			if (NativeFileSystem.exists(levelPath)) return levelPath;
		}

		#if sys
		var shared:String = getSharedPath(file);
		if (!FileSystem.exists(shared) && FileSystem.exists('assets/$file')) return 'assets/$file';
		return shared;
		#else
		return getSharedPath(file);
		#end
	}

	inline public static function getFolderPath(file:String, folder = "shared"):String
		return 'assets/$folder/$file';

	inline public static function getSharedPath(file:String = ''):String
		return 'assets/shared/$file';

	public static inline function ndll(key:String):String
		return getPath('data/ndlls/$key.ndll');
	public static inline function txt(key:String, ?folder:String):String
		return getPath('data/$key.txt', TEXT, folder);
	public static inline function json(key:String, ?folder:String):String
		return getPath('data/$key.json', TEXT, folder);

	inline public static function shaderFragment(key:String, ?folder:String):String
		return getPath('shaders/$key.frag', TEXT, folder);
	inline public static function shaderVertex(key:String, ?folder:String):String
		return getPath('shaders/$key.vert', TEXT, folder);

	public static function video(key:String):String {
		#if MODS_ALLOWED
		var file:String = modsVideo(key);
		if (NativeFileSystem.exists(file)) return file;
		#end
		return 'assets/videos/$key.$VIDEO_EXT';
	}

	inline public static function sound(key:String, ?modsAllowed:Bool = true, ?playBeep:Bool = true):Sound
		return returnSound('sounds/$key', null, modsAllowed, playBeep);
	inline public static function music(key:String, ?modsAllowed:Bool = true, ?playBeep:Bool = true):Sound
		return returnSound('music/$key', null, modsAllowed, playBeep);

	inline public static function inst(song:String, ?modsAllowed:Bool = true):Sound
		return returnSound('${formatToSongPath(song)}/Inst', 'songs', modsAllowed);
	inline static public function voices(song:String, postfix:String = null, ?modsAllowed:Bool = true):Sound {
		var songKey:String = '${formatToSongPath(song)}/Voices';
		if (postfix != null) songKey += '-' + postfix;
		return returnSound(songKey, 'songs', modsAllowed, false);
	}

	inline public static function soundRandom(key:String, min:Int, max:Int, ?modsAllowed:Bool = true):Sound
		return sound(key + FlxG.random.int(min, max), modsAllowed);

	public static function image(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxGraphic {
		key = Language.getFileTranslation('images/$key') + '.png';
		var bitmap:BitmapData = null;
		if (currentTrackedAssets.exists(key)) {
			localTrackedAssets.push(key);
			return currentTrackedAssets.get(key);
		}
		return cacheBitmap(key, parentFolder, bitmap, allowGPU);
	}

	public static function cacheBitmap(key:String, ?parentFolder:String = null, ?bitmap:BitmapData, ?allowGPU:Bool = true):FlxGraphic {
		if (bitmap == null) {
			var file:String = getPath(key, IMAGE, parentFolder);
			bitmap = NativeFileSystem.getBitmap(file);
			if (bitmap == null) {
				FlxG.log.warn('Could not find image with key: "$key" ' + (parentFolder == null ? 'in file: "$file"' : 'in parent folder: "$parentFolder"'));
				return null;
			}
		}

		if (allowGPU && Settings.data.cacheOnGPU && bitmap.image != null) {
			bitmap.lock();
			if (bitmap.__texture == null) {
				bitmap.image.premultiplied = true;
				bitmap.getTexture(FlxG.stage.context3D);
			}
			bitmap.getSurface();
			bitmap.disposeImage();
			bitmap.image.data = null;
			bitmap.image = null;
			bitmap.readable = true;
		}

		var graph:FlxGraphic = FlxGraphic.fromBitmapData(bitmap, false, key);
		graph.persist = true;
		graph.destroyOnNoUse = false;

		currentTrackedAssets.set(key, graph);
		localTrackedAssets.push(key);
		return graph;
	}

	inline public static function getTextFromFile(key:String, ?ignoreMods:Bool = false):String {
		return NativeFileSystem.getContent(getPath(key, TEXT, !ignoreMods));
	}

	inline public static function font(key:String):String {
		var folderKey:String = Language.getFileTranslation('fonts/$key');
		#if MODS_ALLOWED
		var file:String = modFolders(folderKey);
		// Those paths are used directly in flixel components
		var absolutePath:String = NativeFileSystem.getPathLike(file);
		if (absolutePath != null) return absolutePath;
		#end
		return 'assets/$folderKey';
	}

	public static function fileExists(key:String, ?type:AssetType = TEXT, ?ignoreMods:Bool = false, ?parentFolder:String = null):Bool {
		#if MODS_ALLOWED
		if (!ignoreMods) {
			var modKey:String = key;
			if (parentFolder == 'songs') modKey = 'songs/$key';

			for (mod in Mods.getGlobalMods()) if (NativeFileSystem.exists(mods('$mod/$modKey'))) return true;
			if (NativeFileSystem.exists(mods(Mods.currentModDirectory + '/' + modKey)) || NativeFileSystem.exists(mods(modKey)))
				return true;
		}
		#end
		return NativeFileSystem.exists(getPath(key, type, parentFolder, false));
	}

	public static function getAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames {
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);

		var myXml:Dynamic = getPath('images/$key.xml', TEXT, parentFolder);
		if (NativeFileSystem.exists(myXml)) {
			return FlxAtlasFrames.fromSparrow(imageLoaded, NativeFileSystem.getContent(myXml));
		} else {
			var myJson:Dynamic = getPath('images/$key.json', TEXT, parentFolder, true);
			if (NativeFileSystem.exists(myJson)) return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, NativeFileSystem.getContent(myJson));
		}
		return packerAtlas(key, parentFolder);
	}

	inline public static function sparrowAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames {
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var xmlExists:Bool = false;
		var xml:String = modsXml(key);
		if (NativeFileSystem.exists(xml)) xmlExists = true;

		return FlxAtlasFrames.fromSparrow(imageLoaded, (xmlExists ? NativeFileSystem.getContent(xml) : getPath(Language.getFileTranslation('images/$key') + '.xml', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromSparrow(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.xml', TEXT, parentFolder));
		#end
	}

	inline public static function packerAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames {
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var txtExists:Bool = false;
		var txt:String = modsTxt(key);
		if (NativeFileSystem.exists(txt)) txtExists = true;

		return FlxAtlasFrames.fromSpriteSheetPacker(imageLoaded, (txtExists ? NativeFileSystem.getContent(txt) : getPath(Language.getFileTranslation('images/$key') + '.txt', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromSpriteSheetPacker(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.txt', TEXT, parentFolder));
		#end
	}

	inline public static function asepriteAtlas(key:String, ?parentFolder:String = null, ?allowGPU:Bool = true):FlxAtlasFrames {
		var imageLoaded:FlxGraphic = image(key, parentFolder, allowGPU);
		#if MODS_ALLOWED
		var json:String = modsImagesJson(key);
		var json_content:String = NativeFileSystem.getContent(json);

		return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, (json_content ?? getPath(Language.getFileTranslation('images/$key') + '.json', TEXT, parentFolder)));
		#else
		return FlxAtlasFrames.fromTexturePackerJson(imageLoaded, getPath(Language.getFileTranslation('images/$key') + '.json', TEXT, parentFolder));
		#end
	}

	public static function animateAtlas(key:String, ?parentFolder:String = null, ?settings:FlxAnimateSettings):FlxAnimateFrames {
		var animateFolder:String = getPath('images/$key', TEXT, parentFolder);
		if (settings == null) settings = {};
		if (settings.filterQuality == null && Settings.data.lowQuality) settings.filterQuality = FilterQuality.LOW;

		#if MODS_ALLOWED
		var modsExists:Bool = false;
		var modsAnimate:String = modsImages(key);
		if (NativeFileSystem.exists(modsAnimate)) modsExists = true;

		return FlxAnimateFrames.fromAnimate(modsExists ? modsAnimate : animateFolder, settings);
		#else
		return FlxAnimateFrames.fromAnimate(animateFolder, settings);
		#end
	}

	inline public static function formatToSongPath(path:String):String {
		final invalidChars:EReg = ~/[~&;:<>#\s]/g;
		final hideChars:EReg = ~/[.,'"%?!]/g;

		return hideChars.replace(invalidChars.replace(path, '-'), '').trim().toLowerCase();
	}

	public static var currentTrackedSounds:Map<String, Sound> = [];
	public static function returnSound(key:String, ?path:String, ?modsAllowed:Bool = true, ?beepOnNull:Bool = true):Sound {
		var file:String = getPath(Language.getFileTranslation(key) + '.$SOUND_EXT', SOUND, path, modsAllowed);
		if (!currentTrackedSounds.exists(file)) {
			var isTrackingSound:Bool = false;
			var sound:Sound = NativeFileSystem.getSound(file);
			if (sound != null) {
				currentTrackedSounds.set(file,sound);
				isTrackingSound = true;
			} else if (beepOnNull && !isTrackingSound) {
				FlxG.log.error('SOUND NOT FOUND: $key, PATH: $path');
				return flixel.system.FlxAssets.getSoundAddExtension('flixel/sounds/beep');
			}
		}
		localTrackedAssets.push(file);
		return currentTrackedSounds.get(file);
	}

	#if MODS_ALLOWED
	inline public static function mods(key:String = ''):String
		return 'mods/$key';
	inline public static function modsJson(key:String):String
		return modFolders('data/$key.json');
	inline public static function modsVideo(key:String):String
		return modFolders('videos/$key.$VIDEO_EXT');

	inline public static function modsSounds(path:String, key:String):String
		return modFolders('$path/$key.$SOUND_EXT');

	inline public static function modsImages(key:String):String
		return modFolders('images/$key.png');
	inline public static function modsXml(key:String):String
		return modFolders('images/$key.xml');
	inline public static function modsTxt(key:String):String
		return modFolders('images/$key.txt');
	inline public static function modsImagesJson(key:String):String
		return modFolders('images/$key.json');

	inline static public function modsNdll(key:String)
		return modFolders('data/ndlls/$key.ndll');

	public static function modFolders(key:String):String {
		if (Mods.currentModDirectory != null && Mods.currentModDirectory.length > 0) {
			var fileToCheck:String = mods(Mods.currentModDirectory + '/' + key);
			if (NativeFileSystem.exists(fileToCheck)) return fileToCheck;
		}

		for (mod in Mods.getGlobalMods()) {
			var fileToCheck:String = mods(mod + '/' + key);
			if (NativeFileSystem.exists(fileToCheck)) return fileToCheck;
		}
		return 'mods/' + key;
	}
	#end
}