package engines;

import haxe.Json;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;

using StringTools;

/**
 * Turns Leather Engine and Codename Engine mods into mods the gameplay understands.
 *
 * Each one gets a sibling folder ending in `.imported`. The small files (charts,
 * characters, stages) are written right away; images and audio are only copied
 * when a song is first played.
 */
class ModImport
{
  public static inline final SUFFIX:String = '.imported';

  public static function refresh(modsRoot:String):Void
  {
    if (!FileSystem.exists(modsRoot)) return;

    for (folder in FileSystem.readDirectory(modsRoot))
      convert(Path.join([modsRoot, folder]));
  }

  /** Converts one mod folder, if it is from Leather or Codename. */
  public static function convert(source:String):Void
  {
    if (source.endsWith(SUFFIX) || !FileSystem.isDirectory(source)) return;

    // One broken mod should not stop the others.
    try
    {
      if (LeatherImport.matches(source)) new LeatherImport(source, source + SUFFIX).run();
      else if (CodenameImport.matches(source)) new CodenameImport(source, source + SUFFIX).run();
    }
    catch (e:Dynamic)
    {
      trace('[IMPORT] Could not read $source: $e');
    }
  }

  /**
   * Copies what a song needs. Files already there are left alone.
   */
  public static function prepare(target:String, song:String):Void
  {
    var list:String = '$target/imports/${formatName(song)}.json';
    if (!FileSystem.exists(list)) return;

    var files:Array<Array<String>> = Json.parse(File.getContent(list));
    for (pair in files)
    {
      if (FileSystem.exists(pair[1]) || !FileSystem.exists(pair[0])) continue;
      FileSystem.createDirectory(Path.directory(pair[1]));
      File.copy(pair[0], pair[1]);
    }
  }

  /** Same rule the gameplay uses to find a song's folder. */
  public static function formatName(name:String):String
  {
    var spaced:String = ~/ /g.replace(name, '-');
    spaced = ~/[~&;:<>#]/g.replace(spaced, '-');
    return ~/[.,'"%?!]/g.replace(spaced, '').toLowerCase();
  }
}
