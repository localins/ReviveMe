class ReviveMe : EventHandler {
	static const String tracks[] = {
		"RM_MOON",
		"RM_TRANZ"
	};
	
	static bool PlayerMObjAlive(Actor pmo) {
		return (pmo && pmo is "PlayerPawn" && pmo.health > 0 && !pmo.CountInv("ReviveMe_Bleeding"));
	}
	
	static bool AllPlayersDead() {
		for (int i = 0; i < MAXPLAYERS; i++) {
			if (!playerInGame[i])
				continue;
			
			if (ReviveMe.PlayerMObjAlive(players[i].mo))
				return false;
		}
		
		return true;
	}
	
	static double Lerp(double a, double b, double f) {
		return a + (f * (b - a));
	}
	
	static Vector3 Lerp3(Vector3 a, Vector3 b, double f) {
		return a + (f * (b - a));
	}
	
	int restartTime, deathTime, cameraTime;
	PlayerPawn lastDied;
	bool skippers[MAXPLAYERS];
	
	override void PlayerSpawned(PlayerEvent e) {
		let pmo = players[e.playerNumber].mo;
		if (pmo == null)
			return;
		
		pmo.A_TakeInventory("ReviveMe_Bleeding");
		pmo.A_TakeInventory("ReviveMe_Reviving");
		pmo.A_TakeInventory("ReviveMe_Revived");
		pmo.A_TakeInventory("ReviveMe_Pistol");
		pmo.A_GiveInventory("ReviveMe_Player");
	}
	
	override void PlayerDied(PlayerEvent e) {
		if (!AllPlayersDead())
			return;
		
		lastDied = players[e.playerNumber].mo;
		if (lastDied)
			cameraTime = 80;
		
		deathTime = level.mapTime;
		restartTime = 1050;
		S_ChangeMusic(tracks[Random(0, tracks.Size() - 1)], 0, false, true);
	}
	
	override bool PlayerRespawning(PlayerEvent e) {
		if (restartTime > 0)
			skippers[e.playerNumber] = true;
		
		return false;
	}
	
	override void WorldTick() {
		if (restartTime <= 0)
			return;
		
		bool shouldSkip = true;
		for (int i = 0; i < MAXPLAYERS; i++) {
			if (playerInGame[i] && !skippers[i]) {
				shouldSkip = false;
				break;
			}
		}
		
		if (--restartTime <= 0 || shouldSkip) {
			for (int i = 0; i < MAXPLAYERS; i++)
				skippers[i] = false;
			
			level.ChangeLevel(level.MapName, 0, CHANGELEVEL_RESETHEALTH | CHANGELEVEL_NOINTERMISSION | CHANGELEVEL_RESETINVENTORY);
			return;
		}
		
		if (cameraTime <= 0)
			return;
			
		if (--cameraTime > 0 || !lastDied)
			return;
		
		if (lastDied.vel.Length() > 0.01) {
			++cameraTime;
			return;
		}
		
		bool ok;
		Actor camera;
		[ok, camera] = lastDied.A_SpawnItemEx("ReviveMe_Camera", zofs: lastDied.player.viewZ - lastDied.pos.z, flags: SXF_NOCHECKPOSITION);
		if (!camera)
			return;
		
		camera.Activate(lastDied);
		for (int i = 0; i < MAXPLAYERS; i++) {
			if (!playerInGame[i])
				continue;
			
			let mo = players[i].mo;
			if (mo) 
				mo.SetCamera(camera);
		}
	}
	
	override void RenderOverlay(RenderEvent e) {
		if (restartTime > 0) {
			string txtGameOver = "Game Over";
			int sec = Thinker.Tics2Seconds(deathTime);
			string txtTime = "You survived until " .. String.Format("%02d:%02d:%02d", sec / 3600, (sec % 3600) / 60, sec % 60);
			string txtRestart = "Restarting in " .. Thinker.Tics2Seconds(restartTime);
			string txtSkip = "Press to skip";
			
			int playersOnline = 0;
			for (int i = 0; i < MAXPLAYERS; i++) {
				if (playerInGame[i])
					++playersOnline;
			}
			
			if (playersOnline > 1) {
				int numSkippers = 0;
				for (int i = 0; i < MAXPLAYERS; i++) {
					if (skippers[i])
						++numSkippers;
				}
				
				txtSkip = txtSkip .. " (" .. numSkippers .. "/" .. playersOnline .. ")";
			}
			
			Screen.DrawText(bigFont, Font.CR_RED, 160 - bigFont.StringWidth(txtGameOver) * 0.5, 8, txtGameOver, DTA_320X200, true);
			Screen.DrawText(smallFont, Font.CR_WHITE, 160 - smallFont.StringWidth(txtTime) * 0.5, 24, txtTime, DTA_320X200, true);
			Screen.DrawText(smallFont, Font.CR_WHITE, 160 - smallFont.StringWidth(txtRestart) * 0.5, 144, txtRestart, DTA_320X200, true);
			Screen.DrawText(smallFont, Font.CR_WHITE, 160 - smallFont.StringWidth(txtSkip) * 0.5, 154, txtSkip, DTA_320X200, true);
			
			return;
		}
		
		let mo = e.camera;
		if (mo.player != players[consolePlayer])
			return;
			
		int bleeding = mo.CountInv("ReviveMe_Bleeding");
		if (bleeding > 0) {
			let revived = mo.FindInventory("ReviveMe_Revived");
			if (revived && revived.target && revived.target.player) {
				string txtRevived = revived.target.player.GetUserName() .. " is reviving you";
				Screen.DrawText(smallFont, Font.CR_WHITE, 160 - smallFont.StringWidth(txtRevived) * 0.5, 42, txtRevived, DTA_320X200, true);
				
				if (!sv_reviveMe_keepBleeding)
					return;
			}
			
			string txtBleeding = "Bleeding out in " .. String.Format("%.1f", double(sv_reviveMe_bleed - bleeding) / 35.0);
			Screen.DrawText(smallFont, Font.CR_RED, 160 - smallFont.StringWidth(txtBleeding) * 0.5, 32, txtBleeding, DTA_320X200, true);
			
			return;
		}
		
		let revive = mo.FindInventory("ReviveMe_Reviving");
		if (!revive)
			return;
		
		let marker = revive.target;
		if (!marker)
			return;
			
		let dude = marker.target;
		if (!dude)
			return;
		
		let player = dude.player;
		string txtRevive = "Reviving " .. (player ? player.GetUserName() : "player") .. "... " .. String.Format("%.1f", double(ReviveMe_Marker(marker).reviveTime) / 35.0);
		Screen.DrawText(smallFont, Font.CR_WHITE, 160 - smallFont.StringWidth(txtRevive) * 0.5, 48, txtRevive, DTA_320X200, true);
	}
}