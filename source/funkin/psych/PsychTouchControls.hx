package funkin.psych;

#if FEATURE_TOUCH_CONTROLS
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import funkin.GameplayPreferences;
import backend.ExtraKeys;
import states.PlayState;

/**
 * One touch lane per key, and a pause button for Psych Engine songs.
 */
@:nullSafety(Off)
@:access(states.PlayState)
class PsychTouchControls extends FlxGroup
{
  static var instance:PsychTouchControls;

  final game:PlayState;
  var lanes:Array<FlxSprite> = [];
  var pause:FlxSprite;
  var fingers:Map<Int, Int> = [];
  var opacity:Float;

  public static function attach(game:PlayState, camera:FlxCamera):Void
  {
    instance = new PsychTouchControls(game);
    instance.cameras = [camera];
    game.add(instance);
  }

  public static function isHeld(lane:Int):Bool
  {
    if (instance == null) return false;
    for (held in instance.fingers)
    {
      if (held == lane) return true;
    }
    return false;
  }

  public function new(game:PlayState)
  {
    super();
    this.game = game;
    opacity = GameplayPreferences.hitboxInvisible ? 0 : GameplayPreferences.hitboxOpacity / 100;

    var width:Int = Std.int(FlxG.width / ExtraKeys.keys);
    for (index in 0...ExtraKeys.keys)
    {
      var lane = new FlxSprite(index * width, 0).makeGraphic(1, 1, 0xFFFFFFFF);
      lane.scale.set(width - 4, FlxG.height);
      lane.updateHitbox();
      lane.color = ExtraKeys.rgb(index, false)[0];
      lane.alpha = 0;
      lanes.push(lane);
      add(lane);
    }

    pause = new FlxSprite(FlxG.width - 90, 14).makeGraphic(1, 1, 0xFFFFFFFF);
    pause.scale.set(64, 64);
    pause.updateHitbox();
    pause.alpha = 0.3;
    add(pause);
  }

  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    for (touch in FlxG.touches.list)
    {
      var lane:Int = Std.int(Math.max(0, Math.min(ExtraKeys.keys - 1, touch.viewX / (FlxG.width / ExtraKeys.keys))));

      if (touch.justPressed)
      {
        if (touch.viewY < 90 && touch.viewX > FlxG.width - 110)
        {
          openPause();
          continue;
        }
        fingers.set(touch.touchPointID, lane);
        game.keyPressed(lane);
      }
      else if (touch.justReleased && fingers.exists(touch.touchPointID))
      {
        var held:Int = fingers.get(touch.touchPointID);
        fingers.remove(touch.touchPointID);
        if (!isHeld(held)) game.keyReleased(held);
      }
    }

    #if android
    if (FlxG.android.justReleased.BACK) openPause();
    #end

    for (index => lane in lanes)
    {
      lane.alpha = isHeld(index) ? 0.28 * opacity : 0;
    }
  }

  function openPause():Void
  {
    if (game.startedCountdown && game.canPause && !game.paused)
    {
      fingers.clear();
      game.openPauseMenu();
    }
  }
}
#end
