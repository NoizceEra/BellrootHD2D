extends RefCounted
const ID:=56
const LEVEL:=80
const ARTS:={
 "bellstaff":{"name":"Chorus of the World Tree","kind":"party_heal","amount":114,"cost":60,"cd":34.0,"scales":"spirit","tip":"An ancient chord restoring the party."},
 "bow":{"name":"Comet of the First Flight","kind":"bolt","style":"arrow","dmg":140,"cost":48,"cd":25.0,"range":15.0,"status":"slow","dur":4.0,"scales":"agility","tip":"A precise celestial shot."},
 "blades":{"name":"Sevenfold Quill","kind":"strike","dmg":146,"cost":48,"cd":24.0,"range":3.0,"status":"break","dur":4.0,"scales":"might","tip":"A decisive defense-breaking strike."},
 "hammer":{"name":"Unbroken Citadel","kind":"shield","amount":182,"cost":57,"cd":35.0,"scales":"spirit","tip":"An immense personal ward."},
 "windhook":{"name":"Orbit of the Heartroot","kind":"pull","dmg":92,"cost":54,"cd":30.0,"radius":4.5,"scales":"might","tip":"Draw nearby foes into a celestial orbit."}
}
static func skill(cls:String)->Dictionary:return ARTS.get(cls,{})
