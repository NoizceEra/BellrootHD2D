"""Full coverage helmet prototypes for Bellroot's stock frog, original 3D geometry."""
import math
import bpy

def build(rig,label,rh):
    h=rig["head"]
    ball,box,cone,rod,pivot=rh.ball,rh.box,rh.cone,rh.rod,rh.pivot
    def mesh(p,name,vs,faces,colors,inds=None,glow=False):
        m=bpy.data.meshes.new(name); m.from_pydata(vs,[],faces); m.update()
        o=bpy.data.objects.new(name,m); bpy.context.collection.objects.link(o); o.parent=p
        for c in colors: m.materials.append(rh.toon(c,glow))
        if inds:
            for f,i in zip(m.polygons,inds): f.material_index=i
        return o
    def line(p,points,r,colors):
        for j,(a,b) in enumerate(zip(points,points[1:])): rod(p,a,b,r,colors[j%len(colors)])
    def panel(p,name,points,y,colors,inset=0,nudge=0):
        # A surface patch mapped across the shell rather than a floating plane.
        cx=sum(x for x,z in points)/len(points); cz=sum(z for x,z in points)/len(points)
        points=[(cx+(x-cx)*(1-inset),cz+(z-cz)*(1-inset)) for x,z in points]
        # Densify boundary along every edge to follow shell curvature.
        v=[]
        for a,b in zip(points,points[1:]+points[:1]):
            for j in range(4):
                t=j/4
                x,z=a[0]*(1-t)+b[0]*t,a[1]*(1-t)+b[1]*t
                v.append((x,y(x,z)-nudge,z))
        return mesh(p,name,v,[tuple(range(len(v)-1,-1,-1))],colors,glow=True)

    # HOLLOW HARVEST: ridged gourd covering the original eyes, crown and cheeks.
    citrus=(220,112,39); skin=(238,137,49); red=(186,77,31)
    ochre=(174,70,25); brass=(241,170,66); black=(42,22,16)
    ember=(213,75,24); hot=(255,177,47); light=(255,228,103)
    vs=[]; fs=[]; ix=[]; L=24; K=96
    for j in range(L+1):
        t=-math.pi/2+math.pi*j/L
        for k in range(K):
            a=math.tau*k/K
            r=1+.066*math.cos(12*a)
            vs.append((.506*math.cos(t)*math.sin(a)*r,-.036-.454*math.cos(t)*math.cos(a)*r,.309+.375*math.sin(t)))
    for j in range(L):
        for k in range(K):
            n=(k+1)%K
            fs.append((j*K+k,j*K+n,(j+1)*K+n,(j+1)*K+k))
            bump=math.cos(12*(k+.5)*math.tau/K)
            ix.append(0 if bump>.63 else 2 if bump<-.8 else 1)
    mesh(h,"Ribbed pumpkin rind",vs,fs,[skin,citrus,red],ix)
    def fg(x,z):
        # Follow the ridges by recovering the projected longitude.
        base=math.sqrt(max(.001,1-((z-.309)/.375)**2))
        a=math.asin(max(-.98,min(.98,x/(.506*base))))
        for k in range(4):
            r=1+.066*math.cos(12*a)
            a=math.asin(max(-.98,min(.98,x/(.506*base*r))))
        return -.036-.454*base*math.cos(a)*(1+.066*math.cos(12*a))-.009
    for s in (-1,1):
        pts=[(s*.043,.414),(s*.226,.557),(s*.311,.372)]
        panel(h,"Carved eye rim",pts,fg,[black],nudge=.034)
        panel(h,"Amber inside eye",pts,fg,[ember],.23,.048)
        panel(h,"Warm core eye",pts,fg,[light],.49,.059)
    pts=[(-.052,.328),(0,.393),(.051,.329)]
    panel(h,"Notched nose",pts,fg,[black],nudge=.027)
    panel(h,"Notched amber",pts,fg,[hot],.42,.045)
    pts=[(-.301,.287),(-.22,.245),(-.156,.247),(-.156,.211),(-.084,.206),(-.082,.239),(.018,.226),(.024,.190),(.095,.199),(.095,.239),(.209,.257),(.302,.300),(.241,.193),(.161,.157),(.058,.144),(-.082,.15),(-.189,.165),(-.261,.206)]
    panel(h,"Carved crooked grin",pts,fg,[black],nudge=.036)
    panel(h,"Amber inside grin",pts,fg,[hot],.28,.052)
    cone(h,(0,-.03,.663),.107,.056,.09,(80,80,35),(.05,-.17,0))
    line(h,[(0,-.018,.667),(.012,-.012,.741),(.063,.014,.793),(.115,.035,.809)],.040,[(79,91,41),(120,125,60),(154,131,67)])
    line(h,[(-.044,-.045,.714),(-.143,-.101,.726),(-.192,-.115,.689),(-.165,-.134,.656)],.017,[(94,116,47),(156,165,78)])
    label("hollow-harvest")

    # BELLWARD GREATHELM: broad, octagonal greathelm with copper-trimmed eye slit.
    dark=(54,63,82); steel=(108,130,154); pale=(160,184,197)
    slate=(83,105,126); blue=(124,146,172); edge=(207,220,212)
    gold=(192,143,77); gold2=(144,93,51); hole=(16,23,36)
    # octagonal sections, front is index 0→1
    def ring(x,f,b,z,v=0):
        return [(-x*.68,f,z),(x*.68,f,z),(x,f*.61,z),(x,b*.66,z),(x*.68,b,z+v),(-x*.68,b,z+v),(-x,b*.66,z),(-x,f*.61,z)]
    rings=[ring(.432,-.42,.29,.045),ring(.487,-.489,.363,.205),ring(.487,-.488,.366,.567),ring(.448,-.424,.342,.679,.015),ring(.32,-.295,.267,.748,.014)]
    vs=sum(rings,[]); fs=[]; ix=[]
    for j in range(len(rings)-1):
        for i in range(8):
            n=(i+1)%8;fs.append((j*8+i,j*8+n,(j+1)*8+n,(j+1)*8+i));ix.append([1,4,3,3,2,3,0,0][i])
    fs.append(tuple(range(32,40)));ix.append(2)
    fs.append(tuple(range(7,-1,-1)));ix.append(0)
    mesh(h,"Octagonal helmet shell",vs,fs,[dark,steel,pale,slate,blue],ix)
    def flat(x,z):
        return -.501+(max(0,abs(x)-.331))*.76
    slit=[(-.382,.514),(-.306,.554),(0,.512),(.306,.554),(.382,.514),(.301,.460),(0,.470),(-.301,.460)]
    panel(h,"Cut eye slit",slit,flat,[hole],nudge=.018)
    for s in (-1,1):
        line(h,[(s*.023,-.529,.543),(s*.306,-.529,.584),(s*.407,-.457,.549)],.026,[gold,pale])
        line(h,[(s*.374,-.405,.645),(s*.452,-.224,.644),(s*.445,.218,.654),(s*.297,.344,.677)],.025,[gold2,gold,gold2])
        ball(h,(s*.391,-.457,.35),(.027,.022,.028),gold)
        for j in range(4):
            x=s*(.106+.054*j)
            box(h,(x,-.506,.264-(j%2)*.035),(.024,.043,.053),hole)
        line(h,[(s*.16,-.483,.098),(s*.396,-.439,.137),(s*.48,-.20,.188)],.024,[gold,pale])
    # Raised nose keel, crown plate seams, and small Bellkeeper emboss.
    mesh(h,"Riveted visor keel",[(0,-.555,.553),(-.056,-.511,.42),(.058,-.511,.42),(0,-.568,.25),(-.041,-.506,.277),(.042,-.506,.277)],[(0,1,3),(0,3,2),(1,4,3),(2,3,5)],[edge,pale,slate],[0,1,2,1])
    line(h,[(0,-.302,.746),(0,-.026,.771),(0,.237,.758)],.020,[pale,steel])
    arc=[(.065*math.sin(j*math.tau/12),.354,.47+.07*math.cos(j*math.tau/12)) for j in range(13)]
    line(h,arc,.016,[gold,pale,gold2])
    label("bellward-greathelm")

    # HUSHWOOD HOOD: layered fabric shroud with a recessed face shadow.
    forest=(42,57,63); moss=(61,87,81); pine=(77,114,98); cloth=(116,147,114)
    shade=(27,39,45); seam=(160,167,105); cord=(183,160,110); void=(19,27,34)
    # Opening ring, larger layered brow and a pointed hood that leans behind the head.
    section=[
      (0,-.433,.323,.400,.299),
      (0,-.383,.321,.461,.360),
      (-.018,-.108,.365,.504,.422),
      (-.045,.153,.36,.444,.418),
      (-.086,.328,.342,.305,.320),
      (-.09,.405,.327,.162,.192),
      (-.095,.44,.314,.008,.016),
    ]
    vv=[]; ff=[]; mi=[]; steps=24
    for x,y,z,rx,rz in section:
        for j in range(steps):
            a=j*math.tau/steps
            up=max(0,math.cos(a))
            vv.append((x+rx*math.sin(a),y+.060*abs(math.sin(a)),z+rz*math.cos(a)+.095*up**6))
    for i in range(len(section)-1):
        for j in range(steps):
            k=(j+1)%steps
            ff.append((steps*i+j,steps*i+k,steps*(i+1)+k,steps*(i+1)+j))
            mi.append(([2,1,3,1,0,1,0,1][j//3]) if i<=1 else ([1,2,1,0,3,0,1,0][j//3]))
    mesh(h,"Folded pointed hood",vv,ff,[forest,moss,pine,shade],mi)
    # Cloth veil sits just in front of the stock face; dark opening reads as depth.
    ball(h,(0,-.406,.315),(.387,.062,.313),void)
    ball(h,(0,-.407,.103),(.398,.109,.134),forest)
    line(h,[(-.404,-.363,.326),(-.361,-.407,.174),(-.254,-.463,.091),(-.057,-.518,.070),(.139,-.505,.094),(.347,-.420,.198),(.399,-.374,.325)],.026,[pine,cloth,moss,seam,moss,pine])
    line(h,[(-.083,-.471,.381),(-.177,-.468,.391),(-.242,-.455,.408)],.015,[cord,cloth])
    line(h,[(.076,-.472,.381),(.17,-.466,.389),(.228,-.456,.405)],.015,[cord,cloth])
    for s in (-1,1):
        ball(h,(s*.151,-.483,.411),(.032,.013,.018),(174,177,100),True)
        for i in range(4):
            x=s*(.253+.035*i)
            box(h,(x,-.461+.023*i,.137+.028*i),(.025,.018,.012),seam,(0,s*.48,0))
    ball(h,(.052,-.53,.080),(.054,.022,.042),(156,123,64))
    ball(h,(.055,-.55,.086),(.023,.010,.022),cord,True)
    label("hushwood-hood")
