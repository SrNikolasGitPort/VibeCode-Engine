package states.editors;

class CharacterEditorState extends MusicBeatState
{
	public function new(?argument:Dynamic)
		super();

	override function create()
	{
		super.create();
		funkin.psych.PsychLauncher.leave();
	}
}
