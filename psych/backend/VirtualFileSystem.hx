package backend;

/**
 * `sys.FileSystem` that also sees the files packed inside the app, which on Android are not on disk.
 */
class VirtualFileSystem
{
	public static function exists(path:String):Bool
		return sys.FileSystem.exists(path) || lime.utils.Assets.exists(path) || isPackedDirectory(path);

	public static function isDirectory(path:String):Bool
		return sys.FileSystem.exists(path) ? sys.FileSystem.isDirectory(path) : isPackedDirectory(path);

	public static function readDirectory(path:String):Array<String>
	{
		if (sys.FileSystem.exists(path)) return sys.FileSystem.readDirectory(path);

		var prefix:String = directory(path);
		var entries:Array<String> = [];
		for (file in lime.utils.Assets.list())
		{
			if (!StringTools.startsWith(file, prefix)) continue;
			var name:String = file.substr(prefix.length).split('/')[0];
			if (!entries.contains(name)) entries.push(name);
		}
		return entries;
	}

	public static function createDirectory(path:String):Void
		sys.FileSystem.createDirectory(path);

	public static function deleteFile(path:String):Void
		sys.FileSystem.deleteFile(path);

	public static function fullPath(path:String):String
		return sys.FileSystem.fullPath(path);

	static function isPackedDirectory(path:String):Bool
	{
		if (!StringTools.startsWith(path, 'assets/')) return false;

		var prefix:String = directory(path);
		for (file in lime.utils.Assets.list())
		{
			if (StringTools.startsWith(file, prefix)) return true;
		}
		return false;
	}

	static function directory(path:String):String
		return StringTools.endsWith(path, '/') ? path : '$path/';
}
