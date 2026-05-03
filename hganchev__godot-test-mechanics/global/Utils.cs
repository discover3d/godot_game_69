using Godot;
using System;
using System.Collections.Generic;

public partial class Utils : Node
{
	public const string SAVE_PATH = "res://savegame.bin";
	// public const string SAVE_PATH = "users://savegame.bin"; // for release

	public static void SaveGame()
	{
		var file = FileAccess.Open(SAVE_PATH, FileAccess.ModeFlags.Write);
		var data = new string[]{
			Game.playerHP.ToString(),
			Game.Gold.ToString()
		};

		var jstr = Json.Stringify(data);
		file.StoreLine(jstr);
	}

	public static void LoadGame()
	{
		FileAccess file = null;
		if(FileAccess.FileExists(SAVE_PATH))
		{
			file = FileAccess.Open(SAVE_PATH, FileAccess.ModeFlags.Read);
			if(!file.EofReached())
			{
				var current_line = (string[])Json.ParseString(file.GetLine());

				if(current_line != null)
				{
					Game.playerHP = float.Parse(current_line[0]);
					Game.Gold = float.Parse(current_line[1]);
				}
			}
		}
	}
}
