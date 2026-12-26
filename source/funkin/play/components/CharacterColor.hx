package funkin.play.components;

import flixel.util.FlxColor;
import openfl.utils.Assets;

/**
 * Picks the color that stands out the most in a character's health icon.
 */
class CharacterColor
{
  static final cache:Map<String, FlxColor> = [];

  public static function fromIcon(iconId:String, fallback:FlxColor):FlxColor
  {
    var cached:Null<FlxColor> = cache.get(iconId);
    if (cached != null) return cached;

    var color:FlxColor = measure(iconId) ?? fallback;
    cache.set(iconId, color);
    return color;
  }

  static function measure(iconId:String):Null<FlxColor>
  {
    var path:String = Paths.image('icons/icon-$iconId');
    if (!Assets.exists(path)) return null;

    var bitmap = Assets.getBitmapData(path, false);
    if (bitmap == null || !bitmap.readable) return null;

    var counts:Map<Int, Int> = [];
    var best:Int = -1;
    var bestCount:Int = 0;
    var step:Int = Std.int(Math.max(1, bitmap.width / 128));

    var y:Int = 0;
    while (y < bitmap.height)
    {
      var x:Int = 0;
      while (x < bitmap.width)
      {
        var pixel:FlxColor = bitmap.getPixel32(x, y);
        x += step;

        // Skip outlines, eyes and anything see-through.
        if (pixel.alpha < 200 || pixel.brightness < 0.2 || pixel.saturation < 0.25) continue;

        var key:Int = ((pixel.red >> 5) << 6) | ((pixel.green >> 5) << 3) | (pixel.blue >> 5);
        var count:Int = (counts.get(key) ?? 0) + 1;
        counts.set(key, count);

        if (count > bestCount)
        {
          bestCount = count;
          best = key;
        }
      }
      y += step;
    }

    bitmap.dispose();

    if (best < 0) return null;
    return FlxColor.fromRGB(((best >> 6) & 7) * 32 + 16, ((best >> 3) & 7) * 32 + 16, (best & 7) * 32 + 16);
  }
}
