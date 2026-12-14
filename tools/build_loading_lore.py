"""Original small storybook landscape illustrations for the browser loading atlas.
No external imagery, filters, video, fonts or runtime drawing dependency."""
from pathlib import Path
import math, random, json
OUT=Path(__file__).resolve().parents[1]/"web/loading-lore"
OUT.mkdir(parents=True,exist_ok=True)
W,H=960,540
PALETTES={
 "chimecross":("#dcaf78","#e9d5a5","#536e61","#284c48","#173737","#f9e4ac"),
 "cloudgrove":("#6e9fb4","#dbe7cb","#718d94","#345b70","#213c50","#fff2c4"),
 "lebellia":("#c1a46b","#f3dca5","#778b77","#345d58","#233f43","#ffe6a1"),
 "willowmere":("#78968c","#bed2af","#4f8074","#315951","#193f42","#fff0b5"),
 "underroot":("#302a4d","#69618a","#544365","#302e50","#1e223b","#8bd0d8"),
 "great-plains":("#d89e62","#f4d7a0","#9a9663","#716c44","#3b5046","#fff0c0")}
def path(d,c,extra=""):return f'<path d="{d}" fill="{c}" {extra}/>'
def rect(x,y,w,h,c,rx=0):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}"/>'
def circle(x,y,r,c,extra=""):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" {extra}/>'
def ellipse(x,y,rx,ry,c,extra=""):return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{c}" {extra}/>'
def line(d,c,w=2,extra=""):return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'
def house(x,y,s,wall="#b99567",roof="#546a60",light="#f5d28c",tower=False):
 h=54 if tower else 34; w=32 if tower else 46
 a=[rect(-w/2,-h,w,h,wall),path(f'M {-w/2-5} {-h+2} L 0 {-h-25} L {w/2+5} {-h+2} Z',roof),rect(-5,-15,10,15,"#36453e",3),rect(-w/2+6,-h+8,8,12,light,2),rect(w/2-14,-h+8,8,12,light,2)]
 if tower:a+=[line('M0 -80 V-93',roof,3),circle(0,-94,3,light)]
 return f'<g transform="translate({x} {y}) scale({s})">'+''.join(a)+'</g>'
def tree(x,y,s,leaf,trunk="#424d42"):
 return f'<g transform="translate({x} {y}) scale({s})">'+path('M-5 0 Q-2 -30 -9 -58 L-2 -59 Q3 -42 5 -23 L14 0Z',trunk)+ellipse(-16,-51,21,24,leaf)+ellipse(8,-68,25,29,leaf)+ellipse(30,-48,18,22,leaf)+'</g>'
