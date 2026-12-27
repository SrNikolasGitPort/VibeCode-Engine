package funkin.input;

import haxe.Int64;

/**
 * The timing rules shared by both gameplay paths.
 */
class VibeInput
{
  /**
   * Notes this close together in one lane are the same note charted twice.
   */
  public static inline final DUPLICATE_MS:Float = 2;

  static inline final ALMOST_LOST_MS:Float = 135;
  static inline final ON_BEAT_MS:Float = 45;

  /**
   * Milliseconds between a key going down and the game getting to it.
   */
  public static function delayMs(timestamp:Int64):Float
  {
    var delay:Float = (PreciseInputManager.getCurrentTimestamp() - timestamp).toFloat() / Constants.NS_PER_MS;
    return Math.min(Math.max(delay, 0), 500);
  }

  /**
   * Which note a press belongs to.
   *
   * @param notes The notes within reach in one lane, earliest first.
   * @param press The song time at which the key went down.
   * @return The index of the note to hit.
   */
  public static function pick<T>(notes:Array<T>, time:T->Float, lowPriority:T->Bool, press:Float):Int
  {
    var first:Int = 0;
    for (index in 0...notes.length)
    {
      if (!lowPriority(notes[index]))
      {
        first = index;
        break;
      }
    }

    // The oldest note is nearly gone and the next one is dead on: the press was meant for the next one.
    // Taking the old one would drag every note after it late.
    var next:Int = first + 1;
    if (next < notes.length
      && !lowPriority(notes[next])
      && press - time(notes[first]) > ALMOST_LOST_MS
      && Math.abs(press - time(notes[next])) <= ON_BEAT_MS) return next;

    return first;
  }
}
