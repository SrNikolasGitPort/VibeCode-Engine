package funkin.ui.freeplay;

import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import funkin.audio.FunkinSound;
import funkin.data.song.SongRegistry;
import funkin.data.story.level.LevelRegistry;
import funkin.play.PlayStatePlaylist;
import funkin.play.song.Song;
import funkin.save.Save;
import funkin.ui.AtlasText;
import funkin.ui.MenuBackground;
import funkin.ui.PixelatedIcon;
import funkin.ui.mainmenu.MainMenuState;
import funkin.ui.transition.LoadingState;
import funkin.ui.transition.stickers.StickerSubState;
import funkin.util.MathUtil;
import funkin.util.SwipeUtil;
import funkin.util.TouchUtil;
#if FEATURE_TOUCH_CONTROLS
import funkin.mobile.ui.FunkinBackButton;
#end

private typedef SongRow =
{
  var ?song:Song;
  var ?psych:funkin.psych.PsychLauncher.PsychSong;
  var variation:String;
  var levelId:Null<String>;
  var name:String;
  var difficulties:Array<String>;
  var color:FlxColor;
  var label:AtlasText;
  var icon:PixelatedIcon;
}

/**
 * Song list in the style of Psych Engine's freeplay.
 */
class SongSelectState extends MusicBeatState
{
  static final COLORS:Array<FlxColor> = [0xFF89CFF0, 0xFFA6C6F5, 0xFF92DDE6, 0xFFB8E3FA, 0xFF7FB9EA, 0xFF9FD8D0, 0xFFB4BEF2];
  static final SPACING:Float = 150;

  static var rememberedRow:Int = 0;
  static var rememberedDifficulty:String = Constants.DEFAULT_DIFFICULTY;

  var rows:Array<SongRow> = [];
  var background:MenuBackground;
  var scoreText:FlxText;
  var difficultyText:FlxText;
  var selected:Int = 0;
  var scroll:Float = 0;
  var leaving:Bool = false;
  var stickers:Null<StickerSubState>;

  public function new(?stickers:StickerSubState)
  {
    super();
    this.stickers = stickers;
  }

  override function create():Void
  {
    persistentUpdate = true;
    FlxG.cameras.reset(new funkin.graphics.FunkinCamera('songSelect'));

    if (FlxG.sound.music == null || !FlxG.sound.music.playing)
    {
      FunkinSound.playMusic('freakyMenu', {overrideExisting: true, restartTrack: false, persist: true});
    }

    background = new MenuBackground();
    add(background);

    collectSongs();
    collectPsychSongs();

    var scoreBox = new FlxSprite(FlxG.width - 480, 0).makeGraphic(480, 112, FlxColor.BLACK);
    scoreBox.alpha = 0.6;
    add(scoreBox);

    scoreText = new FlxText(FlxG.width - 470, 10, 460, '', 32);
    scoreText.setFormat(Paths.font('vcr.ttf'), 30, FlxColor.WHITE, RIGHT);
    add(scoreText);

    difficultyText = new FlxText(FlxG.width - 470, 70, 460, '', 28);
    difficultyText.setFormat(Paths.font('vcr.ttf'), 28, FlxColor.WHITE, RIGHT);
    add(difficultyText);

    var hint = new FlxText(0, FlxG.height - 46, FlxG.width - 20,
      #if mobile 'Swipe to browse, sideways for difficulty, tap the song to play' #else 'SPACE to preview, LEFT/RIGHT for difficulty, ENTER to play' #end,
      20);
    hint.setFormat(Paths.font('vcr.ttf'), 20, FlxColor.WHITE, RIGHT);
    add(hint);

    #if FEATURE_TOUCH_CONTROLS
    var backButton:FunkinBackButton = new FunkinBackButton(FlxG.width - 230, FlxG.height - 250, FlxColor.WHITE, goBack, 1.0);
    add(backButton);
    #end

    select(rememberedRow, true);
    // Start a few rows away so the list slides into place.
    scroll = selected - 3;

    super.create();

    if (stickers != null)
    {
      openSubState(stickers);
      stickers.degenStickers();
      stickers = null;
    }
  }

