## Save-local item storage. Items in flags.gear and story counters are not in the bag.
const Items := preload("res://scripts/items.gd")
const STACKS := 24
const STACK_LIMIT := 999
const SAFE_COUNT := 9007199254740991 # largest exact integer across JSON save/load

static func transferable(id: String) -> bool:
	return Items.ITEMS.has(id) and id not in Items.STORY_ITEMS and Items.ITEMS[id].kind in ["material", "use", "gear"]

## Accept valid positive JSON floats, but never invent quantities from malformed data.
static func _quantity(value: Variant) -> int:
	if value is int:
		return value if value >= 0 and value <= SAFE_COUNT else -1
	if value is float and is_finite(value) and value >= 0.0 and value <= SAFE_COUNT and floorf(value) == value:
		return int(value)
	return -1

static func snapshot(flags: Dictionary) -> Dictionary:
	var result := {}
	var raw: Variant = flags.get("bank", {})
	if not raw is Dictionary:
		return result
	for id in raw:
		if id is String and transferable(id):
			var count := _quantity(raw[id])
			if count > 0:
				result[id] = count
	return result

static func carried(flags: Dictionary, id: String) -> int:
	var bag: Variant = flags.get("bag")
	if not transferable(id) or not bag is Dictionary:
		return 0
	return maxi(0, _quantity(bag.get(id, 0)))

static func stored(flags: Dictionary, id: String) -> int:
	var bank: Variant = flags.get("bank", {})
	if not transferable(id) or not bank is Dictionary:
		return 0
	return maxi(0, _quantity(bank.get(id, 0)))

static func deposit_room(flags: Dictionary, id: String) -> int:
	if not transferable(id):
		return 0
	var bank := snapshot(flags)
	if not bank.has(id) and bank.size() >= STACKS:
		return 0
	return maxi(0, STACK_LIMIT - int(bank.get(id, 0)))

static func deposit(flags: Dictionary, id: String, amount: int) -> bool:
	return _transfer(flags, id, amount, true)

static func withdraw(flags: Dictionary, id: String, amount: int) -> bool:
	return _transfer(flags, id, amount, false)

static func _transfer(flags: Dictionary, id: String, amount: int, into_bank: bool) -> bool:
	var raw_bag: Variant = flags.get("bag")
	if amount <= 0 or amount > SAFE_COUNT or not transferable(id) or not raw_bag is Dictionary:
		return false
	var bag_count := _quantity(raw_bag.get(id, 0))
	if bag_count < 0:
		return false
	var raw_bank: Variant = flags.get("bank", {})
	var bank: Dictionary = raw_bank.duplicate() if raw_bank is Dictionary else {}
	var bank_count := maxi(0, _quantity(bank.get(id, 0)))
	if into_bank:
		if amount > bag_count or amount > deposit_room(flags, id):
			return false
	else:
		if amount > bank_count or amount > SAFE_COUNT - bag_count:
			return false
	# All checks precede both writes. The worn copy isn't a bag item.
	Items.add(flags, id, -amount if into_bank else amount)
	var remaining := bank_count + (amount if into_bank else -amount)
	if remaining > 0:
		bank[id] = remaining
	else:
		bank.erase(id)
	flags["bank"] = bank
	return true


## Chimes use a separate ledger balance, independent of item-stack limits.
static func chimes_carried(flags: Dictionary) -> int:
	return maxi(0, _quantity(flags.get("coins", 0)))

static func chimes_stored(flags: Dictionary) -> int:
	return maxi(0, _quantity(flags.get("bank_chimes", 0)))

static func chimes_transfer_limit(flags: Dictionary, into_bank: bool) -> int:
	var wallet := _quantity(flags.get("coins", 0))
	var vault := _quantity(flags.get("bank_chimes", 0))
	if wallet < 0 or vault < 0:
		return 0
	return mini(wallet, SAFE_COUNT - vault) if into_bank else mini(vault, SAFE_COUNT - wallet)

static func deposit_chimes(flags: Dictionary, amount: int) -> bool:
	return _transfer_chimes(flags, amount, true)

static func withdraw_chimes(flags: Dictionary, amount: int) -> bool:
	return _transfer_chimes(flags, amount, false)

static func _transfer_chimes(flags: Dictionary, amount: int, into_bank: bool) -> bool:
	if amount <= 0 or amount > chimes_transfer_limit(flags, into_bank):
		return false
	var wallet := chimes_carried(flags)
	var vault := chimes_stored(flags)
	var debit := amount if into_bank else -amount
	flags["coins"] = wallet - debit
	flags["bank_chimes"] = vault + debit
	return true
