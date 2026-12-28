package macros;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;

@:nullSafety
class FlxMacro {
	public static function initMacros():Void {
		if (Context.defined("hscript_improved") && !Context.defined("hscript")) haxe.macro.Compiler.define("hscript");
	}

	/**
	 * A macro to be called targeting the `FlxSprite` class.
	 * @return An array of fields that the class contains.
	 */
	public static macro function buildFlxSprite():Array<Field> {
		var pos:Position = Context.currentPos();
		// The FlxSprite class. We can add new properties to this class.
		var cls:haxe.macro.Type.ClassType = Context.getLocalClass().get();
		// The fields of the FlxSprite.
		var fields:Array<Field> = Context.getBuildFields();

		var fieldsToAdd = [];
		fieldsToAdd.push({
			name: 'localX',
			kind: FieldType.FVar(macro :Float, macro $v{0})
		});
		fieldsToAdd.push({
			name: 'localY',
			kind: FieldType.FVar(macro :Float, macro $v{0})
		});
		fieldsToAdd.push({
			name: 'localAngle',
			kind: FieldType.FVar(macro :Float, macro $v{0})
		});
		fieldsToAdd.push({
			name: 'localScale',
			kind: FieldType.FVar(macro :flixel.math.FlxPoint, macro new flixel.math.FlxPoint(1, 1))
		});
		fieldsToAdd.push({
			name: 'localAlpha',
			kind: FieldType.FVar(macro :Float, macro $v{1})
		});
		fieldsToAdd.push({
			name: 'localVisible',
			kind: FieldType.FVar(macro :Bool, macro $v{true})
		});
		fieldsToAdd.push({
			name: "makeSolid",
			kind: FFun({
				args: [
					{name: 'width', type: (macro :Float)},
					{name: 'height', type: (macro :Float)},
					{
						name: "color",
						opt: true,
						type: (macro :flixel.util.FlxColor),
						value: (macro flixel.util.FlxColor.WHITE)
					},
					{
						name: "unique",
						opt: true,
						type: (macro :Bool),
						value: (macro $v{false})
					},
					{name: "key", opt: true, type: (macro :Null<String>)}
				],
				expr: macro {
					var graph:flixel.graphics.FlxGraphic = flixel.FlxG.bitmap.create(1, 1, color, unique, key);
					this.frames = graph.imageFrame;
					this.scale.set(width, height);
					this.updateHitbox();
					return this;
				}
			})
		});

		var alreadyOwnedFields = [];
		for (f in fields) {
			for (a in fieldsToAdd) {
				if (f.name == a.name) alreadyOwnedFields.push(a.name);
			}
		}

		for (f in fieldsToAdd) {
			if (alreadyOwnedFields.contains(f.name)) continue;

			fields.push({
				name: f.name, // Field name.
				access: [Access.APublic], // Access level
				kind: f.kind, // Variable type and default value
				pos: pos, // The field's position in code.
			});
		}

		return fields;
	}
}
#end