  function collectSongs():Void
  {
    var added:Map<String, Bool> = [];
    var colorIndex:Int = 0;

    for (levelId in LevelRegistry.instance.listSortedLevelIds())
    {
      var level = LevelRegistry.instance.fetchEntry(levelId);
      if (level == null || !level.isVisible()) continue;

      var color:FlxColor = COLORS[colorIndex++ % COLORS.length];
      for (songId in level.getSongs())
      {
        added.set(songId, true);
        addSong(songId, levelId, color);
      }
    }

    var others:Array<String> = SongRegistry.instance.listEntryIds();
    others.sort((a, b) -> a < b ? -1 : 1);
    for (songId in others)
    {
      if (!added.exists(songId)) addSong(songId, null, funkin.ui.Theme.BABY_BLUE);
    }
  }

  function addSong(songId:String, levelId:Null<String>, color:FlxColor):Void
  {
    var song:Null<Song> = SongRegistry.instance.fetchEntry(songId);
    if (song == null) return;

    var variations:Array<String> = [Constants.DEFAULT_VARIATION];
    for (variation in song.variations)
    {
      if (!variations.contains(variation)) variations.push(variation);
    }

    for (variation in variations)
    {
      var difficulties:Array<String> = song.listDifficulties(variation, [variation]);
      if (difficulties.length == 0) continue;

      var data = song.getDifficulty(difficulties[0], variation);
      if (data == null) continue;

      var name:String = data.songName;
      if (variation != Constants.DEFAULT_VARIATION) name += ' (${variation})';

      var label = new AtlasText(0, 0, name, AtlasFont.BOLD);
      var icon = new PixelatedIcon(0, 0);
      icon.setCharacter(data.characters?.opponent ?? 'dad');
      add(label);
      add(icon);

      rows.push({
        song: song,
        variation: variation,
        levelId: levelId,
        name: name,
        difficulties: difficulties,
        color: color,
        label: label,
        icon: icon
      });
    }
  }

  function collectPsychSongs():Void
  {
    for (psych in funkin.psych.PsychLauncher.listSongs())
    {
      var label = new AtlasText(0, 0, psych.name, AtlasFont.BOLD);
      var icon = new PixelatedIcon(0, 0);
      icon.visible = false;
      add(label);
      add(icon);

      rows.push({
        psych: psych,
        variation: Constants.DEFAULT_VARIATION,
        levelId: null,
        name: psych.name,
        difficulties: psych.difficulties,
        color: funkin.ui.Theme.DEEP,
        label: label,
        icon: icon
      });
    }
  }

  function select(index:Int, instant:Bool = false):Void
  {
    if (rows.length == 0) return;

    selected = (index + rows.length) % rows.length;
    rememberedRow = selected;
    background.changeColor(rows[selected].color);
    if (!instant) FunkinSound.playOnce(Paths.sound('scrollMenu'), 0.5);
    refreshInfo();
  }

  function changeDifficulty(change:Int):Void
  {
    var list:Array<String> = rows[selected].difficulties;
    var index:Int = list.indexOf(currentDifficulty());
    rememberedDifficulty = list[(index + change + list.length) % list.length];
    FunkinSound.playOnce(Paths.sound('scrollMenu'), 0.3);
    refreshInfo();
  }

  function currentDifficulty():String
  {
    var list:Array<String> = rows[selected].difficulties;
    if (list.contains(rememberedDifficulty)) return rememberedDifficulty;
    return list.contains(Constants.DEFAULT_DIFFICULTY) ? Constants.DEFAULT_DIFFICULTY : list[0];
  }

