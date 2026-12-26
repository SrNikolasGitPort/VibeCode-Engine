package funkin.ui.storage;

#if android
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.external.android.StorageUtil;
import funkin.modding.PolymodHandler;
import funkin.ui.MenuBackground;
import funkin.ui.Theme;

/**
 * Shown on start until the player allows access to the storage.
 * Runs before the game is set up, so it only relies on plain Flixel.
 */
class StoragePermissionState extends FlxState
{
  var button:FlxText;
  var time:Float = 0;
  var checkTimer:Float = 0;

  override function create():Void
  {
    super.create();

    add(new MenuBackground());

    var title = new FlxText(0, 100, FlxG.width, 'STORAGE ACCESS', 56);
    title.setFormat(null, 56, FlxColor.WHITE, CENTER, OUTLINE, Theme.NAVY);
    title.borderSize = 4;
    add(title);

    var body = new FlxText(120, 230, FlxG.width - 240,
      'The engine keeps its mods and assets in the ${StorageUtil.FOLDER_NAME} folder of your phone.\n\nAllow access to files to continue.', 30);
    body.setFormat(null, 30, FlxColor.WHITE, CENTER, OUTLINE, Theme.NAVY);
    body.borderSize = 2;
    add(body);

    button = new FlxText(0, FlxG.height - 200, FlxG.width, 'TAP HERE TO ALLOW', 44);
    button.setFormat(null, 44, Theme.NAVY, CENTER, OUTLINE, FlxColor.WHITE);
    button.borderSize = 4;
    add(button);
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    time += elapsed;
    button.scale.set(1 + Math.sin(time * 4) * 0.04, 1 + Math.sin(time * 4) * 0.04);

    for (touch in FlxG.touches.justReleased())
    {
      if (touch.viewY > button.y - 60)
      {
        StorageUtil.requestAccess();
        break;
      }
    }

    // The answer is given in the system settings, so keep looking for it.
    checkTimer += elapsed;
    if (checkTimer < 0.5) return;
    checkTimer = 0;

    if (StorageUtil.hasAccess())
    {
      PolymodHandler.reloadFromStorage();
      FlxG.switchState(() -> new funkin.InitState());
    }
  }
}
#end
