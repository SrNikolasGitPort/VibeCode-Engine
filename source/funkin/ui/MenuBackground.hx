package funkin.ui;

import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

/**
 * Flat color with a slowly scrolling checkerboard, shared by the menus.
 */
class MenuBackground extends FlxSpriteGroup
{
  public static final DEFAULT_COLOR:FlxColor = 0xFF2B2D6E;

  var fill:FlxSprite;
  var colorTween:Null<FlxTween>;
  var targetColor:FlxColor;

  public function new(color:FlxColor = 0xFF2B2D6E)
  {
    super();
    targetColor = color;

    fill = new FlxSprite().makeGraphic(1, 1, FlxColor.WHITE);
    fill.scale.set(FlxG.width, FlxG.height);
    fill.updateHitbox();
    fill.color = color;
    add(fill);

    var grid = FlxGridOverlay.createGrid(80, 80, 160, 160, true, 0x22FFFFFF, 0x00000000);
    var checker = new FlxBackdrop(grid);
    checker.velocity.set(24, 24);
    add(checker);

    var shade = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
    shade.scale.set(FlxG.width, 90);
    shade.updateHitbox();
    shade.y = FlxG.height - 90;
    shade.alpha = 0.35;
    add(shade);

    scrollFactor.set();
  }

  public function changeColor(color:FlxColor):Void
  {
    if (color == targetColor) return;
    targetColor = color;
    colorTween?.cancel();
    colorTween = FlxTween.color(fill, 0.5, fill.color, color);
  }
}