def scene(key):
 sky,haze,mid,near,dark,gold=PALETTES[key];r=random.Random(key)
 a=[f'<svg xmlns="http://www.w3.org/2000/svg" width="960" height="540" viewBox="0 0 960 540"><title>{key.replace("-"," ").title()} — Bellroot illustrated atlas</title><defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="{sky}"/><stop offset="1" stop-color="{haze}"/></linearGradient><linearGradient id="edge" x2="0" y2="1"><stop stop-color="{dark}" stop-opacity="0"/><stop offset="1" stop-color="{dark}" stop-opacity=".66"/></linearGradient></defs>',rect(0,0,W,H,"url(#sky)")]
 a+=[circle(705,112,64,gold,'opacity=".74"'),circle(705,112,83,gold,'opacity=".12"')]
 if key!="underroot":
  for i in range(6):
   x=r.randrange(-80,920);y=r.randrange(28,210)
   a+=[ellipse(x,y,r.randrange(35,105),r.randrange(6,19),haze,'opacity=".58"')]
 a+=[path('M0 290 Q120 155 252 240 T490 211 T738 190 T960 230 V540 H0Z',mid,'opacity=".65"'),path('M0 340 Q130 250 260 310 T550 275 T810 290 T960 260 V540 H0Z',near,'opacity=".78"')]
 if key=="chimecross":
  a+=[path('M0 386 Q220 290 480 366 T960 350 V540 H0Z',near),path('M390 540 Q445 465 570 408 T616 348 L641 348 Q602 443 530 540Z','#c7af7e')]
  for x,y,s in [(160,375,1.8),(255,350,1.4),(344,378,1.55),(608,350,1.35),(724,389,1.8),(832,370,1.4)]:a+=[house(x,y,s,"#c4a374","#865c4e" if x%2==0 else "#657d64")]
  a+=[house(485,362,2.4,"#d3b888","#536c63",tower=True),path('M470 232 Q485 211 500 232 V248 L505 254 H465 L470 248Z',gold),circle(485,258,4,gold)]
  for x,y in [(80,417),(910,410),(31,340),(370,340),(850,335)]:a+=[tree(x,y,1.25,mid)]
 elif key=="cloudgrove":
  a+=[path('M0 420 L96 325 188 355 275 270 391 353 463 315 536 364 645 280 754 360 880 260 960 342 V540 H0Z',near)]
  for x,y,s in [(178,354,1.4),(485,295,1.25),(760,322,1.6)]:
   a+=[path(f'M{x-84} {y} Q{x} {y+125} {x+84} {y} L{x+35} {y+74} {x-31} {y+74}Z',dark),ellipse(x,y,90,17,mid),house(x,y-10,s,"#d5c9a7","#536b86"),tree(x-61,y,1.1,mid)]
  a+=[line('M240 348 Q335 398 405 302 M555 299 Q645 351 677 326',gold,4),path('M625 162 Q665 130 707 162 L699 189 H634Z','#d1bd8e'),path('M665 154 L665 74 718 154Z',gold),line('M645 190 Q665 211 690 190',dark,3)]
 elif key=="lebellia":
  a+=[path('M0 383 Q480 302 960 383 V540 H0Z',near),ellipse(488,395,349,47,"#c0aa75"),ellipse(488,390,272,33,mid)]
  # Heartroot's vast forked trunk and luminous boughs.
  a+=[path('M404 410 Q457 348 444 252 Q421 181 349 128 Q405 143 459 196 Q445 106 454 28 Q482 100 488 182 Q520 99 600 54 Q557 115 529 206 Q600 157 665 151 Q582 195 539 263 Q518 348 588 410 L530 398 488 377 443 402Z','#725c46'),line('M482 365 Q464 270 483 173 M505 305 Q520 200 573 160',gold,4,'opacity=".8"')]
  for x,y,rx,ry in [(312,127,112,55),(436,60,121,51),(588,83,125,56),(659,153,98,43)]:a+=[ellipse(x,y,rx,ry,mid),ellipse(x-15,y-12,rx*.73,ry*.64,"#a4ad7a")]
  for i,x in enumerate([110,185,267,346,633,706,786,861]):
   a+=[house(x,391+abs(x-480)*.045,1.35 if i%2 else 1.65,"#c5b386","#47736f" if i%2 else "#887348",tower=i in [1,3,4,6])]
  a+=[path('M0 450 Q250 415 480 438 T960 450 V540 H0Z',dark),path('M400 540 L468 440 H504 L575 540Z','#b6a576')]
  for x in [210,345,615,750]:a+=[line(f'M{x} 450 V398',gold,3),rect(x-6,397,12,16,gold,3)]
 elif key=="willowmere":
  a+=[path('M0 365 Q240 335 480 390 T960 356 V540 H0Z','#416c69')]
  for i in range(24):
   x=r.randrange(0,910);y=r.randrange(392,535)
   a+=[line(f'M{x} {y} h{r.randrange(12,75)}',haze,1.7,'opacity=".35"')]
  for x,y,s in [(175,365,1.6),(370,348,1.35),(680,359,1.7),(830,367,1.2)]:
   a+=[line(f'M{x-25} {y} v35 M{x+25} {y} v35',dark,5),house(x,y,s,"#b4ae85","#537d6f")]
  a+=[line('M135 383 Q390 410 680 377 T900 382','#bca77c',11),path('M440 468 Q498 485 556 468 L536 484 H461Z','#a78b61'),line('M495 467 L524 435',gold,3)]
  for x in [27,90,580,925]:
   a+=[tree(x,365,1.6,near),line(f'M{x-30} 270 Q{x-53} 318 {x-34} 350 M{x+40} 267 Q{x+64} 315 {x+42} 349',mid,4)]
 elif key=="underroot":
  a+=[path('M0 0 H960 V180 L870 95 811 230 726 101 676 152 580 32 514 196 437 98 383 217 280 86 212 177 155 64 80 200 0 103Z',dark),path('M0 404 L85 327 150 383 261 295 354 369 499 327 610 379 734 289 857 367 960 309 V540 H0Z',near)]
  for x,y,h in [(125,445,48),(260,395,31),(740,422,49),(850,459,63),(370,461,24)]:
   a+=[path(f'M{x-17} {y} L{x-20} {y-h+14} {x} {y-h-17} {x+20} {y-h+14} {x+14} {y}Z',gold,'opacity=".78"'),line(f'M{x} {y-h-17} V{y}',haze,2)]
  a+=[path('M407 419 V260 Q480 167 553 260 V419 H522 V269 Q480 215 438 269 V419Z','#a49786'),path('M440 420 V276 Q480 226 520 276 V420Z',dark),circle(480,305,22,gold,'opacity=".8"'),line('M480 282 V328 M457 305 H503',dark,3)]
  a+=[path('M0 471 Q300 410 480 452 T960 470 V540 H0Z',dark)]
 elif key=="great-plains":
  a+=[path('M0 390 Q110 330 245 368 T500 335 T790 350 T960 330 V540 H0Z',near),path('M0 451 Q290 382 560 428 T960 402 V540 H0Z',dark),path('M395 540 Q520 458 587 420 L608 420 Q565 477 520 540Z','#b59b63')]
  for x,y in [(215,401),(315,380),(690,389),(805,409)]:
   a+=[path(f'M{x-38} {y} L{x} {y-60} {x+38} {y}Z','#d6b783'),path(f'M{x} {y-60} L{x+38} {y} H{x+5}Z','#a47e52'),line(f'M{x} {y-62} v-14',gold,2)]
  for i in range(29):
   x=r.randrange(25,935);y=r.randrange(425,540);h=r.randrange(8,30)
   a+=[line(f'M{x} {y} q-4 {-h*.6} -14 {-h}',"#d0b477",1.4,'opacity=".65"')]
  a+=[path('M720 249 q12 -12 24 0 q12 -12 24 0 q-14 -5 -24 7 q-10 -12 -24 -7Z',dark)]
 # silhouette foreground, decorative engraved border and tiny motes
 a+=[rect(0,385,W,155,"url(#edge)")]
 for i in range(48):
  x=r.randrange(18,943);y=r.randrange(38,512)
  a+=[circle(x,y,r.choice([.8,1.1,1.5,2]),gold,'opacity=".48"')]
 a+=[f'<rect x="13" y="13" width="934" height="514" rx="14" fill="none" stroke="{gold}" stroke-opacity=".6" stroke-width="2"/><rect x="21" y="21" width="918" height="498" rx="10" fill="none" stroke="{gold}" stroke-opacity=".3"/>']
 for x,y,sgn in [(30,30,1),(930,30,-1),(30,510,1),(930,510,-1)]:
  a+=[line(f'M{x} {y} h{sgn*34} m{-sgn*34} 0 q{sgn*26} 0 {sgn*26} {15 if y<100 else -15}',gold,2)]
 a+=['</svg>'];return ''.join(a)
if __name__=="__main__":
 for key in PALETTES:
  q=OUT/(key+".svg");q.write_text(scene(key),encoding="utf8");print(key,q.stat().st_size)
