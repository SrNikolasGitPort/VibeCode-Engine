package funkin.util;

#if hxvlc
import haxe.MainLoop;
import hxvlc.util.Handle;
#end

using funkin.util.AnsiUtil;

/**
 * Starts LibVLC in the background. If it can't start, the game keeps running
 * and videos are skipped.
 */
class VideoSupport
{
  public static var available(default, null):Bool = true;

  #if hxvlc
  public static function init():Void
  {
    MainLoop.addThread(function():Void
    {
      try
      {
        Handle.init();
        trace(' HXVLC '.bold().bg_orange() + ' LibVLC instance initialized!');
      }
      catch (e)
      {
        available = false;
        // Handle leaves this set when it throws, and video players wait on it.
        @:privateAccess Handle.loading = false;
        trace(' HXVLC '.bold().bg_orange() + ' Videos disabled: $e');
      }
    });
  }
  #end
}
