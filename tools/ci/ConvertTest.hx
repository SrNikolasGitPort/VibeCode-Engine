import haxe.Json;
import sys.FileSystem;
import sys.io.File;
import engines.ModImport;

/** Converts the sample content of the Leather and Codename engines and checks the result. */
class ConvertTest
{
  static var failures:Int = 0;

  static function check(what:String, passed:Bool):Void
  {
    Sys.println((passed ? 'ok   ' : 'FAIL ') + what);
    if (!passed) failures++;
  }

  static function main():Void
  {
    var mods:String = Sys.args()[0];
    ModImport.refresh(mods);

    var songs:Int = 0;
    for (song in FileSystem.readDirectory('$mods/codename/songs'))
      if (FileSystem.exists('$mods/codename/songs/$song/charts')) songs++;
    var weeks:Int = FileSystem.readDirectory('$mods/codename${ModImport.SUFFIX}/weeks').length;
    check('codename converted $weeks of $songs songs', weeks == songs);

    for (test in [
      {mod: 'leather', song: 'Ugh', folder: 'ugh', file: 'ugh-hard', character: 'tankman'},
      {mod: 'codename', song: 'bopeebo', folder: 'bopeebo', file: 'bopeebo-hard', character: 'dad'}
    ])
    {
      var target:String = '$mods/${test.mod}${ModImport.SUFFIX}';
      var path:String = '$target/data/${test.folder}/${test.file}.json';
      check('${test.mod} chart', FileSystem.exists(path));
      if (!FileSystem.exists(path)) continue;

      var chart:Dynamic = Json.parse(File.getContent(path));
      var sections:Array<Dynamic> = chart.notes;
      var notes:Int = 0;
      var player:Int = 0;
      var valid:Bool = true;
      for (section in sections)
      {
        var rows:Array<Array<Dynamic>> = section.sectionNotes;
        for (row in rows)
        {
          notes++;
          if (row[1] < chart.keyCount) player++;
          if (row[1] < 0 || row[1] >= chart.keyCount * 2) valid = false;
        }
      }
      Sys.println('     ${sections.length} sections, $notes notes, $player for the player');
      check('${test.mod} notes', valid && player > 0 && player < notes);
      check('${test.mod} week', FileSystem.exists('$target/weeks/${test.folder}.json'));

      var character:String = '$target/characters/${test.character}.json';
      check('${test.mod} character', FileSystem.exists(character) && Json.parse(File.getContent(character)).animations.length > 4);

      ModImport.prepare(target, test.song);
      check('${test.mod} audio', FileSystem.exists('$target/songs/${test.folder}/Inst.ogg'));
      check('${test.mod} character image', FileSystem.readDirectory('$target/images/characters').length > 1);
    }

    Sys.exit(failures == 0 ? 0 : 1);
  }
}
