extends RefCounted
## Late-game cross-training: own calling unlocks by level; two foreign techniques
## may be learned using regular skill points. Existing mastery IDs remain exclusive.
const FIRST:=49
const END_INDEX:=51
const LEVELS:=[70,90]
const BORROW_LIMIT:=2
const BORROW_COST_MULT:=1.1
const BORROW_CD_MULT:=1.2
const ARTS:={
 "bellstaff": [
  {
   "name": "Wayhouse Blessing",
   "kind": "heal",
   "cost": 24,
   "cd": 12.0,
   "tip": "Restore health with a focused healing art.",
   "amount": 95
  },
  {
   "name": "Sheltering Chord",
   "kind": "party_shield",
   "cost": 42,
   "cd": 23.0,
   "tip": "Protect the party through a dangerous attack.",
   "amount": 108
  }
 ],
 "bow": [
  {
   "name": "Bramble Pin",
   "kind": "bolt",
   "cost": 22,
   "cd": 9.0,
   "tip": "Pin a distant enemy with a slowing arrow.",
   "dmg": 44,
   "range": 14.0,
   "status": "slow",
   "dur": 3.0,
   "style": "arrow"
  },
  {
   "name": "Scatterwing Volley",
   "kind": "chain",
   "cost": 36,
   "cd": 17.0,
   "tip": "Pressure several foes with ricocheting arrows.",
   "dmg": 45,
   "range": 12.0,
   "jumps": 4,
   "style": "arrow"
  }
 ],
 "blades": [
  {
   "name": "Slipstream Step",
   "kind": "dash",
   "cost": 20,
   "cd": 9.0,
   "tip": "Make room for a reposition or retreat.",
   "distance": 5.5
  },
  {
   "name": "Twilight Riposte",
   "kind": "strike",
   "cost": 32,
   "cd": 13.0,
   "tip": "Exploit an opening with a defense-breaking strike.",
   "dmg": 83,
   "range": 3.0,
   "status": "break",
   "dur": 2.2
  }
 ],
 "hammer": [
  {
   "name": "Trailwarden Guard",
   "kind": "shield",
   "cost": 26,
   "cd": 15.0,
   "tip": "Brace for an approaching strike.",
   "amount": 102
  },
  {
   "name": "Stoneward Circle",
   "kind": "nova",
   "cost": 36,
   "cd": 19.0,
   "tip": "Slow enemies immediately surrounding you.",
   "dmg": 73,
   "radius": 3.6,
   "status": "slow",
   "dur": 2.0
  }
 ],
 "windhook": [
  {
   "name": "Meadow Current",
   "kind": "pull",
   "cost": 25,
   "cd": 13.0,
   "tip": "Draw nearby enemies together for a follow-up.",
   "dmg": 39,
   "radius": 4.6,
   "status": "slow",
   "dur": 1.8
  },
  {
   "name": "Frostwake Field",
   "kind": "blast",
   "cost": 36,
   "cd": 20.0,
   "tip": "Lay a delayed freezing field at range.",
   "dmg": 65,
   "range": 10.0,
   "radius": 3.3,
   "delay": 0.65,
   "status": "freeze",
   "dur": 1.5
  }
 ]
}
static func includes(i:int)->bool:return i>=FIRST and i<END_INDEX
static func skill(cls:String,i:int)->Dictionary:
	if not ARTS.has(cls) or not includes(i):return {}
	return ARTS[cls][i-FIRST].duplicate(true)
