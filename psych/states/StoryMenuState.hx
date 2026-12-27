package states;

class StoryMenuState extends MusicBeatState
{
	public static var weekCompleted:Map<String, Bool> = new Map<String, Bool>();

	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
