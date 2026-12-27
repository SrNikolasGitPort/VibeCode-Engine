package funkin.ui.boot;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.modding.ModList;
import funkin.modding.PolymodHandler;
import funkin.ui.MenuBackground;
import funkin.ui.Theme;
import funkin.ui.title.TitleState;

private typedef SetupStep =
{
  var label:String;
  var run:Void->Void;
}

/**
 * First start: creates the folders and reads the player's mods, showing the progress.
 */
class SetupState extends MusicBeatState
{
  static inline final BAR_WIDTH:Int = 800;

  var steps:Array<SetupStep> = [];
  var done:Int = 0;
  var wait:Int = 0;

  var bar:FlxSprite;
  var status:FlxText;
  var percent:FlxText;

  public static function isNeeded():Bool
    return FlxG.save.data.setupVersion != Constants.ENGINE_VERSION;

  override function create():Void
  {
    super.create();

    add(new MenuBackground());
    addText(150, 'SETTING THINGS UP', 56);

    var back = new FlxSprite((FlxG.width - BAR_WIDTH) / 2 - 6, 354).makeGraphic(BAR_WIDTH + 12, 48, Theme.NAVY);
    add(back);
    bar = new FlxSprite((FlxG.width - BAR_WIDTH) / 2, 360).makeGraphic(1, 36, FlxColor.WHITE);
    bar.origin.set(0, 0);
    bar.color = Theme.BABY_BLUE;
    bar.scale.x = 0;
    add(bar);

    percent = addText(420, '0%', 32);
    status = addText(490, '', 26);

    steps.push({label: 'Creating folders', run: PolymodHandler.createModRoot});

    #if sys
    for (folder in ModList.folders())
      steps.push({label: 'Reading mod: $folder', run: () -> engines.ModImport.convert('${ModList.root}/$folder')});
    #end

    steps.push(
      {
        label: 'Loading game files',
        run: () -> {
          ModList.matchImports();
          PolymodHandler.forceReloadAssets();
        }
      });

    status.text = steps[0].label;
  }

  function addText(y:Float, text:String, size:Int):FlxText
  {
    var result = new FlxText(40, y, FlxG.width - 80, text, size);
    result.setFormat(Paths.font('vcr.ttf'), size, FlxColor.WHITE, CENTER, OUTLINE, Theme.NAVY);
    result.borderSize = 3;
    add(result);
    return result;
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    // A few frames between steps, so the screen shows what is being done.
    if (++wait < 4) return;
    wait = 0;

    if (done >= steps.length)
    {
      FlxG.save.data.setupVersion = Constants.ENGINE_VERSION;
      FlxG.save.flush();
      done = 0;
      steps = [];
      FlxG.switchState(() -> new TitleState());
      return;
    }
    if (steps.length == 0) return;

    try
    {
      steps[done].run();
    }
    catch (e:Dynamic)
    {
      trace('[SETUP] ${steps[done].label} failed: $e');
    }

    done++;
    bar.scale.x = BAR_WIDTH * done / steps.length;
    percent.text = '${Std.int(100 * done / steps.length)}%';
    status.text = done < steps.length ? steps[done].label : 'Ready';
  }
}
