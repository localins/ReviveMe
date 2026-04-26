class ReviveMe_Revived : ReviveMe_Inventory {
	override void DoEffect() {
		if (!master || master.master != target)
			DepleteOrDestroy();
	}
}