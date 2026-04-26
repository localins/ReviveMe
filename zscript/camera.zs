class ReviveMe_Camera : SecurityCamera {
	int pathTime, pathDuration;
	Array<ReviveMe_Node> path;
	
	override void Activate(Actor activator) {
		pathTime = 0;
		pathDuration = 1000;
		AddNode(pos, activator.angle, activator.pitch, activator.player.fov);
		
		int numPlayers = 0;
		for (int i = 0; i < MAXPLAYERS; i++) {
			if (playerInGame[i])
				++numPlayers;
		}
		
		for (int i = 0; i < MAXPLAYERS; i++) {
			if (!playerInGame[i])
				continue;
			
			let mo = PLAYERS[i].mo;
			if (!mo)
				continue;
			
			double ang = FRandom(-90, 90);
			double rad = mo.radius * -4;
			double hite = mo.height * 4;
			for (int j = 0, n = Max(32 - (numPlayers * 2), 20); j < n; j++) {
				AddNode(mo.Vec3Angle(rad, ang, hite), ang + FRandom(-0.5, 0.5), 30 + FRandom(-0.5, 0.5), 120 + FRandom(-2, 0));
				ang += 5;
			}
		}
	}
	
	override void Tick() {
		int nodes = path.Size();
		int lastNode = nodes - 1;
		double frm = (double(pathTime) / double(pathDuration)) * nodes;
		int idx = Min(Floor(frm), lastNode);
		
		frm -= idx;
		
		let node = path[idx];
		let nodeNext = path[Min(idx + 1, lastNode)];
		
		SetOrigin(ReviveMe.Lerp3(node.pos, nodeNext.pos, frm), true);
		angle = node.angle + (frm * DeltaAngle(node.angle, nodeNext.angle));
		pitch = node.pitch + (frm * DeltaAngle(node.pitch, nodeNext.pitch));
		cameraFOV = ReviveMe.Lerp(node.cameraFOV, nodeNext.cameraFOV, frm);
		++pathTime;
		
		super.Tick();
	}
	
	ReviveMe_Node AddNode(Vector3 pos, double ang, double pit, double fov = 90) {
		let node = ReviveMe_Node(Actor.Spawn("ReviveMe_Node", pos));
		if (node) {
			node.angle = ang;
			node.pitch = pit;
			node.cameraFOV = fov;
			path.Push(node);
		}
		
		return node;
	}
}