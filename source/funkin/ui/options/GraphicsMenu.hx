package funkin.ui.options;

import funkin.GameplayPreferences;

class GraphicsMenu extends PreferencesMenu
{
  override function createPrefItems():Void
  {
    createPrefItemCheckbox('Shaders', 'Turn off to remove shader effects from every song, including mods.', function(value:Bool):Void
    {
      GameplayPreferences.shaders = value;
    }, GameplayPreferences.shaders);
    createPrefItemCheckbox('Note Splashes', 'Splashes when you hit a note.', function(value:Bool):Void
    {
      GameplayPreferences.noteSplashes = value;
    }, GameplayPreferences.noteSplashes);
    createPrefItemPercentage('Splash Opacity', 'Opacity of the note splashes.', function(value:Int):Void
    {
      GameplayPreferences.noteSplashOpacity = value;
    }, GameplayPreferences.noteSplashOpacity);
    createPrefItemCheckbox('Hold Covers', 'Effect on top of the arrow while holding a long note.', function(value:Bool):Void
    {
      GameplayPreferences.holdCovers = value;
    }, GameplayPreferences.holdCovers);
    createPrefItemPercentage('Cover Opacity', 'Opacity of the hold covers.', function(value:Int):Void
    {
      GameplayPreferences.holdCoverOpacity = value;
    }, GameplayPreferences.holdCoverOpacity);
    createPrefItemCheckbox('Player Note Glow', 'Your arrows light up when you hit a note.', function(value:Bool):Void
    {
      GameplayPreferences.playerNoteGlow = value;
    }, GameplayPreferences.playerNoteGlow);
    createPrefItemCheckbox('Opponent Note Glow', "The opponent's arrows light up when they hit a note.", function(value:Bool):Void
    {
      GameplayPreferences.opponentNoteGlow = value;
    }, GameplayPreferences.opponentNoteGlow);
  }
}
