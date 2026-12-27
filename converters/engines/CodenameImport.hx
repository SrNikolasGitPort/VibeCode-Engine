package engines;

import engines.Importer.ChartNote;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;

using StringTools;

class CodenameImport extends Importer
{
  public static function matches(source:String):Bool
  {
    for (song in Importer.subfolders('$source/songs'))
      if (FileSystem.exists('$source/songs/$song/charts')) return true;
    return false;
  }

  public function run():Void
  {
    writePack();
    for (song in Importer.subfolders('$source/songs'))
    {
      if (!FileSystem.exists('$source/songs/$song/charts')) continue;
      try
      {
        convertSong(song);
      }
      catch (e:Dynamic)
      {
        copies = [];
        trace('[IMPORT] Codename song $song: $e');
      }
    }
  }

  function convertSong(song:String):Void
  {
    var folder:String = '$source/songs/$song';
    var name:String = ModImport.formatName(song);
    var meta:Dynamic = FileSystem.exists('$folder/meta.json') ? readJson('$folder/meta.json') : {};
    var shared:Array<Dynamic> = FileSystem.exists('$folder/events.json') ? readJson('$folder/events.json').events : [];
    var difficulties:Array<String> = [];
    var voices:Bool = FileSystem.exists('$folder/song/Voices.ogg');
    var icon:String = meta.icon != null ? meta.icon : 'face';

    for (file in FileSystem.readDirectory('$folder/charts'))
    {
      if (Path.extension(file).toLowerCase() != 'json') continue;

      var difficulty:String = Path.withoutExtension(file).toLowerCase();
      var suffix:String = difficulty == 'normal' ? '' : '-$difficulty';
      var chart:Dynamic = readJson('$folder/charts/$file');
      writeJson('data/$name/$name$suffix.json',
        chart.strumLines == null ? keepChart(chart) : convertChart(chart, shared, meta, song, voices));

      var title:String = Importer.difficultyName(suffix);
      if (suffix == '') difficulties.insert(0, title) else difficulties.push(title);
    }
    if (difficulties.length == 0) return;

    for (audio in ['Inst', 'Voices'])
      copy(['songs/$song/song/$audio.ogg'], 'songs/$name/$audio.ogg');

    var color:Int = meta.color != null ? Std.parseInt('0x' + Std.string(meta.color).replace('#', '')) : 0x89CFF0;
    addSong(song, icon, [(color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF], difficulties);
  }

  /** Codename also plays charts in the older format, which needs no changes. */
  function keepChart(chart:Dynamic):Dynamic
  {
    var old:Dynamic = chart.song;
    if (old.gfVersion == null) old.gfVersion = old.gf != null ? old.gf : 'gf';
    if (old.stage == null) old.stage = 'stage';

    for (character in [old.player1, old.player2, old.gfVersion])
      convertCharacter(character);
    convertStage(old.stage);
    return chart;
  }

  function convertChart(chart:Dynamic, shared:Array<Dynamic>, meta:Dynamic, song:String, voices:Bool):Dynamic
  {
    var lines:Array<Dynamic> = chart.strumLines;
    var types:Array<String> = chart.noteTypes != null ? chart.noteTypes : [];
    var keys:Int = 4;
    for (line in lines)
      if (line.keyCount != null && line.keyCount > keys) keys = line.keyCount;

    var notes:Array<ChartNote> = [];
    var characters:Array<String> = ['bf', 'dad', 'gf'];

    for (line in lines)
    {
      var kind:Int = line.type;
      var names:Array<String> = line.characters;
      if (names != null && names.length > 0)
      {
        characters[kind == 1 ? 0 : (kind == 0 ? 1 : 2)] = names[0];
        convertCharacter(names[0]);
      }
      // The third kind of line is only there to make someone sing.
      if (kind != 0 && kind != 1) continue;

      var list:Array<Dynamic> = line.notes;
      for (note in list)
      {
        var type:Int = note.type != null ? note.type : 0;
        notes.push({
          time: note.time,
          lane: note.id,
          player: kind == 1,
          length: note.sLen != null ? note.sLen : 0,
          type: type > 0 && type <= types.length ? types[type - 1] : ''
        });
      }
    }

    var bpm:Float = meta.bpm != null ? meta.bpm : 100;
    var changes:Array<{time:Float, bpm:Float}> = [];
    var focus:Array<{time:Float, player:Bool}> = [];
    var events:Array<Dynamic> = chart.events != null ? chart.events : [];

    for (event in events.concat(shared))
    {
      var params:Array<Dynamic> = event.params;
      if (event.name == 'BPM Change') changes.push({time: event.time, bpm: params[0]});
      // Older charts number their events instead of naming them.
      else if (event.name == 'Camera Movement' || (event.name == null && event.type == 1))
      {
        var line:Dynamic = lines[Std.int(params[0])];
        focus.push({time: event.time, player: line != null && line.type == 1});
      }
    }

    var stage:String = chart.stage != null ? chart.stage : 'stage';
    convertStage(stage);

    return {
      song: song,
      notes: Importer.buildSections(notes, keys, bpm, changes, focus),
      events: [],
      bpm: bpm,
      speed: chart.scrollSpeed != null ? chart.scrollSpeed : 2,
      offset: 0,
      needsVoices: voices,
      player1: characters[0],
      player2: characters[1],
      gfVersion: characters[2],
      stage: stage,
      keyCount: keys,
      format: 'psych_v1'
    };
  }

  static function number(node:Xml, key:String, fallback:Float):Float
    return node.exists(key) ? Std.parseFloat(node.get(key)) : fallback;

  /** Reads lists like `2..12,0,1`. */
  static function parseIndices(text:String):Array<Int>
  {
    var result:Array<Int> = [];
    if (text == null) return result;

    for (part in text.split(','))
    {
      var range:Array<String> = part.trim().split('..');
      var first:Null<Int> = Std.parseInt(range[0]);
      if (first == null) continue;

      var last:Int = range.length > 1 ? Std.parseInt(range[1]) : first;
      var step:Int = last >= first ? 1 : -1;
      var i:Int = first;
      while (i != last + step)
      {
        result.push(i);
        i += step;
      }
    }
    return result;
  }

  function convertCharacter(character:String):Void
  {
    var file:String = '$source/data/characters/$character.xml';
    if (!FileSystem.exists(file)) return;

    var root:Xml = Xml.parse(File.getContent(file)).firstElement();
    var sprite:String = root.exists('sprite') ? root.get('sprite') : character;
    var icon:String = root.exists('icon') ? root.get('icon') : character;
    var color:Int = root.exists('color') ? Std.parseInt('0x' + root.get('color').replace('#', '')) : 0x89CFF0;

    var animations:Array<Dynamic> = [
      for (anim in root.elementsNamed('anim'))
        {
          anim: anim.get('name'),
          name: anim.get('anim'),
          fps: Std.int(number(anim, 'fps', 24)),
          loop: anim.get('loop') == 'true',
          indices: parseIndices(anim.get('indices')),
          offsets: [number(anim, 'x', 0), number(anim, 'y', 0)]
        }
    ];

    writeJson('characters/$character.json', {
      animations: animations,
      image: 'characters/$sprite',
      scale: number(root, 'scale', 1),
      sing_duration: number(root, 'holdTime', 4),
      healthicon: icon,
      position: [number(root, 'x', 0), number(root, 'y', 0)],
      camera_position: [number(root, 'camx', 0), number(root, 'camy', 0)],
      flip_x: root.get('flipX') == 'true',
      no_antialiasing: root.get('antialiasing') == 'false',
      healthbar_colors: [(color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF],
      vocals_file: ''
    });

    copyImage(['images/characters/$sprite'], 'images/characters/$sprite');
    copy(['images/icons/$icon.png', 'images/icons/$icon/icon.png'], 'images/icons/icon-$icon.png');
  }

  function convertStage(stage:String):Void
  {
    var file:String = '$source/data/stages/$stage.xml';
    if (!FileSystem.exists(file)) return;

    var root:Xml = Xml.parse(File.getContent(file)).firstElement();
    var folder:String = root.exists('folder') ? root.get('folder') : '';
    var spots:Map<String, Array<Float>> = ['boyfriend' => [770, 100], 'dad' => [100, 100], 'girlfriend' => [400, 130]];
    var objects:Array<Dynamic> = [];
    var placed:Array<String> = [];

    for (node in root.elements())
    {
      var kind:String = node.nodeName;
      if (kind == 'boyfriend' || kind == 'bf' || kind == 'dad' || kind == 'girlfriend' || kind == 'gf')
      {
        var who:String = kind == 'bf' ? 'boyfriend' : (kind == 'gf' ? 'girlfriend' : kind);
        var spot:Array<Float> = spots.get(who);
        spots.set(who, [number(node, 'x', spot[0]), number(node, 'y', spot[1])]);
        objects.push({type: who == 'girlfriend' ? 'gf' : who});
        placed.push(who);
        continue;
      }
      if (kind != 'sprite' && kind != 'spr') continue;

      var image:String = Path.normalize(folder + node.get('sprite'));
      var animations:Array<Dynamic> = [
        for (anim in node.elementsNamed('anim'))
          {
            anim: anim.get('name'),
            name: anim.get('anim'),
            fps: Std.int(number(anim, 'fps', 24)),
            loop: anim.get('loop') == 'true',
            indices: parseIndices(anim.get('indices')),
            offsets: [number(anim, 'x', 0), number(anim, 'y', 0)]
          }
      ];
      var scroll:Float = number(node, 'scroll', 1);
      var scale:Float = number(node, 'scale', 1);

      objects.push({
        type: animations.length > 0 ? 'animatedSprite' : 'sprite',
        name: node.get('name'),
        image: image,
        x: number(node, 'x', 0),
        y: number(node, 'y', 0),
        scale: [number(node, 'scalex', scale), number(node, 'scaley', scale)],
        scroll: [number(node, 'scrollx', scroll), number(node, 'scrolly', scroll)],
        color: '#FFFFFF',
        antialiasing: node.get('antialiasing') != 'false',
        filters: 6,
        animations: animations
      });
      copyImage(['images/$image'], 'images/$image');
    }

    for (who => type in ['girlfriend' => 'gf', 'dad' => 'dad', 'boyfriend' => 'boyfriend'])
      if (!placed.contains(who)) objects.push({type: type});

    writeJson('stages/$stage.json', {
      directory: '',
      defaultZoom: number(root, 'zoom', 1.05),
      stageUI: 'normal',
      boyfriend: spots.get('boyfriend'),
      opponent: spots.get('dad'),
      girlfriend: spots.get('girlfriend'),
      hide_girlfriend: false,
      camera_boyfriend: [0, 0],
      camera_opponent: [0, 0],
      camera_girlfriend: [0, 0],
      camera_speed: 1,
      objects: objects
    });
  }
}
