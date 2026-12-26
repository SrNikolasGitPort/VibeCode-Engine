package states;

class FreeplayState extends MusicBeatState
{
	public static var vocals:FlxSound;

	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
