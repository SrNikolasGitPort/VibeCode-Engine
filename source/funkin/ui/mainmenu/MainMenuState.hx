package funkin.ui.mainmenu;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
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
  var open:Void->Void;
}

class MainMenuState extends MusicBeatState
{
  static var rememberedSelectedIndex:Int = 0;

  final overrideMusic:Bool;

  var entries:Array<MenuEntry> = [];
  var labels:Array<AtlasText> = [];
  var background:MenuBackground;
  var marker:FlxSprite;
  var description:FlxText;
  var logo:AtlasText;
  var time:Float = 0;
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
        color: Theme.BABY_BLUE,
        open: () -> FlxG.switchState(() -> new StoryMenuState())
      },
      {
        name: 'Freeplay',
        description: 'Pick any song.',
        color: Theme.AQUA,
        open: () -> FlxG.switchState(() -> new SongSelectState())
      },
      {
        name: 'Mods',
        description: 'Turn mods on or off and change their settings.',
        color: Theme.AQUA,
        open: () -> FlxG.switchState(() -> new funkin.ui.mods.ModsState())
      },
      {
        name: 'Options',
        description: 'Gameplay, graphics and controls.',
        color: Theme.PERIWINKLE,
        open: () -> FlxG.switchState(() -> new funkin.ui.options.OptionsState())
      },
      {
        name: 'Credits',
        description: 'Who made the game.',
        color: Theme.SKY,
        open: () -> FlxG.switchState(() -> new funkin.ui.credits.CreditsState())
      }
    ];

    background = new MenuBackground(entries[0].color);
    add(background);

    var panel = new FlxSprite().makeGraphic(1, 1, Theme.NAVY);
    panel.scale.set(620, FlxG.height);
    panel.updateHitbox();
    panel.alpha = 0.55;
    add(panel);

    marker = new FlxSprite().makeGraphic(1, 1, Theme.BABY_BLUE);
    marker.scale.set(14, 80);
    marker.updateHitbox();
    add(marker);

    for (index => entry in entries)
    {
      // Each entry starts further out, so they arrive one after the other.
      var label = new AtlasText(-500 - index * 260, 170 + index * 115, entry.name, AtlasFont.BOLD);
      labels.push(label);
      add(label);
    }

    logo = new AtlasText(0, 50, 'VibeCode', AtlasFont.BOLD);
    logo.x = FlxG.width - logo.width - 70;
    add(logo);

    var subtitle = new FlxText(FlxG.width - 470, 130, 400, 'ENGINE ${Constants.ENGINE_VERSION}', 32);
    subtitle.setFormat(Paths.font('vcr.ttf'), 32, FlxColor.WHITE, RIGHT, OUTLINE, FlxColor.BLACK);
    add(subtitle);

    description = new FlxText(640, FlxG.height - 62, FlxG.width - 670, '', 28);
    description.setFormat(Paths.font('vcr.ttf'), 28, FlxColor.WHITE, RIGHT);
    add(description);

    select(rememberedSelectedIndex, true);

    #if FEATURE_TOUCH_CONTROLS
    addBackButton(FlxG.width - 230, FlxG.height - 280, FlxColor.WHITE, goBack, 1.0);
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
    background.changeColor(entries[selected].color);
    description.text = entries[selected].description;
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
    logo.y = 50 + Math.sin(time * 2) * 8;
    marker.alpha = 0.75 + Math.sin(time * 6) * 0.25;

    for (index => label in labels)
    {
      var active:Bool = index == selected;
      label.x = MathUtil.smoothLerpPrecision(label.x, active ? 120 : 80, elapsed, 0.2);
      label.alpha = active ? 1 : 0.55;
      if (active) marker.setPosition(60, label.y - 6);
    }

    if (leaving || subState != null) return;

    if (controls.UI_UP_P) select(selected - 1);
    if (controls.UI_DOWN_P) select(selected + 1);
    if (FlxG.mouse.wheel != 0) select(selected - FlxG.mouse.wheel);

    if (controls.ACCEPT_P)
    {
      accept();
      return;
    }

    if (TouchUtil.justReleased)
    {
      for (index => label in labels)
      {
        if (TouchUtil.touch.x < 620 && TouchUtil.touch.y > label.y - 20 && TouchUtil.touch.y < label.y + 90)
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
