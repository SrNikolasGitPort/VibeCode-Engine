package funkin;

import funkin.save.Save;
import funkin.save.Save.SaveDataGameplayOptions;

@:nullSafety
class GameplayPreferences
{
  public static var ghostTapping(get, set):String;

  static function get_ghostTapping():String
  {
    return Save?.instance?.options?.gameplay?.ghostTapping ?? #if FEATURE_GHOST_TAPPING 'Between Turns' #else 'Off' #end;
  }

  static function set_ghostTapping(value:String):String
  {
    edit().ghostTapping = value;
    Save.system.flush();
    return value;
  }

  public static var botplay(get, set):Bool;

  static function get_botplay():Bool
  {
    return Save?.instance?.options?.gameplay?.botplay ?? false;
  }

  static function set_botplay(value:Bool):Bool
  {
    edit().botplay = value;
    Save.system.flush();
    return value;
  }

  public static var middlescroll(get, set):Bool;

  static function get_middlescroll():Bool
  {
    return Save?.instance?.options?.gameplay?.middlescroll ?? false;
  }

  static function set_middlescroll(value:Bool):Bool
  {
    edit().middlescroll = value;
    Save.system.flush();
    return value;
  }

  public static var opponentNotesOpacity(get, set):Int;

  static function get_opponentNotesOpacity():Int
  {
    return Save?.instance?.options?.gameplay?.opponentNotesOpacity ?? 100;
  }

  static function set_opponentNotesOpacity(value:Int):Int
  {
    edit().opponentNotesOpacity = value;
    Save.system.flush();
    return value;
  }

  public static var hitSoundVolume(get, set):Int;

  static function get_hitSoundVolume():Int
  {
    return Save?.instance?.options?.gameplay?.hitSoundVolume ?? 0;
  }

  static function set_hitSoundVolume(value:Int):Int
  {
    edit().hitSoundVolume = value;
    Save.system.flush();
    return value;
  }

  public static var scrollSpeed(get, set):Float;

  static function get_scrollSpeed():Float
  {
    return Save?.instance?.options?.gameplay?.scrollSpeed ?? 1.0;
  }

  static function set_scrollSpeed(value:Float):Float
  {
    edit().scrollSpeed = value;
    Save.system.flush();
    return value;
  }

  public static var songSpeed(get, set):Float;

  static function get_songSpeed():Float
  {
    return Save?.instance?.options?.gameplay?.songSpeed ?? 1.0;
  }

  static function set_songSpeed(value:Float):Float
  {
    edit().songSpeed = value;
    Save.system.flush();
    return value;
  }

  public static var detailedScore(get, set):Bool;

  static function get_detailedScore():Bool
  {
    return Save?.instance?.options?.gameplay?.detailedScore ?? true;
  }

  static function set_detailedScore(value:Bool):Bool
  {
    edit().detailedScore = value;
    Save.system.flush();
    return value;
  }

  public static var judgementCounter(get, set):Bool;

  static function get_judgementCounter():Bool
  {
    return Save?.instance?.options?.gameplay?.judgementCounter ?? false;
  }

  static function set_judgementCounter(value:Bool):Bool
  {
    edit().judgementCounter = value;
    Save.system.flush();
    return value;
  }

  public static var songTimeBar(get, set):Bool;

  static function get_songTimeBar():Bool
  {
    return Save?.instance?.options?.gameplay?.songTimeBar ?? true;
  }

  static function set_songTimeBar(value:Bool):Bool
  {
    edit().songTimeBar = value;
    Save.system.flush();
    return value;
  }

  public static var noteSplashes(get, set):Bool;

  static function get_noteSplashes():Bool
  {
    return Save?.instance?.options?.gameplay?.noteSplashes ?? true;
  }

  static function set_noteSplashes(value:Bool):Bool
  {
    edit().noteSplashes = value;
    Save.system.flush();
    return value;
  }

  public static var noteSplashOpacity(get, set):Int;

  static function get_noteSplashOpacity():Int
  {
    return Save?.instance?.options?.gameplay?.noteSplashOpacity ?? 100;
  }

  static function set_noteSplashOpacity(value:Int):Int
  {
    edit().noteSplashOpacity = value;
    Save.system.flush();
    return value;
  }

  public static var holdCovers(get, set):Bool;

  static function get_holdCovers():Bool
  {
    return Save?.instance?.options?.gameplay?.holdCovers ?? true;
  }

  static function set_holdCovers(value:Bool):Bool
  {
    edit().holdCovers = value;
    Save.system.flush();
    return value;
  }

  public static var holdCoverOpacity(get, set):Int;

  static function get_holdCoverOpacity():Int
  {
    return Save?.instance?.options?.gameplay?.holdCoverOpacity ?? 100;
  }

  static function set_holdCoverOpacity(value:Int):Int
  {
    edit().holdCoverOpacity = value;
    Save.system.flush();
    return value;
  }

  public static var shaders(get, set):Bool;

  static function get_shaders():Bool
  {
    return Save?.instance?.options?.gameplay?.shaders ?? true;
  }

  static function set_shaders(value:Bool):Bool
  {
    edit().shaders = value;
    Save.system.flush();
    return value;
  }

  public static var playerNoteGlow(get, set):Bool;

  static function get_playerNoteGlow():Bool
  {
    return Save?.instance?.options?.gameplay?.playerNoteGlow ?? true;
  }

  static function set_playerNoteGlow(value:Bool):Bool
  {
    edit().playerNoteGlow = value;
    Save.system.flush();
    return value;
  }

  public static var opponentNoteGlow(get, set):Bool;

  static function get_opponentNoteGlow():Bool
  {
    return Save?.instance?.options?.gameplay?.opponentNoteGlow ?? true;
  }

  static function set_opponentNoteGlow(value:Bool):Bool
  {
    edit().opponentNoteGlow = value;
    Save.system.flush();
    return value;
  }

  public static var hitboxOpacity(get, set):Int;

  static function get_hitboxOpacity():Int
  {
    return Save?.instance?.options?.gameplay?.hitboxOpacity ?? 100;
  }

  static function set_hitboxOpacity(value:Int):Int
  {
    edit().hitboxOpacity = value;
    Save.system.flush();
    return value;
  }

  public static var hitboxInvisible(get, set):Bool;

  static function get_hitboxInvisible():Bool
  {
    return Save?.instance?.options?.gameplay?.hitboxInvisible ?? false;
  }

  static function set_hitboxInvisible(value:Bool):Bool
  {
    edit().hitboxInvisible = value;
    Save.system.flush();
    return value;
  }

  static function edit():SaveDataGameplayOptions
  {
    var options:Null<SaveDataGameplayOptions> = Save.instance.options.gameplay;
    if (options == null)
    {
      options = {};
      Save.instance.options.gameplay = options;
    }
    return options;
  }
}
