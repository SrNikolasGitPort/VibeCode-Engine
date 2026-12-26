package funkin.ui.options;

import funkin.VibeCodePreferences;

/**
 * The "VIBECODE" page of the options menu.
 * It reuses the layout, scrolling and descriptions of the preferences page.
 */
class VibeCodeMenu extends PreferencesMenu
{
  override function createPrefItems():Void
  {
    createPrefItemEnum('Ghost Tapping', 'Pressing with no note nearby. Off: penalized. Between Turns: free when it is not your turn. On: never.', [
      "Off" => "Off",
      "Between Turns" => "Between Turns",
      "On" => "On"
    ], function(key:String, value:String):Void
    {
      VibeCodePreferences.ghostTapping = value;
    }, VibeCodePreferences.ghostTapping);
    createPrefItemCheckbox('Botplay', 'When enabled, the game plays itself. Scores are not saved.', function(value:Bool):Void
    {
      VibeCodePreferences.botplay = value;
    }, VibeCodePreferences.botplay);
    createPrefItemCheckbox('Middlescroll', "When enabled, your notes are centered and the opponent's are hidden.", function(value:Bool):Void
    {
      VibeCodePreferences.middlescroll = value;
    }, VibeCodePreferences.middlescroll);
    createPrefItemNumber('Scroll Speed', "Multiplies each chart's scroll speed.", function(value:Float):Void
    {
      VibeCodePreferences.scrollSpeed = value;
    }, formatMultiplier, VibeCodePreferences.scrollSpeed, 0.5, 3.0, 0.05, 2);
    createPrefItemNumber('Song Speed', 'Plays songs slower or faster. Scores are only saved at 1x.', function(value:Float):Void
    {
      VibeCodePreferences.songSpeed = value;
    }, formatMultiplier, VibeCodePreferences.songSpeed, 0.5, 2.0, 0.05, 2);
    createPrefItemCheckbox('Note Splashes', 'When enabled, splashes and hold covers appear on your notes.', function(value:Bool):Void
    {
      VibeCodePreferences.noteSplashes = value;
    }, VibeCodePreferences.noteSplashes);
    createPrefItemPercentage('Opponent Notes', "Opacity of the opponent's notes.", function(value:Int):Void
    {
      VibeCodePreferences.opponentNotesOpacity = value;
    }, VibeCodePreferences.opponentNotesOpacity);
    createPrefItemPercentage('Hit Sound', 'Volume of the sound played when you hit a note. 0% turns it off.', function(value:Int):Void
    {
      VibeCodePreferences.hitSoundVolume = value;
    }, VibeCodePreferences.hitSoundVolume);
    createPrefItemCheckbox('Detailed Score', 'When enabled, misses, accuracy and combo rating are shown with the score.', function(value:Bool):Void
    {
      VibeCodePreferences.detailedScore = value;
    }, VibeCodePreferences.detailedScore);
    createPrefItemCheckbox('Judgement Counter', 'When enabled, a counter for each judgement is shown during songs.', function(value:Bool):Void
    {
      VibeCodePreferences.judgementCounter = value;
    }, VibeCodePreferences.judgementCounter);
    createPrefItemCheckbox('Song Time Bar', 'When enabled, the elapsed and total song time are shown.', function(value:Bool):Void
    {
      VibeCodePreferences.songTimeBar = value;
    }, VibeCodePreferences.songTimeBar);
  }

  function formatMultiplier(value:Float):String
  {
    return '${value}x';
  }
}
