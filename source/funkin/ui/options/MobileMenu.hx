package funkin.ui.options;

#if mobile
import funkin.GameplayPreferences;
import funkin.mobile.ui.FunkinHitbox.FunkinHitboxControlSchemes;

class MobileMenu extends PreferencesMenu
{
  override function createPrefItems():Void
  {
    createPrefItemEnum('Hitbox Mode', 'Arrows: tap the separated arrows. Four Lanes: four touch columns, arrows placed like on PC.', [
      "Arrows" => FunkinHitboxControlSchemes.Arrows,
      "Four Lanes" => FunkinHitboxControlSchemes.FourLanes
    ], function(key:String, value:FunkinHitboxControlSchemes):Void
    {
      Preferences.controlsScheme = value;
    }, Preferences.controlsScheme == FunkinHitboxControlSchemes.Arrows ? "Arrows" : "Four Lanes");
    createPrefItemPercentage('Hitbox Opacity', 'How visible the four lanes are.', function(value:Int):Void
    {
      GameplayPreferences.hitboxOpacity = value;
    }, GameplayPreferences.hitboxOpacity);
    createPrefItemCheckbox('Hitbox Invisible', 'Hides the lanes completely. Touch still works.', function(value:Bool):Void
    {
      GameplayPreferences.hitboxInvisible = value;
    }, GameplayPreferences.hitboxInvisible);
  }
}
#end
