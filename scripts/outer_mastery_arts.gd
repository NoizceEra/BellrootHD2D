extends RefCounted
## Class-local mastery arts, separate from permanent advancement IDs 0–43.
const FIRST:=44
const END_INDEX:=49
const LEVELS:=[55,65,75,85,95]
const ARTS:={
 "bellstaff": [
  {
   "name": "Lantern Psalm",
   "kind": "party_heal",
   "cost": 34,
   "cd": 15,
   "tip": "Mend the party after a difficult passage.",
   "amount": 78
  },
  {
   "name": "Gleaming Refuge",
   "kind": "party_shield",
   "cost": 35,
   "cd": 18,
   "tip": "Shelter allies before a dangerous attack.",
   "amount": 80
  },
  {
   "name": "Prairie Carillon",
   "kind": "resonance",
   "cost": 36,
   "cd": 20,
   "tip": "Plant a bell that heals friends and harms foes.",
   "dmg": 18,
   "amount": 18,
   "radius": 4.0,
   "ticks": 4
  },
  {
   "name": "Hearthlight Burst",
   "kind": "nova",
   "cost": 26,
   "cd": 12,
   "tip": "Break nearby defenses with a circle of light.",
   "dmg": 45,
   "radius": 3.5,
   "status": "break",
   "dur": 2.0
  },
  {
   "name": "Dawn Across the Plains",
   "kind": "party_heal",
   "cost": 48,
   "cd": 26,
   "tip": "A large but costly recovery for the party.",
   "amount": 125
  }
 ],
 "bow": [
  {
   "name": "Briar Volley",
   "kind": "blast",
   "cost": 26,
   "cd": 12,
   "tip": "Slow a group with a spread of arrows.",
   "dmg": 29,
   "range": 13.0,
   "radius": 3.6,
   "delay": 0.45,
   "ticks": 3,
   "status": "slow",
   "dur": 2.0,
   "style": "arrow"
  },
  {
   "name": "Wayfarer Roll",
   "kind": "dash",
   "cost": 18,
   "cd": 8,
   "tip": "Reposition before an incoming strike.",
   "distance": 6.5
  },
  {
   "name": "Glasswing Arrow",
   "kind": "bolt",
   "cost": 22,
   "cd": 6,
   "tip": "Mark an exposed target for follow-up.",
   "dmg": 57,
   "range": 15.0,
   "status": "break",
   "dur": 2.0,
   "style": "arrow"
  },
  {
   "name": "Hedgerow Chorus",
   "kind": "resonance",
   "cost": 32,
   "cd": 19,
   "tip": "Establish a small healing and damaging refuge.",
   "dmg": 13,
   "amount": 17,
   "radius": 3.8,
   "ticks": 4
  },
  {
   "name": "Horizon Ricochet",
   "kind": "chain",
   "cost": 40,
   "cd": 19,
   "tip": "Send a volley through a cluster of enemies.",
   "dmg": 54,
   "range": 14.0,
   "jumps": 5,
   "style": "arrow"
  }
 ],
 "blades": [
  {
   "name": "Silent Crossing",
   "kind": "dash",
   "cost": 18,
   "cd": 7,
   "tip": "Slip through an opening to reposition.",
   "distance": 6.0
  },
  {
   "name": "Copperflash",
   "kind": "strike",
   "cost": 24,
   "cd": 7,
   "tip": "A precise blow that opens a foe's defenses.",
   "dmg": 64,
   "range": 3.2,
   "status": "break",
   "dur": 2.0
  },
  {
   "name": "Twilight Guard",
   "kind": "shield",
   "cost": 28,
   "cd": 15,
   "tip": "Raise a ward before the next exchange.",
   "amount": 90
  },
  {
   "name": "Crosswind Arc",
   "kind": "chain",
   "cost": 32,
   "cd": 13,
   "tip": "Chain a quick strike between nearby foes.",
   "dmg": 46,
   "range": 9.0,
   "jumps": 4
  },
  {
   "name": "Storm Petal",
   "kind": "leap",
   "cost": 38,
   "cd": 17,
   "tip": "Leap into a group and briefly slow it.",
   "dmg": 72,
   "distance": 4.0,
   "radius": 3.6,
   "status": "slow",
   "dur": 2.0
  }
 ],
 "hammer": [
  {
   "name": "Rootward Brace",
   "kind": "shield",
   "cost": 26,
   "cd": 13,
   "tip": "Prepare to absorb a heavy blow.",
   "amount": 96,
   "taunt": 3.5
  },
  {
   "name": "Prairie Fault",
   "kind": "blast",
   "cost": 30,
   "cd": 12,
   "tip": "Fracture the ground under a distant pack.",
   "dmg": 64,
   "range": 8.5,
   "radius": 3.4,
   "delay": 0.55,
   "status": "break",
   "dur": 2.0
  },
  {
   "name": "Stonebridge Rush",
   "kind": "charge",
   "cost": 24,
   "cd": 9,
   "tip": "Close distance and stagger the target.",
   "dmg": 55,
   "range": 7.0,
   "status": "slow",
   "dur": 2.0
  },
  {
   "name": "Hearthguard",
   "kind": "party_shield",
   "cost": 36,
   "cd": 20,
   "tip": "Protect the whole party for the next exchange.",
   "amount": 95
  },
  {
   "name": "Great Toll",
   "kind": "nova",
   "cost": 42,
   "cd": 20,
   "tip": "A heavy close-range shockwave with a brief slow.",
   "dmg": 90,
   "radius": 4.0,
   "status": "slow",
   "dur": 2.5
  }
 ],
 "windhook": [
  {
   "name": "Grassland Undertow",
   "kind": "pull",
   "cost": 25,
   "cd": 11,
   "tip": "Draw enemies together and slow them.",
   "dmg": 42,
   "radius": 5.0,
   "status": "slow",
   "dur": 2.0
  },
  {
   "name": "Highwind Step",
   "kind": "dash",
   "cost": 18,
   "cd": 7,
   "tip": "Move quickly along the ridge.",
   "distance": 6.5
  },
  {
   "name": "Whitegrass Squall",
   "kind": "blast",
   "cost": 32,
   "cd": 15,
   "tip": "Sustain a slowing patch of wind and sleet.",
   "dmg": 20,
   "range": 11.0,
   "radius": 3.8,
   "delay": 0.35,
   "ticks": 4,
   "vfx": "squall",
   "status": "slow",
   "dur": 1.8
  },
  {
   "name": "Ridge Shelter",
   "kind": "party_shield",
   "cost": 32,
   "cd": 18,
   "tip": "Raise a windbreak for allies.",
   "amount": 77
  },
  {
   "name": "Gale Confluence",
   "kind": "nova",
   "cost": 40,
   "cd": 19,
   "tip": "Release a broad freezing gust around you.",
   "dmg": 65,
   "radius": 4.2,
   "status": "freeze",
   "dur": 1.8
  }
 ]
}
static func skill(cls:String,i:int)->Dictionary:
	if not ARTS.has(cls) or i<FIRST or i>=END_INDEX:return {}
	return ARTS[cls][i-FIRST].duplicate(true)
