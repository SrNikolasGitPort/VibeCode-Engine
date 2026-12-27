package funkin.ui.mainmenu;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxSpriteUtil;
import funkin.audio.FunkinSound;
import funkin.ui.AtlasText;
import funkin.ui.MenuBackground;
import funkin.ui.Theme;
import funkin.ui.freeplay.SongSelectState;
import funkin.ui.story.StoryMenuState;
import funkin.ui.title.TitleState;
import funkin.util.MathUtil;
import funkin.util.TouchUtil;
#if FEATURE_DEBUG_MENU
import funkin.ui.debug.DebugMenuSubState;
#end
#if FEATURE_DISCORD_RPC
import funkin.api.discord.DiscordClient;
#end

private typedef MenuEntry =
{
  var name:String;
  var description:String;
  var color:FlxColor;
  var x:Int;
  var y:Int;
  var width:Int;
  var height:Int;
  var ?icon:String;
  var open:Void->Void;
}

/**
 * The menu entries as tiles. Story Mode and Freeplay get the big ones.
 */
class MainMenuState extends MusicBeatState
{
  static inline final GRID_WIDTH:Int = 1080;

  /** Which tile each direction leads to, in the order of `entries`. */
  static final GO_LEFT:Array<Int> = [0, 0, 0, 2, 4];

  static final GO_RIGHT:Array<Int> = [1, 1, 3, 3, 4];
  static final GO_UP:Array<Int> = [0, 1, 1, 1, 0];
  static final GO_DOWN:Array<Int> = [4, 2, 4, 4, 4];

  static var rememberedSelectedIndex:Int = 0;

  final overrideMusic:Bool;

  var entries:Array<MenuEntry> = [];
  var tiles:Array<MenuTile> = [];
  var background:MenuBackground;
  var logo:AtlasText;
  var time:Float = 0;
  var lastBeat:Int = 0;
  var selected:Int = 0;
  var leaving:Bool = false;

  public function new(overrideMusic:Bool = false)
  {
    super();
    this.overrideMusic = overrideMusic;
  }

  override function create():Void
  {
    #if FEATURE_DISCORD_RPC
    DiscordClient.instance.setPresence({state: "In the Menus", details: null});
    #end

    FlxG.cameras.reset(new funkin.graphics.FunkinCamera('mainMenu'));
    FlxG.keys.enabled = true;
    persistentUpdate = true;

    if (!overrideMusic) playMenuMusic();

    entries = [
      {
        name: 'Story Mode',
        description: 'Play the weeks in order.',
        color: 0xFF3F7FC4,
        x: 0,
        y: 150,
        width: 480,
        height: 420,
        icon: 'dad',
        open: () -> FlxG.switchState(() -> new StoryMenuState())
      },
      {
        name: 'Freeplay',
        description: 'Pick any song, including the ones from your mods.',
        color: 0xFF2F93BD,
        x: 500,
        y: 150,
        width: 580,
        height: 200,
        icon: 'bf',
        open: () -> FlxG.switchState(() -> new SongSelectState())
      },
      {
        name: 'Mods',
        description: 'Turn them on or off.',
        color: 0xFF2E9C9C,
        x: 500,
        y: 370,
        width: 280,
        height: 200,
        open: () -> FlxG.switchState(() -> new funkin.ui.mods.ModsState())
      },
      {
        name: 'Options',
        description: 'Gameplay and controls.',
        color: 0xFF5C6FC4,
        x: 800,
        y: 370,
        width: 280,
        height: 200,
        open: () -> FlxG.switchState(() -> new funkin.ui.options.OptionsState())
      },
      {
        name: 'Credits',
        description: '',
        color: 0xFF2D4A7A,
        x: 0,
        y: 590,
        width: 780,
        height: 72,
        open: () -> FlxG.switchState(() -> new funkin.ui.credits.CreditsState())
      }
    ];

    background = new MenuBackground(entries[0].color);
    add(background);

    var left:Float = (FlxG.width - GRID_WIDTH) / 2;

    logo = new AtlasText(left, 40, 'VibeCode', AtlasFont.BOLD);
    add(logo);

    var subtitle = new FlxText(left + GRID_WIDTH - 400, 80, 400, 'ENGINE ${Constants.ENGINE_VERSION}', 32);
    subtitle.setFormat(Paths.font('vcr.ttf'), 32, FlxColor.WHITE, RIGHT, OUTLINE, Theme.NAVY);
    subtitle.borderSize = 3;
    add(subtitle);

    for (index => entry in entries)
    {
      var tile = new MenuTile(left + entry.x, entry.y, entry.width, entry.height, entry.name, entry.description, entry.color, entry.icon);
      tiles.push(tile);
      add(tile);

      // They come up from below, one after the other.
      tile.y += FlxG.height;
      FlxTween.tween(tile, {y: entry.y}, 0.45, {ease: FlxEase.backOut, startDelay: index * 0.06});
    }

    select(rememberedSelectedIndex, true);

    #if FEATURE_TOUCH_CONTROLS
    addBackButton(FlxG.width - 230, FlxG.height - 140, FlxColor.WHITE, goBack, 1.0);
    #end

    super.create();

    if (leftWatermarkText != null) leftWatermarkText.text = '${Constants.ENGINE_NAME} v${Constants.ENGINE_VERSION} | FNF ${Constants.VERSION}';
  }

