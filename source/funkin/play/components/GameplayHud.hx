package funkin.play.components;

import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxMath;
import flixel.text.FlxBitmapFont;
import flixel.text.FlxBitmapText;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxStringUtil;
import funkin.Highscore;
import funkin.GameplayPreferences;
import funkin.ui.FullScreenScaleMode;
import funkin.ui.Theme;

/**
 * Judgement counter and song timer.
 */
class GameplayHud extends FlxGroup
{
  static final BAR_WIDTH:Int = 420;
  static final BAR_HEIGHT:Int = 24;
  static final BORDER:Int = 4;
  static final LINE_HEIGHT:Int = 26;
  static final JUDGEMENT_COLORS:Array<FlxColor> = [0xFF9BE4FF, 0xFFA8F5B0, 0xFFFFD98A, 0xFFFFA48A, 0xFFFF6B7D, 0xFFFFFFFF];

  var judgementTexts:Array<FlxBitmapText> = [];
  var judgementValues:Array<Int> = [-1, -1, -1, -1, -1, -1];
  var timeTrack:Null<FlxSprite>;
  var timeFill:Null<FlxSprite>;
  var timeText:Null<FlxBitmapText>;
  var turnTween:Null<FlxTween>;
  var playerTurn:Null<Bool>;
  var shownSecond:Int = -1;

  public function new()
  {
    super();

    if (GameplayPreferences.judgementCounter) createJudgementPanel();
    if (GameplayPreferences.songTimeBar) createTimeBar();
  }

  function createJudgementPanel():Void
  {
    var x:Float = FullScreenScaleMode.gameNotchSize.x + 12;
    var height:Int = LINE_HEIGHT * JUDGEMENT_COLORS.length + 16;
    var y:Float = (FlxG.height - height) / 2;

    add(createBox(x, y, 168, height, 0x9914263A));
    add(createBox(x, y, 5, height, Theme.BABY_BLUE));

    for (index => color in JUDGEMENT_COLORS)
    {
      var line:FlxBitmapText = createText();
      line.color = color;
      line.setPosition(x + 16, y + 10 + index * LINE_HEIGHT);
      judgementTexts.push(line);
      add(line);
    }
  }

  function createTimeBar():Void
  {
    var x:Float = (FlxG.width - BAR_WIDTH) / 2;

    var track:FlxSprite = createBox(x, 0, BAR_WIDTH, BAR_HEIGHT, 0xCC14263A);
    add(track);
    timeTrack = track;

    var fill:FlxSprite = createBox(x + BORDER, BORDER, 1, BAR_HEIGHT - BORDER * 2, FlxColor.WHITE);
    fill.color = Theme.BABY_BLUE;
    fill.scale.x = 0;
    add(fill);
    timeFill = fill;

    var label:FlxBitmapText = createText();
    add(label);
    timeText = label;

    visibleTimeBar(false);
  }

  /**
   * Moves the song timer. It is always centered horizontally.
   */
  public function placeTimeBar(y:Float):Void
  {
    if (timeTrack == null || timeFill == null || timeText == null) return;
    timeTrack.y = y;
    timeFill.y = y + BORDER;
    timeText.y = y + 3;
  }

  /**
   * Tints the song timer with the color of whoever is singing now.
   */
  public function setTurn(isPlayer:Bool, color:() -> FlxColor):Void
  {
    if (playerTurn == isPlayer || timeFill == null) return;
    playerTurn = isPlayer;

    turnTween?.cancel();
    turnTween = FlxTween.color(timeFill, 0.25, timeFill.color, color());
  }

  /**
   * @param songPosition Current position in the song, in milliseconds.
   * @param songLength Length of the song, in milliseconds. `0` before the song starts.
   * @param judgements Sick, good, bad, shit, miss and combo, when they are not counted by `Highscore`.
   */
  public function refresh(songPosition:Float, songLength:Float, ?judgements:Array<Int>):Void
  {
    refreshJudgements(judgements);

    if (timeFill == null || timeText == null) return;

    visibleTimeBar(songLength > 0);
    if (songLength <= 0) return;

    var position:Float = FlxMath.bound(songPosition, 0, songLength);
    var width:Float = (BAR_WIDTH - BORDER * 2) * (position / songLength);
    timeFill.scale.x = width;
    timeFill.updateHitbox();
    timeFill.scale.y = BAR_HEIGHT - BORDER * 2;

    var second:Int = Std.int(position / 1000);
    if (second == shownSecond) return;
    shownSecond = second;
    timeText.text = '${FlxStringUtil.formatTime(second)} / ${FlxStringUtil.formatTime(songLength / 1000)}';
    timeText.x = (FlxG.width - timeText.width) / 2;
  }

  function refreshJudgements(?counted:Array<Int>):Void
  {
    if (judgementTexts.length == 0) return;

    var tallies = Highscore.tallies;
    var values:Array<Int> = counted ?? [tallies.sick, tallies.good, tallies.bad, tallies.shit, tallies.missed, tallies.combo];

    for (index => value in values)
    {
      if (judgementValues[index] == value) continue;
      judgementValues[index] = value;

      var name:String = switch (index)
      {
        case 0: 'Sick';
        case 1: 'Good';
        case 2: 'Bad';
        case 3: Preferences.naughtyness ? 'Shit' : 'Awful';
        case 4: 'Miss';
        default: 'Combo';
      };
      judgementTexts[index].text = '$name: $value';
    }
  }

  function visibleTimeBar(value:Bool):Void
  {
    if (timeTrack != null) timeTrack.visible = value;
    if (timeFill != null) timeFill.visible = value;
    if (timeText != null) timeText.visible = value;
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

  static function createBox(x:Float, y:Float, width:Int, height:Int, color:FlxColor):FlxSprite
  {
    var box = new FlxSprite(x, y).makeGraphic(1, 1, FlxColor.WHITE);
    box.scale.set(width, height);
    box.updateHitbox();
    box.color = color.to24Bit();
    box.alpha = color.alphaFloat;
    box.scrollFactor.set();
    return box;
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
