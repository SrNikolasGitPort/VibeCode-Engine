package backend;

import openfl.display.BitmapData;
import openfl.media.Sound;

/**
 * `sys.io.File` with the same fallback to packed files as `VirtualFileSystem`.
 */
class VirtualFile
{
	public static function getContent(path:String):String
		return sys.FileSystem.exists(path) ? sys.io.File.getContent(path) : openfl.utils.Assets.getText(path);

	public static function saveContent(path:String, content:String):Void
		sys.io.File.saveContent(path, content);

	public static function getBytes(path:String):haxe.io.Bytes
		return sys.FileSystem.exists(path) ? sys.io.File.getBytes(path) : openfl.utils.Assets.getBytes(path);

	public static function getBitmap(path:String):BitmapData
		return sys.FileSystem.exists(path) ? BitmapData.fromFile(path) : openfl.utils.Assets.getBitmapData(path, false);

	public static function getSound(path:String):Sound
		return sys.FileSystem.exists(path) ? Sound.fromFile(path) : openfl.utils.Assets.getSound(path, false);
}
