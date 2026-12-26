package funkin.play.components;

import flixel.group.FlxGroup;
import flixel.math.FlxMath;
import flixel.text.FlxBitmapFont;
import flixel.text.FlxBitmapText;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import flixel.util.FlxStringUtil;
import funkin.Highscore;
import funkin.VibeCodePreferences;
import funkin.ui.FullScreenScaleMode;

/**
 * HUD elements added by VibeCode Engine: the judgement counter and the song time bar.
 */
class VibeCodeHud extends FlxGroup
{
  static final TIME_BAR_HEIGHT:Int = 6;

  var judgementText:Null<FlxBitmapText>;
  var timeBar:Null<FlxBar>;
  var timeText:Null<FlxBitmapText>;

  /**
   * @param isDownscroll Whether the health bar is at the top of the screen.
   */
  public function new(isDownscroll:Bool)
  {
    super();

    if (VibeCodePreferences.judgementCounter)
    {
      var counter:FlxBitmapText = createText();
      counter.x = FullScreenScaleMode.gameNotchSize.x + 16;
      counter.y = FlxG.height / 2 - 54;
      add(counter);
      judgementText = counter;
    }

    if (VibeCodePreferences.songTimeBar)
    {
      // It sits on the same edge of the screen as the health bar, away from the notes.
      var barY:Float = isDownscroll ? 0 : FlxG.height - TIME_BAR_HEIGHT;
      var bar:FlxBar = new FlxBar(0, barY, LEFT_TO_RIGHT, FlxG.width, TIME_BAR_HEIGHT, null, '', 0, 1);
      bar.createFilledBar(0xFF202020, 0xFF31B0D1);
      bar.numDivisions = FlxG.width;
      bar.scrollFactor.set();
      bar.value = 0;
      add(bar);
      timeBar = bar;

      var label:FlxBitmapText = createText();
      label.x = FullScreenScaleMode.gameNotchSize.x + 10;
      label.y = isDownscroll ? TIME_BAR_HEIGHT + 4 : FlxG.height - TIME_BAR_HEIGHT - 22;
      add(label);
      timeText = label;
    }
  }

  /**
   * @param songPosition Current position in the song, in milliseconds.
   * @param songLength Length of the song, in milliseconds. `0` before the song starts.
   */
  public function refresh(songPosition:Float, songLength:Float):Void
  {
    if (judgementText != null) judgementText.text = judgementLines();

    if (timeBar != null && timeText != null)
    {
      if (songLength > 0)
      {
        var position:Float = FlxMath.bound(songPosition, 0, songLength);
        timeBar.value = position / songLength;
        timeText.text = '${FlxStringUtil.formatTime(position / 1000)} / ${FlxStringUtil.formatTime(songLength / 1000)}';
      }
      else
      {
        timeBar.value = 0;
        timeText.text = '';
      }
    }
  }

  /**
   * Appends misses, accuracy and full combo rating to the score line.
   * @param comboBreaks How many times the combo was broken in this run.
   */
  public static function detailedScore(scoreLine:String, comboBreaks:Int):String
  {
    var tallies = Highscore.tallies;
    var judged:Int = tallies.sick + tallies.good + tallies.bad + tallies.shit + tallies.missed;
    if (judged == 0) return '$scoreLine | Misses: 0 | Accuracy: -';

    var points:Float = tallies.sick + tallies.good * 0.75 + tallies.bad * 0.5 + tallies.shit * 0.25;
    var accuracy:Float = FlxMath.roundDecimal(points / judged * 100, 2);

    var rating:String = 'Clear';
    if (comboBreaks == 0) rating = tallies.good == 0 ? 'SFC' : 'GFC';
    else if (comboBreaks < 10) rating = 'SDCB';

    return '$scoreLine | Misses: ${tallies.missed} | Accuracy: $accuracy% [$rating]';
  }

  static function judgementLines():String
  {
    var tallies = Highscore.tallies;
    var shitName:String = Preferences.naughtyness ? 'Shit' : 'Awful';

    return 'Sick: ${tallies.sick}\nGood: ${tallies.good}\nBad: ${tallies.bad}\n$shitName: ${tallies.shit}\nMiss: ${tallies.missed}\nCombo: ${tallies.combo}';
  }

  static function createText():FlxBitmapText
  {
    var text = new FlxBitmapText(0, 0, '', FlxBitmapFont.fromAngelCode(Paths.font('vcr-bmp.png'), Paths.font('vcr-bmp.fnt')));
    text.borderStyle = OUTLINE;
    text.borderColor = FlxColor.BLACK;
    text.letterSpacing = -1;
    text.scrollFactor.set();
    return text;
  }
}
