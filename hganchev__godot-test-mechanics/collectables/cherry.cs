using Godot;
using System;

public partial class cherry : Area2D
{
	private void _on_body_entered(Node2D body)
	{
		if(body.Name == "Player")
		{
			Game.Gold += 3;
			Vector2 position = Position;

			var tween = GetTree().CreateTween();
			tween.TweenProperty(this, "position", position - new Vector2(0, 50), 0.5f); // to go up
			tween.TweenProperty(this, "Modulate:a", 0, 0.3f); // To disapire

			tween.TweenCallback(Callable.From(() => QueueFree()));
		}
	}

}
