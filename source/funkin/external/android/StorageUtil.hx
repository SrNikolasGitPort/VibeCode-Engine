package funkin.external.android;

#if android
import extension.androidtools.Permissions;
import extension.androidtools.Settings;
import extension.androidtools.os.Build.VERSION;
import extension.androidtools.os.Build.VERSION_CODES;
import extension.androidtools.os.Environment;
import funkin.util.Constants;
import sys.FileSystem;
import sys.io.File;

/**
 * The `.VBEngine` folder on the shared storage, where mods and replacement assets live.
 */
class StorageUtil
{
  public static final FOLDER_NAME:String = '.VBEngine';

  public static var rootFolder(get, never):String;

  static function get_rootFolder():String
  {
    return '${Environment.getExternalStorageDirectory()}/$FOLDER_NAME';
  }

  public static function hasAccess():Bool
  {
    if (VERSION.SDK_INT >= VERSION_CODES.R) return Environment.isExternalStorageManager();

    // Older versions have no way to ask, so try writing.
    try
    {
      if (!FileSystem.exists(rootFolder)) FileSystem.createDirectory(rootFolder);
      File.saveContent('$rootFolder/.access', '');
      FileSystem.deleteFile('$rootFolder/.access');
      return true;
    }
    catch (e)
    {
      return false;
    }
  }

  public static function requestAccess():Void
  {
    if (VERSION.SDK_INT >= VERSION_CODES.R)
    {
      Settings.requestSetting('MANAGE_APP_ALL_FILES_ACCESS_PERMISSION');
    }
    else
    {
      Permissions.requestPermissions([
        'android.permission.READ_EXTERNAL_STORAGE',
        'android.permission.WRITE_EXTERNAL_STORAGE'
      ]);
    }
  }

  /**
   * Creates the folders, plus the metadata that lets `assets` be loaded on top of the game's own files.
   */
  public static function createFolders():Void
  {
    for (folder in [rootFolder, '$rootFolder/mods', '$rootFolder/assets'])
    {
      if (!FileSystem.exists(folder)) FileSystem.createDirectory(folder);
    }

    final meta:String = '$rootFolder/assets/_polymod_meta.json';
    if (!FileSystem.exists(meta))
    {
      File.saveContent(meta, haxe.Json.stringify(
        {
          title: '${Constants.ENGINE_NAME} assets',
          description: 'Files placed here replace the game files with the same path.',
          api_version: '0.8.0',
          mod_version: '1.0.0',
          license: 'Apache-2.0'
        }, '  '));
    }
  }
}
#end
