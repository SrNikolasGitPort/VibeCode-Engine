package backend;

import flixel.input.keyboard.FlxKey;
import objects.Note;

/**
 * Songs with 1 to 21 keys per player. Charts pick the amount with `keyCount`,
 * or with `mania` (keys - 1) as Psych extra key mods do.
 * Songs with 4 keys behave exactly like the original engine.
 */
class ExtraKeys
{
	public static inline final MAX_KEYS:Int = 21;

	public static var keys(default, null):Int = 4;
	public static var scale(default, null):Float = 1;

	/** Above 9 keys there's no room for two strumlines, so only the player's is shown. */
	public static var solo(get, never):Bool;

	static inline function get_solo():Bool
		return keys > 9;

	// 0 = left, 1 = down, 2 = up, 3 = right
	static final SHAPES:Array<Array<Int>> = [
		[2], [0, 3], [0, 2, 3], [0, 1, 2, 3], [0, 1, 2, 2, 3], [0, 2, 3, 0, 1, 3], [0, 2, 3, 2, 0, 1, 3], [0, 1, 2, 3, 0, 1, 2, 3],
		[0, 1, 2, 3, 2, 0, 1, 2, 3]
	];
	static var layout:Array<Int> = [0, 1, 2, 3];

	// Colors for the second and later times an arrow shape shows up.
	static final EXTRA_COLORS:Array<Array<Int>> = [
		[0xFFFFD43B, 0xFF9B5CFF, 0xFFFF7AD9, 0xFF4D7CFF],
		[0xFFFF8A3D, 0xFF89CFF0, 0xFFB8F35A, 0xFF8C3BFF],
		[0xFFFFFFFF, 0xFF2EE6C4, 0xFFFF4D6D, 0xFFC9A66B],
		[0xFF8899FF, 0xFFFFB3C7, 0xFF66FFB2, 0xFFFFE066],
		[0xFFB06CFF, 0xFFFF6B57, 0xFF5AD1FF, 0xFFD9FF66]
	];

	// Keys for each hand, from the middle of the keyboard outwards.
	static final LEFT_HAND:Array<FlxKey> = [F, D, S, A, R, E, W, Q, V, C];
	static final RIGHT_HAND:Array<FlxKey> = [J, K, L, SEMICOLON, U, I, O, P, N, M];

	public static function keysOf(song:Dynamic):Int
	{
		var count:Null<Int> = null;
		if (song != null)
		{
			count = Reflect.field(song, 'keyCount');
			if (count == null && Reflect.field(song, 'mania') != null) count = Std.int(Reflect.field(song, 'mania')) + 1;
		}
		return count == null || count < 1 ? 4 : Std.int(Math.min(count, MAX_KEYS));
	}

	public static function setup(song:Dynamic):Void
	{
		keys = keysOf(song);
		layout = keys <= SHAPES.length ? SHAPES[keys - 1] : mirrored(keys);

		var room:Float = solo ? 1200 : 540;
		scale = keys <= 4 ? 1 : Math.min(1, room / (keys * 160 * 0.7));
		Note.swagWidth = 160 * 0.7 * scale;
		Note.globalRgbShaders = [];
	}

	static function mirrored(count:Int):Array<Int>
	{
		var half:Int = count >> 1;
		var result:Array<Int> = [for (i in 0...half) i % 4];
		if (count % 2 == 1) result.push(2);
		for (i in 0...half) result.push(i % 4);
		return result;
	}

	public static inline function shape(lane:Int):Int
		return layout[Std.int(Math.abs(lane)) % layout.length];

	public static function rgb(lane:Int, pixel:Bool):Array<FlxColor>
	{
		var base:Array<Array<FlxColor>> = pixel ? ClientPrefs.data.arrowRGBPixel : ClientPrefs.data.arrowRGB;
		var index:Int = Std.int(Math.abs(lane)) % layout.length;
		var direction:Int = layout[index];

		var repeat:Int = 0;
		for (i in 0...index)
			if (layout[i] == direction) repeat++;

		if (repeat == 0) return base[direction];

		var fill:FlxColor = EXTRA_COLORS[(repeat - 1) % EXTRA_COLORS.length][direction];
		return [fill, 0xFFFFFFFF, fill.getDarkened(0.65)];
	}

	public static function binds():Array<Array<FlxKey>>
	{
		var half:Int = keys >> 1;
		var result:Array<Array<FlxKey>> = [];
		var i:Int = half - 1;
		while (i >= 0) result.push([LEFT_HAND[i--]]);
		if (keys % 2 == 1) result.push([SPACE]);
		for (j in 0...half) result.push([RIGHT_HAND[j]]);
		return result;
	}

	/** Where a strum goes when the song doesn't use 4 keys. */
	public static function strumX(lane:Int, player:Int, middleScroll:Bool):Float
	{
		var width:Float = keys * Note.swagWidth;
		var start:Float = (solo || middleScroll) ? (FlxG.width - width) / 2 : FlxG.width / 2 * player + (FlxG.width / 2 - width) / 2;
		return start + lane * Note.swagWidth;
	}
}
