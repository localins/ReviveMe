class ReviveMe_Marker : Actor {
	int reviveTime, reviveBuffer;
	
	Default {
		Radius 32;
		Height 16;
		Scale 0.5;
		
		+NOGRAVITY
		+NOTONAUTOMAP
		+FLOATBOB
		+BRIGHT
	}
	
	States {
		Spawn:
			REVM A -1;
			Stop;
	}
	
	override void Tick() {
		super.Tick();
		if (!target || target.health <= 0 || !target.CountInv("ReviveMe_Bleeding")) {
			if (target)
				target.A_TakeInventory("ReviveMe_Revived");
			if (master)
				master.A_TakeInventory("ReviveMe_Reviving");
			Destroy();
			return;
		}
		
		SetOrigin(target.pos, true);
		
		if (reviveBuffer > 0) {
			if (--reviveTime <= 0) {
				if (master)
					master.A_TakeInventory("ReviveMe_Reviving");
				
				target.A_TakeInventory("ReviveMe_Bleeding");
				target.A_TakeInventory("ReviveMe_Revived");
				target.A_StartSound("ReviveMe/out", CHAN_6, CHANF_OVERLAP);
				target.GiveBody(-50);
				
				let player = target.player;
				if (player)
					player.Uncrouch();
				
				Destroy();
				return;
			}
			
			if (master && master.player && (master.player.cmd.buttons & BT_USE) && Distance3D(target) < 50 && master.CheckSight(target, SF_IGNOREVISIBILITY | SF_IGNOREWATERBOUNDARY)) {
				double ang = master.angle;
				master.angle = ang + (0.325 * DeltaAngle(ang, master.AngleTo(target)));
				master.vel.xy *= 0.6;
			} else if (--reviveBuffer <= 0) {
				target.A_TakeInventory("ReviveMe_Revived");
				master = null;
			}
		}
		
		if (master)
			return;
		
		BlockThingsIterator it = BlockThingsIterator.Create(self, radius);
		while (it.Next()) {
			let mo = it.thing;
			if (!ReviveMe.PlayerMObjAlive(mo) || !mo.player || !(mo.player.cmd.buttons & BT_USE) || Distance3D(target) > 32)
				continue;
			
			mo.A_GiveInventory("ReviveMe_Reviving");
			let revive = mo.FindInventory("ReviveMe_Reviving");
			if (revive)
				revive.target = self;
			
			target.A_GiveInventory("ReviveMe_Revived");
			let revived = target.FindInventory("ReviveMe_Revived");
			if (revived) {
				revived.target = mo;
				revived.master = self;
			}
			
			master = mo;
			reviveTime = sv_reviveMe_revive;
			reviveBuffer = 3;
			break;
		}
	}
}