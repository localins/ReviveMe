class ReviveMe_Player : ReviveMe_Inventory {
	override void DoEffect() {
		super.DoEffect();
		if (!owner)
			return;
		
		bool shouldDie = ReviveMe.AllPlayersDead();
		if (!shouldDie) {
			int bleeding = owner.CountInv("ReviveMe_Bleeding");
			if (bleeding > 0 && bleeding <= Min(sv_reviveMe_bleed, 65535) && (!owner.FindInventory("ReviveMe_Revived") || sv_reviveMe_keepBleeding)) {
				owner.A_GiveInventory("ReviveMe_Bleeding", 1);
				if (owner.CountInv("ReviveMe_Bleeding") >= Min(sv_reviveMe_bleed, 65535))
					shouldDie = true;
			}
		}
		
		if (shouldDie)
			owner.DamageMObj(null, null, owner.health, "ReviveMe", DMG_FORCED);
	}
	
	override void AbsorbDamage(int damage, name damageType, out int newDamage, Actor inflictor, Actor source, int flags) {
		if ((flags & DMG_FORCED) || damageType == "ReviveMe" || owner.health <= 0 || (owner.health - damage) > 0)
			return;
		
		let sect = owner.curSector;
		if (sect != null && (sect.flags & (Sector.SECF_ENDLEVEL | Sector.SECF_EXIT1 | Sector.SECF_EXIT2)))
			return;
		
		let player = owner.player;
		if (player) {
			bool lastStand = true;
			for (int i = 0; i < MAXPLAYERS; i++) {
				if (!playerInGame[i])
					continue;
				
				let p = players[i];
				if (p == player || !ReviveMe.PlayerMObjAlive(p.mo))
					continue;
				
				lastStand = false;
				break;
			}
			
			if (lastStand)
				return;
		}
		
		newDamage = 0;
		if (owner.CountInv("ReviveMe_Bleeding"))
			return;
		
		owner.A_SetBlend("Red", 0.75, 100);
		owner.A_GiveInventory("ReviveMe_Bleeding", 1);
		owner.A_StartSound("ReviveMe/in", CHAN_6, CHANF_OVERLAP);
		owner.Spawn("ReviveMe_Marker", owner.pos).target = owner;
		if (player)
			owner.A_Log(player.GetUserName() .. " is down!");
	}
}