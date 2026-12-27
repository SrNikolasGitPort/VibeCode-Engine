package states.editors;

class ChartingState extends MusicBeatState
{
	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
