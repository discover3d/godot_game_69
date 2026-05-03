using Godot;
using System;

public partial class BG : ParallaxBackground
{
	public float scrolling_speed = 100f;

	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		Vector2 scroll_offset = ScrollOffset;
		scroll_offset.X -= scrolling_speed * (float)delta;
		ScrollOffset = scroll_offset;
	}
}
