class ReviveMe_Pistol : DoomWeapon {
 	default {
		Obituary "$OB_MPPISTOL";
		Inventory.PickupMessage "$PICKUP_PISTOL_DROPPED";
		Tag "$TAG_PISTOL";
		
		+Weapon.WIMPY_WEAPON
		+Weapon.CHEATNOTWEAPON
		-Inventory.KEEPDEPLETED
	}
	
	states {
		ready:
			REVP A 3 {
				A_WeaponReady(WRF_DISABLESWITCH);
				A_WeaponOffset(Random(-1, 1), Random(32, 34), WOF_INTERPOLATE);
			}
			loop;
			
		deselect:
			REVP A 1 A_Lower;
			loop;
			
		select:
			REVP A 1 A_Raise(12);
			loop;
			
		fire:
			REVP B 1 bright {
				A_FireBullets(5.6, 0, 1, 5, "BulletPuff");
				A_StartSound("ReviveMe/shoot", CHAN_WEAPON);
				A_StartSound("ReviveMe/shootfar", CHAN_WEAPON, CHANF_OVERLAP);
				A_GunFlash();
			}
			
			REVP C 2;
			REVP DE 3;
			REVP A 5;
			REVP A 0 A_Refire;
			goto ready;
			
		flash:
			TNT1 A 1 Bright A_Light1;
			goto lightDone;
	}
}