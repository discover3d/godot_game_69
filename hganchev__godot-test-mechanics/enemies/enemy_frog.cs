using Godot;
using System;
using System.Threading;

public partial class enemy_frog : CharacterBody2D
{
	public float gravity = ProjectSettings.GetSetting("physics/2d/default_gravity").AsSingle();

	player Player; 
	bool chase = false;
	float SPEED = 50f;

	AnimatedSprite2D frog;

	public override void _Ready()
	{
		frog = (AnimatedSprite2D)GetNode("AnimatedSprite2D");
		frog.Play("Idle");
	}

	public override void _PhysicsProcess(double delta)
	{
		Vector2 velocity = Velocity;

		// Add the gravity.
		if (!IsOnFloor())
			velocity.Y += gravity * (float)delta;
			// GD.Print("Falling"); // For Debug

		if (chase == true){
			if (frog.Animation != "Death")
				frog.Play("Jump");
			
			Player = (player)GetNode("../../Player/Player");

			var direction = (Player.Position - this.Position).Normalized();

			if(direction.X > 0)
				frog.FlipH = true;
			else
				frog.FlipH = false;
			velocity.X = direction.X * SPEED;
		}
		else
		{
			if (frog.Animation != "Death")
				frog.Play("Idle");
			velocity.X = 0;
		}	

		// Update
		Velocity = velocity;
		MoveAndSlide();
	}

	private void _on_palyer_detection_region_body_entered(Node2D body)
	{
		// Replace with function body.
		if(body.Name == "Player")
			chase = true;
	}

	private void _on_palyer_detection_region_body_exited(Node2D body)
	{
		// Replace with function body.
		if(body.Name == "Player")
			chase = false;
	}

	private void _on_player_death_body_entered(Node2D body)
	{
		// Replace with function body.
		if(body.Name == "Player")
		{
			GD.Print("Death Body Entered!");
			death();
		}
	}

	private void _on_player_collison_body_entered(Node2D body)
	{
		// Replace with function body.
		if(body.Name == "Player")
		{
			GD.Print("Collision Body Entered!");
			Game.playerHP -= 3;
			death();
		}
	}

	private void death()
	{
		Game.Gold += 5;
		// Utils.SaveGame();
		chase = false;
		frog.Play("Death");
		GD.Print($"Animation Finished!{frog.Animation}");
		GD.Print($"Animation is playing!{frog.IsPlaying()}");
		// await ToSignal(frog, "is_playing");
		QueueFree();
	}
}
