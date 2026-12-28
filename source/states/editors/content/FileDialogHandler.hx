package states.editors.content;

import haxe.Exception;
import lime.ui.FileDialog;
import lime.ui.FileDialogFilter;
import openfl.events.Event;
import openfl.net.FileFilter;
import openfl.net.FileReference;
import sys.io.File;

enum FileBrowseType {
	OPEN;
	OPEN_MULTIPLE;
	OPEN_DIRECTORY;
	SAVE;
}

class FileDialogHandler extends flixel.FlxBasic {
	var _fileRef:FileReferenceCustom;
	var _dialogMode:FileBrowseType = OPEN;

	public function new() {
		_fileRef = new FileReferenceCustom();
		_fileRef.addEventListener(Event.CANCEL, onCancelFn);
		_fileRef.addEventListener(openfl.events.IOErrorEvent.IO_ERROR, onErrorFn);

		super();
	}

	// callbacks
	public var onComplete:Void->Void;
	public var onCancel:Void->Void;
	public var onError:Void->Void;

	var _currentEvent:Event->Void;

	public function save(?fileName:String = '', ?dataToSave:String = '', ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void) {
		if (!completed) throw new Exception('You must finish previous operation before starting a new one.');

		this._dialogMode = SAVE;
		_startUp(onComplete, onCancel, onError);

		removeEvents();
		_currentEvent = onSaveComplete;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_fileRef.save(dataToSave, fileName);
	}

	public function open(?defaultName:String = null, ?title:String = null, ?filter:Array<FileFilter> = null, ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void) {
		if (!completed) throw new Exception('You must finish previous operation before starting a new one.');

		this._dialogMode = OPEN;
		_startUp(onComplete, onCancel, onError);
		if (filter == null) filter = [new FileFilter('JSON', 'json')];
		#if mac filter = []; #end

		removeEvents();
		_currentEvent = onLoadComplete;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_fileRef.browseEx(OPEN, defaultName, title, filter);
	}

	public function openDirectory(?title:String = null, ?onComplete:Void->Void, ?onCancel:Void->Void, ?onError:Void->Void) {
		if (!completed) throw new Exception('You must finish previous operation before starting a new one.');

		this._dialogMode = OPEN_DIRECTORY;
		_startUp(onComplete, onCancel, onError);

		removeEvents();
		_currentEvent = onLoadDirectoryComplete;
		_fileRef.addEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_fileRef.browseEx(OPEN_DIRECTORY, null, title);
	}

	public var data:String;
	public var path:String;
	public var completed:Bool = true;

	function onSaveComplete(_) {
		@:privateAccess
		this.path = _fileRef._trackSavedPath;
		trace('Saved file to: $path');

		removeEvents();
		this.completed = true;
		if (onComplete != null) onComplete();
	}

	function onLoadComplete(_) {
		@:privateAccess
		this.path = _fileRef.__path;
		this.data = File.getContent(this.path);
		trace('Loaded file from: $path');

		removeEvents();
		this.completed = true;
		if (onComplete != null) onComplete();
	}

	function onLoadDirectoryComplete(_) {
		@:privateAccess
		this.path = _fileRef.__path;
		trace('Loaded directory: $path');

		removeEvents();
		this.completed = true;
		if (onComplete != null) onComplete();
	}

	function onCancelFn(_) {
		removeEvents();
		this.completed = true;
		if (onCancel != null) onCancel();
	}

	function onErrorFn(_) {
		removeEvents();
		this.completed = true;
		if (onError != null) onError();
	}

	function _startUp(onComplete:Void->Void, onCancel:Void->Void, onError:Void->Void) {
		this.onComplete = onComplete;
		this.onCancel = onCancel;
		this.onError = onError;
		this.completed = false;

		this.data = null;
		this.path = null;
	}

	function removeEvents() {
		if (_currentEvent == null) return;

		_fileRef.removeEventListener(#if desktop Event.SELECT #else Event.COMPLETE #end, _currentEvent);
		_currentEvent = null;
	}

	override function destroy() {
		removeEvents();
		_fileRef = null;
		_currentEvent = null;
		onComplete = null;
		onCancel = null;
		onError = null;
		data = null;
		path = null;
		completed = true;
		super.destroy();
	}
}

// Only way I could find to keep the path after saving a file
class FileReferenceCustom extends FileReference {
	@:allow(states.editors.content.FileDialogHandler)
	var _trackSavedPath:String;

	override function saveFileDialog_onSelect(path:String):Void {
		_trackSavedPath = path;
		super.saveFileDialog_onSelect(path);
	}

	public function browseEx(browseType:FileBrowseType = OPEN, ?defaultName:String, ?title:String = null, ?typeFilter:Array<FileFilter> = null):Bool {
		__data = null;
		__path = null;

		#if desktop
		var filters:Array<FileDialogFilter> = null;

		if (typeFilter != null) {
			filters = [];

			for (type in typeFilter) {
				var pattern = StringTools.replace(type.extension, "*.", "");
				filters.push(new FileDialogFilter(type.description, pattern));
			}
		}

		var win = lime.app.Application.current.window;

		switch (browseType) {
			case OPEN:
				FileDialog.openFile(win, function(paths:Array<String>, _filter:FileDialogFilter) {
					if (paths != null && paths.length > 0) openFileDialog_onSelect(paths[0]);
					else openFileDialog_onCancel();
				}, filters, defaultName, false);
				return true;

			case OPEN_MULTIPLE:
				FileDialog.openFile(win, function(paths:Array<String>, _filter:FileDialogFilter) {
					if (paths != null && paths.length > 0) openFileDialog_onSelect(paths[0]);
					else openFileDialog_onCancel();
				}, filters, defaultName, true);
				return true;

			case OPEN_DIRECTORY:
				FileDialog.openDirectory(win, function(paths:Array<String>) {
					if (paths != null && paths.length > 0) openFileDialog_onSelect(paths[0]);
					else openFileDialog_onCancel();
				}, defaultName, false);
				return true;

			case SAVE:
				FileDialog.saveFile(win, function(path:String, _filter:FileDialogFilter) {
					if (path != null && path.length > 0) openFileDialog_onSelect(path);
					else openFileDialog_onCancel();
				}, filters, defaultName);
				return true;
		}
		return true;
		#else
		return false;
		#end
	}
}