package options;

class OptionsState extends MusicBeatState
{
	public static var onPlayState:Bool = false;

	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
