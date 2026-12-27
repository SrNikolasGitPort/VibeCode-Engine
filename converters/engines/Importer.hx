package engines;

import haxe.Json;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;

/** What a chart note looks like before it's split into sections. */
typedef ChartNote =
{
  var time:Float;
  var lane:Int;
  var player:Bool;
  var length:Float;
  var type:String;
}

class Importer
{
  final source:String;
  final target:String;

  /** Files to copy before the current song can be played. */
  var copies:Array<Array<String>> = [];

  public function new(source:String, target:String)
  {
    this.source = source;
    this.target = target;
  }

  function writeJson(path:String, data:Dynamic):Void
  {
    var full:String = '$target/$path';
    FileSystem.createDirectory(Path.directory(full));
    File.saveContent(full, Json.stringify(data));
  }

  function readJson(path:String):Dynamic
    return Json.parse(File.getContent(path));

  /** Queues the first of `candidates` that exists to be copied to `to`. */
  function copy(candidates:Array<String>, to:String):Bool
  {
    for (from in candidates)
    {
      if (!FileSystem.exists('$source/$from')) continue;
      copies.push(['$source/$from', '$target/$to']);
      return true;
    }
    return false;
  }

  function copyImage(candidates:Array<String>, to:String):Void
  {
    for (extension in ['png', 'xml', 'txt'])
      copy([for (path in candidates) '$path.$extension'], '$to.$extension');
  }

  static function subfolders(path:String):Array<String>
  {
    if (!FileSystem.exists(path)) return [];
    return [for (name in FileSystem.readDirectory(path)) if (FileSystem.isDirectory('$path/$name')) name];
  }

  /** Writes the week file that lists a song in Freeplay. */
  function addSong(song:String, icon:String, color:Array<Int>, difficulties:Array<String>):Void
  {
    var title:String = Path.withoutDirectory(source);
    writeJson('weeks/${ModImport.formatName(song)}.json', {
      songs: [([song, icon, color] : Array<Dynamic>)],
      weekCharacters: ['', 'bf', 'gf'],
      weekBackground: 'stage',
      weekBefore: '',
      storyName: title,
      weekName: title,
      startUnlocked: true,
      hiddenUntilUnlocked: false,
      hideStoryMode: true,
      hideFreeplay: false,
      difficulties: difficulties.join(',')
    });
    writeJson('imports/${ModImport.formatName(song)}.json', copies);
    copies = [];
  }

  function writePack():Void
  {
    writeJson('pack.json', {name: Path.withoutDirectory(source), description: 'Imported mod', runsGlobally: false});
  }

  /** `""` is Normal, `"-hard"` is Hard, and so on. */
  static function difficultyName(suffix:String):String
  {
    if (suffix == '') return 'Normal';
    var name:String = suffix.substr(1);
    return name.charAt(0).toUpperCase() + name.substr(1);
  }

  /** Splits notes into the sections the gameplay expects. */
  static function buildSections(notes:Array<ChartNote>, keys:Int, bpm:Float, bpmAt:Array<{time:Float, bpm:Float}>,
      focusAt:Array<{time:Float, player:Bool}>):Array<Dynamic>
  {
    notes.sort((a, b) -> a.time < b.time ? -1 : (a.time > b.time ? 1 : 0));
    bpmAt.sort((a, b) -> a.time < b.time ? -1 : 1);
    focusAt.sort((a, b) -> a.time < b.time ? -1 : 1);

    var end:Float = notes.length > 0 ? notes[notes.length - 1].time : 0;
    var sections:Array<Dynamic> = [];
    var start:Float = 0;
    var next:Int = 0;
    var current:Float = bpm;

    while (start <= end)
    {
      var changed:Bool = false;
      for (change in bpmAt)
      {
        if (change.time <= start + 10 && change.bpm > 0 && change.bpm != current)
        {
          current = change.bpm;
          changed = true;
        }
      }
      var finish:Float = start + 240000 / current;

      var player:Bool = false;
      for (focus in focusAt)
        if (focus.time <= start + 10) player = focus.player;

      var rows:Array<Array<Dynamic>> = [];
      while (next < notes.length && notes[next].time < finish)
      {
        var note:ChartNote = notes[next++];
        rows.push([note.time, note.lane + (note.player ? 0 : keys), note.length, note.type]);
      }

      var section:Dynamic = {sectionNotes: rows, sectionBeats: 4, mustHitSection: player};
      if (changed)
      {
        section.changeBPM = true;
        section.bpm = current;
      }
      sections.push(section);
      start = finish;
    }
    return sections;
  }
}
