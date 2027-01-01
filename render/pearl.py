import os,sys,numpy as np,moderngl as gl
from PIL import Image
from pathlib import Path
import subprocess,time
os.chdir(Path(__file__).parent)
pre='test' in sys.argv
W,H=(960,540) if pre else (2560,1440)
ctx=gl.create_standalone_context(require=330)
print(ctx.info['GL_RENDERER'],flush=True)
vs="""#version 330
out vec2 uv;
void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0,1);}
"""
def program(f,v=vs):return ctx.program(vertex_shader=v,fragment_shader=Path(f).read_text(encoding='utf-8-sig'))
pg=program('pearlHero.glsl')
ps=program('stars_f.glsl',Path('cam_stars.glsl').read_text(encoding='utf-8-sig'))
end=program('cam_lens.glsl')
rpg=program('brocade_f.glsl',Path('gossamer.glsl').read_text(encoding='utf-8-sig'))
silk=ctx.vertex_array(rpg,[])
silver=program('silver_f.glsl',Path('silver_v.glsl').read_text(encoding='utf-8-sig'))
flora=program('bloom_f.glsl',Path('orchard_v.glsl').read_text(encoding='utf-8-sig'))
silverpass=ctx.vertex_array(silver,[])
blossoms=ctx.vertex_array(flora,[])
veil=program('veil_f.glsl',Path('veil_v.glsl').read_text(encoding='utf-8-sig'))
veilVA=ctx.vertex_array(veil,[])
from silverchain import simulate
jewels=program('chain-fragment.glsl',Path('chain-vertex.glsl').read_text(encoding='utf-8-sig'))
beads=ctx.vertex_array(jewels,[])
threadframes=simulate() if 'check' not in sys.argv else {}
quad=ctx.vertex_array(pg,[])
post=ctx.vertex_array(end,[])
rng=np.random.default_rng(3811)
samples=ctx.buffer(rng.random((5200,4)).astype('f4').tobytes())
pv=ctx.vertex_array(ps,[(samples,'4f','rnd')])
tx=[]
for i,n in enumerate(['heaven','blossomRear','blossomSmile','lotusProfile','noiseTex','pet']):
 if n=='noiseTex':
  a=ctx.texture((256,256),1,rng.integers(256,size=(256,256),dtype='u1').tobytes())
 else:
  im=Image.open(n+'.png').convert('RGBA')
  a=ctx.texture(im.size,4,im.tobytes())
  a.repeat_x=a.repeat_y=False
 a.build_mipmaps()
 a.filter=(gl.LINEAR_MIPMAP_LINEAR,gl.LINEAR)
 tx.append(a)
 if n in ['lotusProfile','blossomSmile','blossomRear']:assert im.width>=1200 and im.height>=1200, 'low-resolution hero image'
 if n in pg:pg[n].value=i
 else:print('shader optimized out',n)
def target(dtype,depth=False):
 b=ctx.texture((W,H),4,dtype=dtype)
 b.repeat_x=b.repeat_y=False
 return ctx.framebuffer(color_attachments=[b],depth_attachment=ctx.depth_renderbuffer((W,H)) if depth else None),b
f1,a1=target('f2',True)
f2,a2=target('f2',True)
f3,a3=target('f1')
def render(t):
 for p in [pg,ps,end,silver,flora,veil]:
  p['t'].value=t
  if 'res' in p:p['res'].value=(W,H)
 for i,x in enumerate(tx):x.use(i)
 ctx.disable(gl.BLEND)
 f1.use()
 f1.clear(depth=1.)
 quad.render(vertices=3)
 if t<3.20:
  ctx.enable(gl.BLEND)
  ctx.blend_func=gl.ONE,gl.ONE
  silverpass.render(gl.TRIANGLES,vertices=768,instances=172)
  ctx.disable(gl.BLEND)
 frame=round(t*60)
 if frame in threadframes:
  ctx.enable(gl.BLEND)
  ctx.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA
  jewels['t'].value=t
  jewels['anchors'].write(threadframes[frame])
  beads.render(gl.TRIANGLES,vertices=6*(128+15))
  ctx.disable(gl.BLEND)
 if t>2.42:
  rpg['t'].value=t
  ctx.enable(gl.BLEND)
  ctx.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA
  silk.render(vertices=6*224*6,instances=16)
  ctx.disable(gl.BLEND)
 ctx.copy_framebuffer(f2,f1)
 a1.use(0)
 a1.filter=(gl.LINEAR,gl.LINEAR)
 f2.use()
 ctx.enable(gl.BLEND|gl.PROGRAM_POINT_SIZE)
 ctx.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA
 pv.render(gl.POINTS,vertices=4320)
 if t>2.35:
  blossoms.render(gl.TRIANGLES,vertices=480,instances=112)
 if 3.31<t<3.96 or 4.10<t<5.91:
  veilVA.render(gl.TRIANGLES,vertices=6*256*192)
 ctx.disable(gl.BLEND)
 a2.build_mipmaps()
 a2.use(0)
 f3.use()
 post.render(vertices=3)
 return f3.read(components=3,alignment=1)
if 'check' in sys.argv:
 ctx.enable(gl.BLEND)
 ctx.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA
 f3.use()
 # Different background plates must give identical results through the cloth at each cut.
 for i in [218,219,266,267]:
  veil['t'].value=i/60
  comps=[]
  for v in [0.,1.]:
   f3.clear(v,v,v,1.)
   veilVA.render(gl.TRIANGLES,vertices=6*256*192)
   comps.append(np.frombuffer(f3.read(components=3,alignment=1),dtype=np.uint8).reshape((H,W,3))[:,:,0].astype('i2'))
  d=np.abs(comps[0]-comps[1])
  assert d.max()==0, 'Cloth is not opaque during the change of pose'
  print('frame',i,'max uncovered contribution',d.max(),'nonzero pixels',int((d>0).sum()),'at subject',d[:,int(W*.3):].max())
elif pre:
 times=[i/60 for i in [200,210,214,218,219,223,227,230,235,243,250,256,260,263,266,267,269,271,274,277,280,284,287,291,294,297,301,306,311,317,325,348]]
 s=Image.new('RGB',(4*384,8*216))
 for j,t in enumerate(times):
  p=Image.frombytes('RGB',(W,H),render(t));s.paste(p.resize((384,216),Image.Resampling.LANCZOS),(j%4*384,j//4*216));p.save('pearlshot%02d.jpg'%j,quality=93)
 s.save('pearlboard.jpg',quality=94)
elif 'still' in sys.argv:
 for t in [3.88,4.06,4.24,6.28]:Image.frombytes('RGB',(W,H),render(t)).save('pearl-proof%.2f.png'%t)
else:
 fps=60
 ff=subprocess.Popen([os.environ.get('FFMPEG', 'ffmpeg'),'-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(fps),'-i','pipe:0','-an','-c:v','libx264','-crf','15','-preset','fast','-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709','-movflags','+faststart','pearl-raw.mp4'],stdin=subprocess.PIPE)
 start=time.time()
 for i in range(round(fps*8.0)):
  ff.stdin.write(render(i/fps))
  if i%60==0:print(i,round(time.time()-start,1),flush=True)
 ff.stdin.close()
 sys.exit(ff.wait())



