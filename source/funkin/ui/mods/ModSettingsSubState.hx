package funkin.ui.mods;

import flixel.FlxSprite;
import flixel.input.keyboard.FlxKey;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.audio.FunkinSound;
import funkin.modding.ModList.ModInfo;
import funkin.ui.Theme;
import funkin.util.SwipeUtil;
import funkin.util.TouchUtil;
#if FEATURE_TOUCH_CONTROLS
import funkin.mobile.ui.FunkinBackButton;
#end

/**
 * The options a Psych mod declares in `data/settings.json`.
 * Saved where the mod's scripts read them with `getModSetting`.
 */
class ModSettingsSubState extends MusicBeatSubState
{
  static inline final ROW_SPACING:Int = 56;

  var info:ModInfo;
  var values:Map<String, Dynamic>;
  var labels:Array<FlxText> = [];
  var descriptionText:FlxText;
  var selected:Int = 0;
  var waitingForKey:Bool = false;

  public function new(info:ModInfo)
  {
    super();
    this.info = info;
  }

  override function create():Void
  {
    super.create();

    if (FlxG.save.data.modSettings == null) FlxG.save.data.modSettings = new Map<String, Dynamic>();
    var saved:Map<String, Dynamic> = FlxG.save.data.modSettings;
    values = saved.get(info.folder) ?? new Map<String, Dynamic>();
    for (option in info.settings)
    {
      if (!values.exists(option.save)) values.set(option.save, defaultOf(option));
    }

    var back = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, Theme.NAVY);
    back.alpha = 0.96;
    add(back);

    var header = makeText(40, 30, info.title, 42);
    add(header);

    for (index in 0...info.settings.length)
    {
      var label = makeText(60, 0, '', 30);
      labels.push(label);
      add(label);
    }

    descriptionText = makeText(40, FlxG.height - 90, '', 22);
    add(descriptionText);

    #if FEATURE_TOUCH_CONTROLS
    add(new FunkinBackButton(FlxG.width - 230, FlxG.height - 200, FlxColor.WHITE, leave, 1.0));
    #end

    refresh();
  }

  function makeText(x:Float, y:Float, text:String, size:Int):FlxText
  {
    var result = new FlxText(x, y, FlxG.width - x - 260, text, size);
    result.setFormat(Paths.font('vcr.ttf'), size, FlxColor.WHITE, LEFT, OUTLINE, FlxColor.BLACK);
    return result;
  }

  static function typeOf(option:Dynamic):String
  {
    return switch (Std.string(option.type).toLowerCase().trim())
    {
      case 'int' | 'integer': 'int';
      case 'float' | 'fl': 'float';
      case 'percent': 'percent';
      case 'string' | 'str': 'string';
      case 'keybind' | 'key': 'key';
      default: 'bool';
    }
  }

  static function defaultOf(option:Dynamic):Dynamic
  {
    var type:String = typeOf(option);
    if (type == 'key') return {keyboard: option.keyboard ?? 'NONE', gamepad: option.gamepad ?? 'NONE'};
    if (option.value != null) return option.value;

    return switch (type)
    {
      case 'int' | 'float': option.min ?? 0;
      case 'percent': 1;
      case 'string': option.options != null ? option.options[0] : '';
      default: false;
    }
  }

  function change(direction:Int):Void
  {
    var option:Dynamic = info.settings[selected];
    var value:Dynamic = values.get(option.save);
    var type:String = typeOf(option);

    switch (type)
    {
      case 'bool':
        value = value != true;
      case 'string':
        var choices:Array<String> = option.options ?? [];
        if (choices.length == 0) return;
        value = choices[(choices.indexOf(value) + direction + choices.length) % choices.length];
      case 'int' | 'float' | 'percent':
        var step:Float = option.step ?? (type == 'int' ? 1 : (type == 'percent' ? 0.05 : 0.1));
        var min:Float = option.min ?? (type == 'percent' ? 0 : -999999);
        var max:Float = option.max ?? (type == 'percent' ? 1 : 999999);
        var number:Float = Math.min(Math.max((value : Float) + step * direction, min), max);
        value = type == 'int' ? (Math.round(number) : Dynamic) : (Math.round(number * 1000) / 1000 : Dynamic);
      default:
        waitingForKey = true;
        refresh();
        return;
    }

    values.set(option.save, value);
    FunkinSound.playOnce(Paths.sound('scrollMenu'), 0.4);
    refresh();
  }

  function refresh():Void
  {
    var first:Int = Std.int(Math.max(0, Math.min(selected - 4, info.settings.length - 9)));

    for (index => label in labels)
    {
      var option:Dynamic = info.settings[index];
      var value:Dynamic = values.get(option.save);
      var shown:String = switch (typeOf(option))
      {
        case 'bool': value == true ? 'ON' : 'OFF';
        case 'percent': '${Math.round((value : Float) * 100)}%';
        case 'key': waitingForKey && index == selected ? 'PRESS A KEY' : Std.string(value.keyboard);
        default: Std.string(value);
      }

      label.text = '${option.name ?? option.save}:  < $shown >';
      label.color = index == selected ? Theme.BABY_BLUE : FlxColor.WHITE;
      label.y = 110 + (index - first) * ROW_SPACING;
      label.visible = index >= first && index < first + 9;
    }

    descriptionText.text = info.settings[selected].description ?? '';
  }

  function select(index:Int):Void
  {
    selected = (index + info.settings.length) % info.settings.length;
    FunkinSound.playOnce(Paths.sound('scrollMenu'), 0.4);
    refresh();
  }

  function leave():Void
  {
    var saved:Map<String, Dynamic> = FlxG.save.data.modSettings;
    saved.set(info.folder, values);
    FlxG.save.flush();
    FunkinSound.playOnce(Paths.sound('cancelMenu'));
    close();
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    if (waitingForKey)
    {
      var key:FlxKey = FlxG.keys.firstJustPressed();
      if (key == NONE && !TouchUtil.justReleased) return;

      var bind:Dynamic = values.get(info.settings[selected].save);
      if (key != NONE && key != ESCAPE) bind.keyboard = key.toString();
      waitingForKey = false;
      refresh();
      return;
    }

    if (controls.BACK_P) leave();
    else if (controls.UI_UP_P || SwipeUtil.justSwipedDown) select(selected - 1);
    else if (controls.UI_DOWN_P || SwipeUtil.justSwipedUp) select(selected + 1);
    else if (controls.UI_LEFT_P) change(-1);
    else if (controls.UI_RIGHT_P || controls.ACCEPT_P) change(1);
    else if (TouchUtil.justReleased && !SwipeUtil.justSwipedAny) tap();
  }

  function tap():Void
  {
    for (index => label in labels)
    {
      if (!label.visible || !TouchUtil.overlaps(label)) continue;

      // First tap picks the row. After that the left half lowers and the right half raises.
      if (index != selected) select(index);
      else
        change(TouchUtil.touch.x < FlxG.width / 3 ? -1 : 1);
      return;
    }
  }
}