  function refreshInfo():Void
  {
    var row:SongRow = rows[selected];
    var difficulty:String = currentDifficulty();
    if (row.psych != null)
    {
      scoreText.text = 'PSYCH MOD: ${row.psych.mod}';
      difficultyText.text = row.difficulties.length > 1 ? '< ${difficulty.toUpperCase()} >' : difficulty.toUpperCase();
      return;
    }

    var score = Save.instance.getSongScore(row.song.id, difficulty, row.variation);

    var accuracy:String = '-';
    if (score != null && score.tallies.totalNotes > 0)
    {
      var tallies = score.tallies;
      var points:Float = tallies.sick + tallies.good * 0.75 + tallies.bad * 0.5 + tallies.shit * 0.25;
      accuracy = '${Math.round(points / tallies.totalNotes * 10000) / 100}%';
    }

    scoreText.text = 'BEST: ${score?.score ?? 0} ($accuracy)';
    difficultyText.text = row.difficulties.length > 1 ? '< ${difficulty.toUpperCase()} >' : difficulty.toUpperCase();
  }

  function preview():Void
  {
    var row:SongRow = rows[selected];
    var data = row.song?.getDifficulty(currentDifficulty(), row.variation);
    data?.playInst(0.8, '', true);
  }

  function play():Void
  {
    var row:SongRow = rows[selected];
    var difficulty:String = currentDifficulty();
    if (row.psych != null)
    {
      leaving = true;
      FunkinSound.playOnce(Paths.sound('confirmMenu'));
      funkin.psych.PsychLauncher.play(row.psych, row.difficulties.indexOf(difficulty));
      return;
    }

    var data = row.song.getDifficulty(difficulty, row.variation);
    if (data == null) return;

    leaving = true;
    FunkinSound.playOnce(Paths.sound('confirmMenu'));

    PlayStatePlaylist.isStoryMode = false;
    PlayStatePlaylist.campaignId = row.levelId;
    if (row.levelId != null) Paths.setCurrentLevel(row.levelId);

    LoadingState.loadPlayState({
      targetSong: row.song,
      targetDifficulty: difficulty,
      targetVariation: row.variation,
      targetInstrumental: row.song.getBaseInstrumentalId(difficulty, row.variation) ?? '',
      practiceMode: false,
      minimalMode: false
    }, true);
  }

  function goBack():Void
  {
    if (leaving) return;
    leaving = true;
    FunkinSound.playOnce(Paths.sound('cancelMenu'));
    FlxG.switchState(() -> new MainMenuState());
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);
    Conductor.instance.update();

    scroll = MathUtil.smoothLerpPrecision(scroll, selected, elapsed, 0.25);

    for (index => row in rows)
    {
      var offset:Float = index - scroll;
      var onScreen:Bool = Math.abs(offset) < 4;
      row.label.visible = onScreen;
      row.icon.visible = onScreen && row.icon.char != '';
      if (!onScreen) continue;

      var x:Float = 90 + offset * 24;
      var y:Float = FlxG.height / 2 - 40 + offset * SPACING;
      row.label.setPosition(x, y);
      row.icon.setPosition(x + row.label.width - 40, y - 10);
      row.label.alpha = row.icon.alpha = index == selected ? 1 : 0.55;
    }

    if (leaving || subState != null || rows.length == 0) return;

    if (controls.UI_UP_P || SwipeUtil.justSwipedUp) select(selected + (SwipeUtil.justSwipedUp ? 1 : -1));
    else if (controls.UI_DOWN_P || SwipeUtil.justSwipedDown) select(selected + (SwipeUtil.justSwipedDown ? -1 : 1));
    if (FlxG.mouse.wheel != 0) select(selected - FlxG.mouse.wheel);

    if (controls.UI_LEFT_P || SwipeUtil.justSwipedRight) changeDifficulty(-1);
    else if (controls.UI_RIGHT_P || SwipeUtil.justSwipedLeft) changeDifficulty(1);

    if (FlxG.keys.justPressed.SPACE) preview();
    else if (controls.ACCEPT_P) play();
    else if (controls.BACK_P) goBack();
    #if mobile
    else if (TouchUtil.justReleased && !SwipeUtil.justSwipedAny)
    {
      var touchY:Float = TouchUtil.touch.y;
      for (index => row in rows)
      {
        if (!row.label.visible || TouchUtil.touch.x > FlxG.width - 250) continue;
        if (touchY < row.label.y - 20 || touchY > row.label.y + 100) continue;

        if (index == selected) play();
        else
          select(index);
        break;
      }
    }
    #end
  }
}
