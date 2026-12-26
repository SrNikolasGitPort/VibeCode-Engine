package funkin;

import funkin.save.Save;
import funkin.save.Save.SaveDataVibeCodeOptions;

/**
 * Options exclusive to VibeCode Engine, stored inside the regular save data.
 * Gameplay options default to how the official game behaves.
 */
@:nullSafety
class VibeCodePreferences
{
  /**
   * `Off`: pressing a key with no note costs health.
   * `Between Turns`: no penalty while it isn't your turn (the official mobile behavior).
   * `On`: never penalized.
   * @default `Off` on desktop, `Between Turns` on mobile
   */
  public static var ghostTapping(get, set):String;

  static function get_ghostTapping():String
  {
    return Save?.instance?.options?.vibecode?.ghostTapping ?? #if FEATURE_GHOST_TAPPING 'Between Turns' #else 'Off' #end;
  }

  static function set_ghostTapping(value:String):String
  {
    edit().ghostTapping = value;
    Save.system.flush();
    return value;
  }

  /**
   * The game plays itself. Scores are not saved.
   * @default `false`
   */
  public static var botplay(get, set):Bool;

  static function get_botplay():Bool
  {
    return Save?.instance?.options?.vibecode?.botplay ?? false;
  }

  static function set_botplay(value:Bool):Bool
  {
    edit().botplay = value;
    Save.system.flush();
    return value;
  }

  /**
   * Centers the player's notes and hides the opponent's.
   * @default `false`
   */
  public static var middlescroll(get, set):Bool;

  static function get_middlescroll():Bool
  {
    return Save?.instance?.options?.vibecode?.middlescroll ?? false;
  }

  static function set_middlescroll(value:Bool):Bool
  {
    edit().middlescroll = value;
    Save.system.flush();
    return value;
  }

  /**
   * Note splashes and hold note covers.
   * @default `true`
   */
  public static var noteSplashes(get, set):Bool;

  static function get_noteSplashes():Bool
  {
    return Save?.instance?.options?.vibecode?.noteSplashes ?? true;
  }

  static function set_noteSplashes(value:Bool):Bool
  {
    edit().noteSplashes = value;
    Save.system.flush();
    return value;
  }

  /**
   * Opacity of the opponent's strumline and notes, from 0 to 100.
   * @default `100`
   */
  public static var opponentNotesOpacity(get, set):Int;

  static function get_opponentNotesOpacity():Int
  {
    return Save?.instance?.options?.vibecode?.opponentNotesOpacity ?? 100;
  }

  static function set_opponentNotesOpacity(value:Int):Int
  {
    edit().opponentNotesOpacity = value;
    Save.system.flush();
    return value;
  }

  /**
   * Volume of the sound played when a note is hit, from 0 (off) to 100.
   * @default `0`
   */
  public static var hitSoundVolume(get, set):Int;

  static function get_hitSoundVolume():Int
  {
    return Save?.instance?.options?.vibecode?.hitSoundVolume ?? 0;
  }

  static function set_hitSoundVolume(value:Int):Int
  {
    edit().hitSoundVolume = value;
    Save.system.flush();
    return value;
  }

  /**
   * Multiplier applied on top of each chart's scroll speed.
   * @default `1.0`
   */
  public static var scrollSpeed(get, set):Float;

  static function get_scrollSpeed():Float
  {
    return Save?.instance?.options?.vibecode?.scrollSpeed ?? 1.0;
  }

  static function set_scrollSpeed(value:Float):Float
  {
    edit().scrollSpeed = value;
    Save.system.flush();
    return value;
  }

  /**
   * Playback rate of the song. Scores are only saved at `1.0`.
   * @default `1.0`
   */
  public static var songSpeed(get, set):Float;

  static function get_songSpeed():Float
  {
    return Save?.instance?.options?.vibecode?.songSpeed ?? 1.0;
  }

  static function set_songSpeed(value:Float):Float
  {
    edit().songSpeed = value;
    Save.system.flush();
    return value;
  }

  /**
   * Shows misses, accuracy and full combo rating next to the score.
   * @default `true`
   */
  public static var detailedScore(get, set):Bool;

  static function get_detailedScore():Bool
  {
    return Save?.instance?.options?.vibecode?.detailedScore ?? true;
  }

  static function set_detailedScore(value:Bool):Bool
  {
    edit().detailedScore = value;
    Save.system.flush();
    return value;
  }

  /**
   * Shows how many of each judgement you got.
   * @default `false`
   */
  public static var judgementCounter(get, set):Bool;

  static function get_judgementCounter():Bool
  {
    return Save?.instance?.options?.vibecode?.judgementCounter ?? false;
  }

  static function set_judgementCounter(value:Bool):Bool
  {
    edit().judgementCounter = value;
    Save.system.flush();
    return value;
  }

  /**
   * Shows a progress bar with the song's elapsed and total time.
   * @default `true`
   */
  public static var songTimeBar(get, set):Bool;

  static function get_songTimeBar():Bool
  {
    return Save?.instance?.options?.vibecode?.songTimeBar ?? true;
  }

  static function set_songTimeBar(value:Bool):Bool
  {
    edit().songTimeBar = value;
    Save.system.flush();
    return value;
  }

  static function edit():SaveDataVibeCodeOptions
  {
    var options:Null<SaveDataVibeCodeOptions> = Save.instance.options.vibecode;
    if (options == null)
    {
      options = {};
      Save.instance.options.vibecode = options;
    }
    return options;
  }
}
