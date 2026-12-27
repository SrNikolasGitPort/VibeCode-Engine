package funkin.psych;

import backend.ClientPrefs;
import backend.Controls;
import backend.Difficulty;
import backend.Highscore;
import backend.Mods;
import backend.Paths;
import backend.Song;
import backend.WeekData;
import funkin.GameplayPreferences;
import funkin.ui.freeplay.SongSelectState;
#if LUA_ALLOWED
import llua.Lua;
#end
import states.LoadingState;
import states.PlayState;

/**
 * A song that comes from a Psych Engine mod.
 */
typedef PsychSong =
{
  var name:String;
  var mod:String;
  var week:Int;
  var difficulties:Array<String>;
}

/**
 * The door between the engine and the Psych Engine gameplay.
 */
@:nullSafety(Off)
class PsychLauncher
{
  static var initialized:Bool = false;

  static function init():Void
  {
    if (initialized) return;
    initialized = true;

    #if android
    if (funkin.external.android.StorageUtil.hasAccess()) Paths.modsRoot = '${funkin.external.android.StorageUtil.rootFolder}/mods/';
    #end

    #if LUA_ALLOWED
    Lua.set_callbacks_function(cpp.Callable.fromStaticFunction(psychlua.CallbackHandler.call));
    #end
    Controls.instance = new Controls();
    ClientPrefs.loadDefaultKeys();
    Highscore.load();
  }

  /**
   * Every song of every Psych mod in the mods folder.
   */
  public static function listSongs():Array<PsychSong>
  {
    init();
    engines.ModImport.refresh(Paths.mods());
    funkin.modding.ModList.matchImports();
    Mods.updatedOnState = false;
    Mods.pushGlobalMods();
    WeekData.reloadWeekFiles(false);

    var songs:Array<PsychSong> = [];
    for (index => weekName in WeekData.weeksList)
    {
      var week:WeekData = WeekData.weeksLoaded.get(weekName);
      if (week == null || week.folder == null || week.folder == '') continue;

      // One broken mod should not take the whole freeplay down.
      try
      {
        WeekData.setDirectoryFromWeek(week);
        PlayState.storyWeek = index;
        Difficulty.loadFromWeek(week);

        for (song in week.songs)
        {
          songs.push({name: song[0], mod: week.folder, week: index, difficulties: Difficulty.list.copy()});
        }
      }
      catch (e)
      {
        trace('[PSYCH] Could not read week $weekName of ${week.folder}: ${e.message}');
      }
    }

    Mods.currentModDirectory = '';
    return songs;
  }

  public static function play(song:PsychSong, difficulty:Int):Void
  {
    init();
    applyPreferences();

    var week:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[song.week]);
    WeekData.setDirectoryFromWeek(week);
    PlayState.storyWeek = song.week;
    Difficulty.loadFromWeek(week);

    var path:String = Paths.formatToSongPath(song.name);
    if (song.mod.endsWith(engines.ModImport.SUFFIX)) engines.ModImport.prepare(Paths.mods(song.mod), song.name);
    Song.loadFromJson(Highscore.formatSong(path, difficulty), path);
    PlayState.isStoryMode = false;
    PlayState.storyDifficulty = difficulty;

    FlxG.sound.music?.stop();
    LoadingState.prepareToSong();
    LoadingState.loadAndSwitchState(new PlayState());
  }

  static function applyPreferences():Void
  {
    ClientPrefs.data.downScroll = Preferences.downscroll;
    ClientPrefs.data.middleScroll = GameplayPreferences.middlescroll;
    ClientPrefs.data.ghostTapping = GameplayPreferences.ghostTapping != 'Off';
    ClientPrefs.data.shaders = GameplayPreferences.shaders;
    ClientPrefs.data.splashAlpha = GameplayPreferences.noteSplashes ? GameplayPreferences.noteSplashOpacity / 100 : 0;
    ClientPrefs.data.hitsoundVolume = GameplayPreferences.hitSoundVolume / 100;
    ClientPrefs.data.framerate = Preferences.framerate;
    ClientPrefs.data.gameplaySettings.set('botplay', GameplayPreferences.botplay);
    ClientPrefs.data.gameplaySettings.set('scrollspeed', GameplayPreferences.scrollSpeed);
    ClientPrefs.data.gameplaySettings.set('songspeed', GameplayPreferences.songSpeed);
  }

  /**
   * Back to the engine's freeplay.
   */
  public static function leave():Void
  {
    Mods.currentModDirectory = '';
    FlxG.sound.music?.stop();
    FlxG.switchState(() -> new SongSelectState());
  }
}
