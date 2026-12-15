extends RefCounted
const ID:=55
const LEVEL:=60
const ARTS:={
 "bellstaff":{"name":"Celestial Chorus","kind":"party_heal","amount":78,"cost":48,"cd":28.0,"scales":"spirit","tip":"Restore allies with a celestial harmony."},
 "bow":{"name":"Zenith Arrow","kind":"bolt","style":"arrow","dmg":98,"cost":35,"cd":20.0,"range":15.0,"status":"slow","dur":3.0,"scales":"agility","tip":"A long-range celestial shot."},
 "blades":{"name":"Tempest Manuscript","kind":"strike","dmg":104,"cost":36,"cd":18.0,"range":3.0,"status":"break","dur":3.0,"scales":"might","tip":"A measured strike that exposes defenses."},
 "hammer":{"name":"Aegis of the Crown","kind":"shield","amount":128,"cost":44,"cd":28.0,"scales":"spirit","tip":"A powerful personal barrier."},
 "windhook":{"name":"Axis of the Boughs","kind":"pull","dmg":64,"cost":42,"cd":24.0,"radius":4.0,"scales":"might","tip":"Draw nearby foes together in a broad arc."}
}
static func skill(cls:String)->Dictionary:return ARTS.get(cls,{})
