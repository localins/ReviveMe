class ReviveMe_Reviving : ReviveMe_Inventory {
	override void DoEffect() {
		if (!target || ReviveMe_Marker(target).master != owner)
			DepleteOrDestroy();
	}
}