  function playMenuMusic():Void
  {
    FunkinSound.playMusic('freakyMenu', {
      overrideExisting: true,
      restartTrack: false,
      persist: true
    });
  }

  function select(index:Int, instant:Bool = false):Void
  {
    selected = (index + entries.length) % entries.length;
    rememberedSelectedIndex = selected;
    background.changeColor(FlxColor.interpolate(entries[selected].color, Theme.BABY_BLUE, 0.6));
    for (number => tile in tiles)
      tile.highlight(number == selected);
    if (!instant) FunkinSound.playOnce(Paths.sound('scrollMenu'), 0.6);
  }

  function accept():Void
  {
    leaving = true;
    FunkinSound.playOnce(Paths.sound('confirmMenu'));
    entries[selected].open();
  }

  function goBack():Void
  {
    if (leaving) return;
    leaving = true;
    FunkinSound.playOnce(Paths.sound('cancelMenu'));
    FlxG.switchState(() -> new TitleState());
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);
    Conductor.instance.update();

    time += elapsed;
    logo.y = 40 + Math.sin(time * 2) * 6;

    var beat:Int = Std.int(Conductor.instance.currentBeat);
    if (beat != lastBeat)
    {
      lastBeat = beat;
      for (tile in tiles)
        tile.bop();
    }

    if (leaving || subState != null) return;

    if (controls.UI_LEFT_P) select(GO_LEFT[selected]);
    if (controls.UI_RIGHT_P) select(GO_RIGHT[selected]);
    if (controls.UI_UP_P) select(GO_UP[selected]);
    if (controls.UI_DOWN_P) select(GO_DOWN[selected]);
    if (FlxG.mouse.wheel != 0) select(selected - FlxG.mouse.wheel);

    if (controls.ACCEPT_P)
    {
      accept();
      return;
    }

    if (TouchUtil.justReleased)
    {
      for (index => tile in tiles)
      {
        if (TouchUtil.overlaps(tile.body))
        {
          select(index);
          accept();
          return;
        }
      }
    }

    #if FEATURE_DEBUG_MENU
    if (controls.DEBUG_MENU)
    {
      persistentUpdate = false;
      FlxG.state.openSubState(new DebugMenuSubState());
    }
    #end

    if (controls.BACK_P) goBack();
  }

  override function closeSubState():Void
  {
    persistentUpdate = true;
    super.closeSubState();
  }
}

private class MenuTile extends FlxSpriteGroup
{
  static inline final EDGE:Int = 8;
  static inline final ICON_SIZE:Int = 150;

  public var body(default, null):FlxSprite;

  var border:FlxSprite;
  var icon:Null<FlxSprite>;
  var iconScale:Float = 1;

  public function new(x:Float, y:Float, width:Int, height:Int, name:String, description:String, color:FlxColor, ?character:String)
  {
    super(x, y);

    border = rounded(-EDGE, -EDGE, width + EDGE * 2, height + EDGE * 2, FlxColor.WHITE);
    add(border);
    body = rounded(0, 0, width, height, color);
    add(body);

    if (character != null)
    {
      iconScale = height > 300 ? 1.7 : 1;
      icon = new FlxSprite(width - ICON_SIZE - (height > 300 ? 130 : 20), height > 300 ? 100 : 20);
      icon.loadGraphic(Paths.image('icons/icon-$character'), true, ICON_SIZE, ICON_SIZE);
      icon.scale.set(iconScale, iconScale);
      add(icon);
    }

    var small:Bool = height < 100;
    var size:Int = small ? 34 : (width > 300 ? 56 : 42);
    var textY:Float = small ? (height - size) / 2 - 2 : height - size - (description.length > 0 ? 64 : 24);

    var title = new FlxText(24, textY, width - 48, name, size);
    title.setFormat(Paths.font('vcr.ttf'), size, FlxColor.WHITE, LEFT, OUTLINE, Theme.NAVY);
    title.borderSize = 3;
    add(title);

    if (description.length == 0) return;
    var hint = new FlxText(26, textY + size + 8, width - 52, description, 18);
    hint.setFormat(Paths.font('vcr.ttf'), 18, FlxColor.WHITE, LEFT, OUTLINE, Theme.NAVY);
    add(hint);
  }

  static function rounded(x:Float, y:Float, width:Int, height:Int, color:FlxColor):FlxSprite
  {
    var sprite = new FlxSprite(x, y).makeGraphic(width, height, FlxColor.TRANSPARENT, true);
    FlxSpriteUtil.drawRoundRect(sprite, 0, 0, width, height, 40, 40, color);
    return sprite;
  }

  public function highlight(active:Bool):Void
  {
    border.visible = active;
    body.alpha = active ? 1 : 0.72;
  }

  /** The character icon jumps with the menu music. */
  public function bop():Void
    icon?.scale.set(iconScale * 1.12, iconScale * 1.12);

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);
    if (icon == null) return;

    var scale:Float = MathUtil.smoothLerpPrecision(icon.scale.x, iconScale, elapsed, 0.25);
    icon.scale.set(scale, scale);
  }
}
