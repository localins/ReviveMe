class ReviveMe_Bleeding : ReviveMe_Inventory {
	default {
		Inventory.maxAmount 65535;
	}
	
	override void AttachToOwner(Actor other) {
		super.AttachToOwner(other);
		if (!owner)
			return;
		
		owner.bMVisBlocked = true;
		owner.A_GiveInventory("ReviveMe_Pistol");
		owner.A_SelectWeapon("ReviveMe_Pistol");
		owner.A_StartSound("ReviveMe/loop", CHAN_7, CHANF_LOOP);
	}
	
	override void DoEffect() {
		super.DoEffect();
		if (!owner)
			return;
		
		let player = owner.player;
		if (player != null)
			player.crouching = -1;
		
		if ((owner.pos.z <= owner.floorZ || owner.bOnMobj) && owner.vel.z <= 0)
			owner.vel.xy *= 0.5;
		
		if ((amount % 35) == 0)
			owner.A_SetBlend("Red", 0.2, 100);
	}
	
	override void DetachFromOwner() {
		if (!owner)
			return;
		
		owner.bMVisBlocked = owner.default.bMVisBlocked;
		owner.A_TakeInventory("ReviveMe_Pistol");
		owner.A_StopSound(CHAN_7);
	}
	
	override void OwnerDied() {
		DepleteOrDestroy();
	}
}