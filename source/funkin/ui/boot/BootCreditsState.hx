package funkin.ui.boot;

import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import funkin.ui.MenuBackground;
import funkin.ui.Theme;
import funkin.ui.title.TitleState;
import funkin.util.TouchUtil;

/**
 * Credits shown when the engine opens.
 * The first time, it is followed by the setup screen.
 */
class BootCreditsState extends MusicBeatState
{
  static inline final DURATION:Float = 5;

  var time:Float = 0;
  var leaving:Bool = false;

  override function create():Void
  {
    super.create();

    add(new MenuBackground());

    addLine(70, Constants.ENGINE_NAME, 72, Theme.NAVY, FlxColor.WHITE);
    addLine(175, 'Created by Naikolas', 36, FlxColor.WHITE, Theme.NAVY);
    addLine(280, "Based on Friday Night Funkin'\nby The Funkin' Crew Inc.", 30, FlxColor.WHITE, Theme.NAVY);
    addLine(390, 'Psych Engine support built on Psych Engine\nby Shadow Mario and contributors', 26, FlxColor.WHITE, Theme.NAVY);
    addLine(490, 'Reads mods made for Codename Engine and Leather Engine', 26, FlxColor.WHITE, Theme.NAVY);
    addLine(FlxG.height - 70, #if mobile 'Tap to skip' #else 'Press ENTER to skip' #end, 24, Theme.NAVY, FlxColor.WHITE);
  }

  function addLine(y:Float, text:String, size:Int, color:FlxColor, border:FlxColor):Void
  {
    var line = new FlxText(0, y + 30, FlxG.width, text, size);
    line.setFormat(Paths.font('vcr.ttf'), size, color, CENTER, OUTLINE, border);
    line.borderSize = 3;
    line.alpha = 0;
    add(line);
    FlxTween.tween(line, {y: y, alpha: 1}, 0.5, {ease: FlxEase.quartOut, startDelay: members.length * 0.12});
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    time += elapsed;
    if (leaving) return;

    var skipped:Bool = time > 0.5 && (controls.ACCEPT_P || TouchUtil.justReleased || FlxG.mouse.justPressed);
    if (time < DURATION && !skipped) return;

    leaving = true;
    if (SetupState.isNeeded()) FlxG.switchState(() -> new SetupState());
    else
      FlxG.switchState(() -> new TitleState());
  }
}
