class ReviveMe_Inventory : Inventory {
	default {
		Inventory.maxAmount 1;
		
		+Inventory.UNDROPPABLE
		+Inventory.UNTOSSABLE
		+Inventory.AUTOACTIVATE
	}
	
	states {
		use:
			TNT1 A 0;
			fail;
		
		pickup:
			TNT1 A 0 { return true; }
			stop;
	}
}