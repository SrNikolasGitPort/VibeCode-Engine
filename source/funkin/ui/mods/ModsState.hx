package funkin.ui.mods;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.audio.FunkinSound;
import funkin.modding.ModList;
import funkin.modding.PolymodHandler;
import funkin.ui.MenuBackground;
import funkin.ui.Theme;
import funkin.ui.mainmenu.MainMenuState;
import funkin.util.MathUtil;
import funkin.util.SwipeUtil;
import funkin.util.TouchUtil;
#if FEATURE_TOUCH_CONTROLS
import funkin.mobile.ui.FunkinBackButton;
#end

private typedef ModRow =
{
  var info:ModInfo;
  var enabled:Bool;
  var box:FlxSprite;
  var name:FlxText;
  var state:FlxText;
}

/**
 * Turns mods on and off, and opens their settings.
 */
class ModsState extends MusicBeatState
{
  static inline final ROW_WIDTH:Int = 620;
  static inline final ROW_SPACING:Int = 76;

  static var rememberedRow:Int = 0;

  var rows:Array<ModRow> = [];
  var selected:Int = 0;
  var scroll:Float = 0;
  var changed:Bool = false;
  var leaving:Bool = false;

  var titleText:FlxText;
  var engineText:FlxText;
  var descriptionText:FlxText;
  var toggleButton:FlxText;
  var settingsButton:FlxText;

  override function create():Void
  {
    persistentUpdate = false;
    add(new MenuBackground(Theme.AQUA));

    for (folder in ModList.folders())
    {
      var info:ModInfo = ModList.info(folder);
      var box = new FlxSprite().makeGraphic(ROW_WIDTH, 68, FlxColor.WHITE);
      var name = makeText(0, 0, ROW_WIDTH - 130, info.title, 32);
      name.wordWrap = false;
      var state = makeText(0, 0, 100, '', 32);
      state.alignment = RIGHT;
      add(box);
      add(name);
      add(state);
      rows.push(
        {
          info: info,
          enabled: ModList.isEnabled(folder),
          box: box,
          name: name,
          state: state
        });
    }

    var header = makeText(40, 30, 600, 'MODS', 56);
    add(header);

    var panel = new FlxSprite(FlxG.width - 540, 120).makeGraphic(500, 390, Theme.NAVY);
    panel.alpha = 0.75;
    add(panel);

    titleText = makeText(panel.x + 20, 140, 460, '', 34);
    engineText = makeText(panel.x + 20, 224, 460, '', 24);
    engineText.color = Theme.BABY_BLUE;
    descriptionText = makeText(panel.x + 20, 266, 460, '', 22);
    add(titleText);
    add(engineText);
    add(descriptionText);

    toggleButton = makeButton(panel.x + 20, 440, 220);
    settingsButton = makeButton(panel.x + 260, 440, 220);
    settingsButton.text = 'SETTINGS';
    add(toggleButton);
    add(settingsButton);

    if (rows.length == 0)
    {
      titleText.text = 'No mods yet';
      descriptionText.text = 'Put each mod in its own folder inside:\n${ModList.root}';
      toggleButton.visible = settingsButton.visible = false;
    }

    #if FEATURE_TOUCH_CONTROLS
    add(new FunkinBackButton(FlxG.width - 230, FlxG.height - 200, FlxColor.WHITE, goBack, 1.0));
    #end

    select(rememberedRow);
    scroll = selected;

    super.create();
  }

  function makeText(x:Float, y:Float, width:Float, text:String, size:Int):FlxText
  {
    var result = new FlxText(x, y, width, text, size);
    result.setFormat(Paths.font('vcr.ttf'), size, FlxColor.WHITE, LEFT, OUTLINE, FlxColor.BLACK);
    return result;
  }

  function makeButton(x:Float, y:Float, width:Float):FlxText
  {
    var result = makeText(x, y, width, '', 30);
    result.alignment = CENTER;
    result.textField.background = true;
    result.textField.backgroundColor = 0x2D4A7A;
    return result;
  }

  function select(index:Int):Void
  {
    if (rows.length == 0) return;

    selected = (index + rows.length) % rows.length;
    rememberedRow = selected;
    refresh();
  }

  function refresh():Void
  {
    for (index => row in rows)
    {
      row.state.text = row.enabled ? 'ON' : 'OFF';
      row.state.color = row.enabled ? 0xFF7CFFB0 : 0xFFFF7A8A;
      row.box.color = index == selected ? Theme.BABY_BLUE : Theme.NAVY;
    }

    var current:ModRow = rows[selected];
    titleText.text = current.info.title;
    engineText.text = '${current.info.engine} MOD';
    descriptionText.text = current.info.description;
    toggleButton.text = current.enabled ? 'DISABLE' : 'ENABLE';
    settingsButton.visible = current.info.settings.length > 0;
  }

  function toggle():Void
  {
    var row:ModRow = rows[selected];
    row.enabled = !row.enabled;
    changed = true;
    ModList.setEnabled(row.info.folder, row.enabled);
    FunkinSound.playOnce(Paths.sound(row.enabled ? 'confirmMenu' : 'cancelMenu'), 0.6);
    refresh();
  }

  function openSettings():Void
  {
    var info:ModInfo = rows[selected].info;
    if (info.settings.length == 0) return;

    FunkinSound.playOnce(Paths.sound('confirmMenu'), 0.6);
    openSubState(new ModSettingsSubState(info));
  }

  function goBack():Void
  {
    if (leaving) return;
    leaving = true;
    FunkinSound.playOnce(Paths.sound('cancelMenu'));
    // Loads the game again with the new set of mods.
    if (changed) PolymodHandler.forceReloadAssets();
    FlxG.switchState(() -> new MainMenuState());
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);
    Conductor.instance.update();

    scroll = MathUtil.smoothLerpPrecision(scroll, selected, elapsed, 0.25);
    for (index => row in rows)
    {
      var y:Float = FlxG.height / 2 - 34 + (index - scroll) * ROW_SPACING;
      row.box.visible = row.name.visible = row.state.visible = y > 100 && y < FlxG.height - 60;
      row.box.setPosition(40, y);
      row.box.alpha = index == selected ? 0.9 : 0.55;
      row.name.setPosition(56, y + 16);
      row.state.setPosition(40 + ROW_WIDTH - 116, y + 16);
    }

    if (leaving) return;
    if (controls.BACK_P)
    {
      goBack();
      return;
    }
    if (rows.length == 0) return;

    if (controls.UI_UP_P || SwipeUtil.justSwipedDown) select(selected - 1);
    if (controls.UI_DOWN_P || SwipeUtil.justSwipedUp) select(selected + 1);
    if (FlxG.mouse.wheel != 0) select(selected - FlxG.mouse.wheel);

    if (controls.ACCEPT_P) toggle();
    else if (controls.UI_RIGHT_P) openSettings();
    else if (TouchUtil.justReleased && !SwipeUtil.justSwipedAny) tap();
  }

  function tap():Void
  {
    if (TouchUtil.overlaps(toggleButton)) toggle();
    else if (settingsButton.visible && TouchUtil.overlaps(settingsButton)) openSettings();
    else
    {
      for (index => row in rows)
      {
        if (!row.box.visible || !TouchUtil.overlaps(row.box)) continue;

        if (index == selected) toggle();
        else
          select(index);
        return;
      }
    }
  }
}
