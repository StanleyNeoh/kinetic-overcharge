"""Build the expanded combat levels from the same plan used by the preview."""
from mesh import *

# Main structure, roofs, approach lights. Index by the original map, not elevation.
PALETTES = {
    'overcharge':('Porcelain', WHITE, 'Road', '545e74', MINT),
    'vertigo':('Glass','b68fae','Marble','f4dcda','ffb763'),
    'freefall':('Crag','ab977f','Grass','8fba49','ffc03b'),
    'velocity':('Container',ORANGE,'Road','586179',YELLOW),
    'rift':('Sandstone','9a4435','Sandstone','d97c51','ffc260'),
    'reactor':('Iron','4b5b7d','Iron','526789',AMBER),
    'undertow':('Iron','934632','Iron','647389',BLUE),
    'avalanche':('Alpine','94b2db','Snow','d5e6ff',ORANGE),
    'orbit':('Porcelain',WHITE,'Enamel','626885',LILAC),
    'neon-district':('Neon','39376b','Wet','404272',PINK)
}


def build(slug,plan):
    structure,body,roof,tint,hue=PALETTES[slug]
    wild=slug in ('freefall','rift','avalanche')
    for i,deck in enumerate(plan['decks']):
        p=V(deck['at'])
        w,h,d=deck['size']
        kind=deck['kind']
        accent = BLUE if slug=='neon-district' and (deck['sector']+round(p.y/180))%2 else hue
        if slug=='freefall' and kind=='concourse':
            cap,color='Marble','eee4c2'
        else:
            cap,color=roof,tint
        box(p-Y*(h*.5),(w,h,d),color,cap)
        # Silhouette only at this pass. Keep additional volume below the landing.
        if wild:
            if kind!='street':
                k=min(w,d)
                tube(p-Y*(h+k*.32),k*.19,k*.65,body,structure,7,k*.55)
                if slug=='rift':
                    tube(p-Y*(h+8),k*.51,8,'db8050',structure,8,k*.59)
                elif slug=='freefall' and kind=='concourse':
                    tube(p+X*(w*.5-1)-Y*69,4,138,BLUE,'Waterfall',8,8)
        else:
            if kind=='islet':
                height=20+(i*41)%77
                box(p-Y*(h+height*.5),(w*.71,height,d*.74),body,structure)
            elif kind in ('roof','concourse'):
                box(p-Y*(h+7),(w*.93,14,d*.95),body,structure)
            else:
                box(p-Y*(h+2),(w*.83,4,d*.83),GUN)
        if kind not in ('street','islet'):
            for s in (-1,1):
                box(p+V((0,-1.6,s*d*.5)),(w*.77,1.4,.8),accent,'Light')
                box(p+V((s*(w*.5-4),.045,0)),(.64,.075,d*.73),accent,'Light')
        if kind=='concourse':
            # Two exit marks frame the main landing in each district.
            for s in (-1,1):
                for q in (-1,1):
                    for j in range(3):
                        box(p+V((q*4,.065,s*(d*.28+j*4))),(9,.1,1.22),
                            accent,'Light',turn(Y,-s*q*.5))
    for b in plan['blocks']:
        p=V(b['at'])
        size=V(b['size'])
        if b['kind']=='cover':
            box(p,size,GUN if not wild else body,'Enamel' if not wild else structure)
            box(p+Y*(size.y*.5),(.85*size.x,.15,size.z),hue,'Light')
        else:
            box(p,size,body,structure)
    for start,end,width in plan['bridges']:
        a,b=V(start),V(end)
        z=(b-a).normalized()
        x=Y.cross(z).normalized()
        y=z.cross(x)
        rotation=Matrix((x,y,z)).transposed()
        center=(a+b)*.5-y*1.5
        length=(b-a).length
        box(center,(width,3,length),ALLOY if wild else tint,'Iron' if wild else roof,rotation)
        for side in (-1,1):
            box(center+x*(width*.5*side)+y*.67,(.64,.77,length),hue,'Light',rotation)
