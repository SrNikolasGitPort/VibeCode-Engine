package states;

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '1.0.4';

	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
