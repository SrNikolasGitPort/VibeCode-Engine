package funkin.ui;

import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxGradient;

/**
 * Baby blue gradient with a scrolling checkerboard and floating tiles, shared by the menus.
 */
class MenuBackground extends FlxSpriteGroup
{
  static final TILE_COUNT:Int = 16;

  var fill:FlxSprite;
  var tiles:Array<FlxSprite> = [];
  var colorTween:Null<FlxTween>;
  var targetColor:FlxColor;

  public function new(color:FlxColor = 0xFF89CFF0)
  {
    super();
    targetColor = color;

    fill = new FlxSprite().makeGraphic(1, 1, FlxColor.WHITE);
    fill.scale.set(FlxG.width, FlxG.height);
    fill.updateHitbox();
    fill.color = color;
    add(fill);

    var gradient = FlxGradient.createGradientFlxSprite(1, FlxG.height, [0xCCFFFFFF, 0x00FFFFFF, 0x77255A8E]);
    gradient.scale.x = FlxG.width;
    gradient.updateHitbox();
    add(gradient);

    var grid = FlxGridOverlay.createGrid(80, 80, 160, 160, true, 0x1EFFFFFF, 0x00000000);
    var checker = new FlxBackdrop(grid);
    checker.velocity.set(28, 28);
    add(checker);

    for (index in 0...TILE_COUNT)
    {
      var size:Int = FlxG.random.int(18, 56);
      var tile = new FlxSprite().makeGraphic(size, size, FlxColor.WHITE);
      tile.alpha = FlxG.random.float(0.12, 0.34);
      tile.angle = FlxG.random.float(0, 360);
      tile.angularVelocity = FlxG.random.float(-45, 45);
      tile.velocity.y = -FlxG.random.float(25, 80);
      tile.setPosition((index + FlxG.random.float(0, 1)) * FlxG.width / TILE_COUNT, FlxG.random.float(0, FlxG.height));
      tiles.push(tile);
      add(tile);
    }

    scrollFactor.set();
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    for (tile in tiles)
    {
      if (tile.y < -80) tile.y = FlxG.height + 20;
    }
  }

  public function changeColor(color:FlxColor):Void
  {
    if (color == targetColor) return;
    targetColor = color;
    colorTween?.cancel();
    colorTween = FlxTween.color(fill, 0.5, fill.color, color);
  }
}
