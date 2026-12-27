package engines;

import engines.Importer.ChartNote;
import sys.FileSystem;
import sys.io.File;

using StringTools;

class LeatherImport extends Importer
{
  public static function matches(source:String):Bool
    return FileSystem.exists('$source/data/song data');

  public function run():Void
  {
    writePack();
    for (song in Importer.subfolders('$source/data/song data'))
    {
      try
      {
        convertSong(song);
      }
      catch (e:Dynamic)
      {
        copies = [];
        trace('[IMPORT] Leather song $song: $e');
      }
    }
  }

  function convertSong(song:String):Void
  {
    var folder:String = '$source/data/song data/$song';
    var name:String = ModImport.formatName(song);
    var difficulties:Array<String> = [];
    var icon:String = 'face';

    for (file in FileSystem.readDirectory(folder))
    {
      var lower:String = file.toLowerCase();
      if (!lower.endsWith('.json') || !lower.startsWith(song.toLowerCase())) continue;

      var suffix:String = lower.substring(song.length, lower.length - 5);
      var chart:Dynamic = readJson('$folder/$file').song;
      // Other files that share the song's name, like lists, have no chart inside.
      if (chart == null || chart.player2 == null) continue;
      icon = chart.player2;

      writeJson('data/$name/$name$suffix.json', convertChart(chart, song));
      for (character in [chart.player1, chart.player2, chart.gf != null ? chart.gf : chart.gfVersion])
        if (character != null) convertCharacter(character);
      if (chart.stage != null) convertStage(chart.stage);

      var difficulty:String = Importer.difficultyName(suffix);
      if (suffix == '') difficulties.insert(0, difficulty) else difficulties.push(difficulty);
    }
    if (difficulties.length == 0) return;

    for (audio in ['Inst', 'Voices'])
      copy(['songs/$song/$audio.ogg', 'songs/${song.toLowerCase()}/$audio.ogg'], 'songs/$name/$audio.ogg');

    addSong(song, icon, [137, 207, 240], difficulties);
  }

  function convertChart(chart:Dynamic, song:String):Dynamic
  {
    var opponentKeys:Int = chart.keyCount != null ? chart.keyCount : 4;
    var playerKeys:Int = chart.playerKeyCount != null ? chart.playerKeyCount : opponentKeys;
    var keys:Int = opponentKeys > playerKeys ? opponentKeys : playerKeys;

    var sections:Array<Dynamic> = [];
    var oldSections:Array<Dynamic> = chart.notes;
    for (old in oldSections)
    {
      var mustHit:Bool = old.mustHitSection == true;
      var first:Int = mustHit ? playerKeys : opponentKeys;
      var rows:Array<Array<Dynamic>> = [];

      var oldNotes:Array<Array<Dynamic>> = old.sectionNotes;
      for (note in oldNotes)
      {
        var data:Int = Std.int(note[1]);
        if (data < 0) continue;

        var ownSide:Bool = data < first;
        var player:Bool = ownSide == mustHit;
        var lane:Int = ownSide ? data : data - first;
        var type:Dynamic = note.length > 4 ? note[4] : null;
        rows.push([note[0], lane + (player ? 0 : keys), note[2], type == null || type == 'default' ? '' : Std.string(type)]);
      }

      var section:Dynamic = {sectionNotes: rows, sectionBeats: 4, mustHitSection: mustHit};
      if (old.lengthInSteps != null) section.sectionBeats = old.lengthInSteps / 4;
      if (old.changeBPM == true)
      {
        section.changeBPM = true;
        section.bpm = old.bpm;
      }
      sections.push(section);
    }

    return {
      song: song,
      notes: sections,
      events: [],
      bpm: chart.bpm,
      speed: chart.speed,
      offset: 0,
      needsVoices: chart.needsVoices != false,
      player1: chart.player1,
      player2: chart.player2,
      gfVersion: chart.gf != null ? chart.gf : (chart.gfVersion != null ? chart.gfVersion : 'gf'),
      stage: chart.stage != null ? chart.stage : 'stage',
      keyCount: keys,
      format: 'psych_v1'
    };
  }

