using Godot;
using System;

public partial class main : Node2D
{
	public override void _Ready()
	{
		// Utils.SaveGame();
		// Utils.LoadGame();
	}

	private void _on_quit_pressed()
	{
		// Replace with function body.
		GetTree().Quit();
	}

	private void _on_play_pressed()
	{
		// Replace with function body.
		GetTree().ChangeSceneToFile("res://world.tscn");
	}

}
