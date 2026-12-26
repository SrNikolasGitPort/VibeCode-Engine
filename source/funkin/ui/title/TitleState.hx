package funkin.ui.title;

import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.audio.FunkinSound;
import funkin.ui.AtlasText;
import funkin.ui.MenuBackground;
import funkin.ui.mainmenu.MainMenuState;
import funkin.util.TouchUtil;

class TitleState extends MusicBeatState
{
  var top:AtlasText;
  var bottom:AtlasText;
  var prompt:FlxText;
  var time:Float = 0;
  var bop:Float = 0;
  var leaving:Bool = false;

  override public function create():Void
  {
    super.create();

    if (FlxG.sound.music == null || !FlxG.sound.music.playing)
    {
      FunkinSound.playMusic('freakyMenu', {
        overrideExisting: true,
        restartTrack: false,
        persist: true
      });
    }

    add(new MenuBackground());

    top = new AtlasText(0, 0, 'VibeCode', AtlasFont.BOLD);
    bottom = new AtlasText(0, 0, 'Engine', AtlasFont.BOLD);
    add(top);
    add(bottom);

    prompt = new FlxText(0, FlxG.height - 170, FlxG.width, #if mobile 'TAP TO START' #else 'PRESS ENTER' #end, 40);
    prompt.setFormat(Paths.font('vcr.ttf'), 40, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
    add(prompt);
  }

  override function beatHit():Bool
  {
    if (!super.beatHit()) return false;
    bop = 1;
    return true;
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);
    Conductor.instance.update();

    time += elapsed;
    bop = Math.max(0, bop - elapsed * 4);

    var lift:Float = bop * 12;
    // Both words fly in from off screen when the title opens.
    var away:Float = Math.pow(1 - Math.min(1, time / 0.8), 3) * 600;
    top.setPosition((FlxG.width - top.width) / 2, 220 - lift - away);
    bottom.setPosition((FlxG.width - bottom.width) / 2, 310 + lift + away);
    top.angle = Math.sin(time * 1.6) * 2;
    bottom.angle = -top.angle;
    prompt.alpha = 0.6 + Math.sin(time * 4) * 0.4;

    if (!leaving && (controls.ACCEPT_P || TouchUtil.justReleased))
    {
      leaving = true;
      FunkinSound.playOnce(Paths.sound('confirmMenu'));
      FlxG.switchState(() -> new MainMenuState());
    }
  }
}
