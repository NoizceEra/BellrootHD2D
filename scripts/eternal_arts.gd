extends RefCounted
const ID:=57
const LEVEL:=100
const ARTS:={
 "bellstaff":{"name":"Eternal Accord","kind":"party_heal","amount":155,"cost":72,"cd":42.0,"scales":"spirit","tip":"Restore the party through a chord shared by roots and sky."},
 "bow":{"name":"Arrow Beyond the Veil","kind":"bolt","style":"arrow","dmg":180,"cost":60,"cd":32.0,"range":16.0,"status":"slow","dur":4.0,"scales":"agility","tip":"A distant celestial arrow that slows its target."},
 "blades":{"name":"Scripture of the Storm","kind":"strike","dmg":188,"cost":60,"cd":31.0,"range":3.0,"status":"break","dur":4.0,"scales":"might","tip":"A concentrated strike exposing defenses."},
 "hammer":{"name":"Heart of the World","kind":"shield","amount":238,"cost":70,"cd":42.0,"scales":"spirit","tip":"A personal ward drawn from the ancient accord."},
 "windhook":{"name":"The Great Convergence","kind":"pull","dmg":122,"cost":67,"cd":37.0,"radius":5.0,"scales":"might","tip":"Gather nearby enemies into one celestial orbit."}
}
static func skill(cls:String)->Dictionary:return ARTS.get(cls,{})
