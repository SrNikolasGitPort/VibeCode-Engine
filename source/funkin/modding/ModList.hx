package funkin.modding;

import haxe.io.Path;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

typedef ModInfo =
{
  var folder:String;
  var title:String;
  var description:String;
  var engine:String;
  var settings:Array<Dynamic>;
}

/**
 * Which mods are turned on.
 *
 * The list lives in `modsList.txt`, the same file Psych Engine uses, so both
 * gameplay paths and Polymod agree on it.
 */
@:access(funkin.modding.PolymodHandler)
class ModList
{
  static inline final FILE:String = 'modsList.txt';

  public static var root(get, never):String;

  static function get_root():String
    return PolymodHandler.MOD_FOLDER;

  /**
   * Every mod in the mods folder, without the copies made of imported ones.
   */
  public static function folders():Array<String>
  {
    var found:Array<String> = [];
    #if sys
    if (!FileSystem.exists(root)) return found;
    for (folder in FileSystem.readDirectory(root))
    {
      if (folder.endsWith(engines.ModImport.SUFFIX) || backend.Mods.ignoreModFolders.contains(folder.toLowerCase())) continue;
      if (FileSystem.isDirectory('$root/$folder')) found.push(folder);
    }
    found.sort((a, b) -> a.toLowerCase() < b.toLowerCase() ? -1 : 1);
    #end
    return found;
  }

  public static function isEnabled(folder:String):Bool
    return read().get(folder) != false;

  public static function setEnabled(folder:String, enabled:Bool):Void
  {
    var list:Map<String, Bool> = read();
    var order:Array<String> = names();

    for (name in [folder, folder + engines.ModImport.SUFFIX])
    {
      var isCopy:Bool = name != folder;
      #if sys
      if (isCopy && !FileSystem.exists('$root/$name')) continue;
      #end
      if (!order.contains(name)) order.push(name);
      list.set(name, enabled);
    }
    write(order, list);
  }

  /**
   * Turns off the generated copy of every mod that is turned off.
   */
  public static function matchImports():Void
  {
    for (folder in folders())
    {
      if (!isEnabled(folder)) setEnabled(folder, false);
    }
  }

  static function lines():Array<String>
  {
    #if sys
    if (FileSystem.exists(FILE)) return [for (line in File.getContent(FILE).split('\n')) if (line.trim() != '') line.trim()];
    #end
    return [];
  }

  static function names():Array<String>
    return [for (line in lines()) line.split('|')[0]];

  static function read():Map<String, Bool>
  {
    var list:Map<String, Bool> = [];
    for (line in lines())
    {
      var parts:Array<String> = line.split('|');
      list.set(parts[0], parts[1] == '1');
    }
    return list;
  }

  static function write(order:Array<String>, list:Map<String, Bool>):Void
  {
    #if sys
    File.saveContent(FILE, [for (name in order) '$name|${list.get(name) == false ? 0 : 1}'].join('\n'));
    #end
  }

  public static function info(folder:String):ModInfo
  {
    var path:String = Path.join([root, folder]);
    var result:ModInfo =
      {
        folder: folder,
        title: folder,
        description: 'No description.',
        engine: 'PSYCH',
        settings: []
      };

    #if sys
    if (engines.LeatherImport.matches(path)) result.engine = 'LEATHER';
    else if (engines.CodenameImport.matches(path)) result.engine = 'CODENAME';
    else if (FileSystem.exists('$path/_polymod_meta.json')) result.engine = 'V-SLICE';

    var pack:Dynamic = readJson('$path/pack.json') ?? readJson('$path/_polymod_meta.json');
    if (pack != null)
    {
      result.title = pack.name ?? pack.title ?? folder;
      result.description = pack.description ?? result.description;
    }

    var settings:Dynamic = readJson('$path/data/settings.json');
    if (Std.isOfType(settings, Array)) result.settings = [for (option in (settings : Array<Dynamic>)) if (option?.save != null) option];
    #end

    return result;
  }

  /**
   * Mods often have comments or stray commas in their files, so read them loosely.
   */
  static function readJson(path:String):Null<Dynamic>
  {
    #if sys
    if (!FileSystem.exists(path)) return null;
    try
    {
      return tjson.TJSON.parse(File.getContent(path));
    }
    catch (e:Dynamic)
    {
      trace('[MODS] Could not read $path: $e');
    }
    #end
    return null;
  }
}