  function convertCharacter(character:String):Void
  {
    var folder:String = '$source/data/character data/$character';
    if (!FileSystem.exists('$folder/config.json')) return;

    var config:Dynamic = readJson('$folder/config.json');
    var offsets:Map<String, Array<Float>> = [];
    if (FileSystem.exists('$folder/offsets.txt'))
    {
      for (line in File.getContent('$folder/offsets.txt').split('\n'))
      {
        var parts:Array<String> = ~/[ \t]+/g.split(line.trim());
        if (parts.length >= 3) offsets.set(parts[0], [Std.parseFloat(parts[1]), Std.parseFloat(parts[2])]);
      }
    }

    var list:Array<Dynamic> = config.animations;
    var image:String = config.imagePath;
    writeJson('characters/$character.json', {
      animations: [
        for (anim in list)
          {
            anim: anim.name,
            name: anim.animation_name,
            fps: anim.fps != null ? anim.fps : 24,
            loop: anim.looped == true,
            indices: anim.indices != null ? anim.indices : [],
            offsets: offsets.exists(anim.name) ? offsets.get(anim.name) : [0.0, 0.0]
          }
      ],
      image: 'characters/$image',
      scale: config.graphicsSize != null ? config.graphicsSize : 1,
      sing_duration: config.singDuration != null ? config.singDuration : 4,
      healthicon: character,
      position: [0, 0],
      camera_position: [0, 0],
      flip_x: config.defaultFlipX == true,
      no_antialiasing: config.antialiased == false,
      healthbar_colors: config.barColor != null ? config.barColor : [137, 207, 240],
      vocals_file: ''
    });

    copyImage(['shared/images/characters/$image', 'images/characters/$image'], 'images/characters/$image');
    copy(['images/icons/$character-icons.png', 'shared/images/icons/$character-icons.png', 'images/icons/$character.png'],
      'images/icons/icon-$character.png');
  }

  function convertStage(stage:String):Void
  {
    var file:String = '$source/data/stage data/$stage.json';
    if (!FileSystem.exists(file)) return;

    var data:Dynamic = readJson(file);
    var objects:Array<Dynamic> = [];
    var list:Array<Dynamic> = data.objects != null ? data.objects : [];

    for (index => object in list)
    {
      var image:String = object.file_Name;
      var scale:Float = object.scale != null ? object.scale : 1;
      var animations:Array<Dynamic> = object.animations != null ? object.animations : [];
      var animated:Bool = object.is_Animated == true;

      objects.push({
        type: animated ? 'animatedSprite' : 'sprite',
        name: 'object$index',
        image: 'stages/$stage/$image',
        x: object.position[0],
        y: object.position[1],
        scale: [scale, scale],
        scroll: object.scroll_Factor != null ? object.scroll_Factor : [1, 1],
        color: '#FFFFFF',
        antialiasing: object.antialiased != false,
        filters: 6,
        animations: [
          for (anim in animations)
            {
              anim: anim.name,
              name: anim.animation_name,
              fps: anim.fps != null ? anim.fps : 24,
              loop: anim.looped == true,
              indices: [],
              offsets: [0, 0]
            }
        ]
      });
      copyImage(['stages/$stage/$image', 'images/$stage/$image'], 'images/stages/$stage/$image');
    }
    for (type in ['gf', 'dad', 'boyfriend'])
      objects.push({type: type});

    // Leather places characters by their feet, so shift by the difference on the default stage.
    var spots:Array<Array<Float>> = data.character_Positions;
    var at = (index:Int, dx:Float, dy:Float) -> spots != null && spots.length > index ? [spots[index][0] - dx, spots[index][1] - dy] : null;
    var boyfriend = at(0, 230, 700);
    var dad = at(1, 200, 700);
    var girlfriend = at(2, 200, 620);

    writeJson('stages/$stage.json', {
      directory: '',
      defaultZoom: data.camera_Zoom != null ? data.camera_Zoom : 0.9,
      stageUI: 'normal',
      boyfriend: boyfriend != null ? boyfriend : [770.0, 100.0],
      opponent: dad != null ? dad : [100.0, 100.0],
      girlfriend: girlfriend != null ? girlfriend : [400.0, 130.0],
      hide_girlfriend: false,
      camera_boyfriend: [0, 0],
      camera_opponent: [0, 0],
      camera_girlfriend: [0, 0],
      camera_speed: 1,
      objects: objects
    });
  }
}
