"""Two anchored silver threads. Verlet integration at 240 Hz in head-local XYZ space."""
from math import sin,cos,exp
import numpy as np

def make_thread(start,end,first,last):
    a=np.r_[np.array(start)/1254.,0.]
    b=np.r_[np.array(end)/1254.,0.]
    n=32
    s=np.linspace(0,1,n+1)[:,None]
    phi=np.sin(s*np.pi)
    x=a+(b-a)*s
    x[:,1:2]+=.086*phi
    x[:,2:3]+=.023*phi
    length=np.linalg.norm(np.diff(x,axis=0),axis=1).sum()/n
    w=np.ones((n+1,1));w[0]=0;w[-1]=0;w[6:31:6]=.64
    prev=x.copy();dt=1./240.
    dt2=dt*dt
    cache={}
    for step in range(first*4-110,(last+1)*4):
        t=step*dt
        gust=exp(-((t-3.82)/.188)**2)+exp(-((t-4.66)/.22)**2)
        force=np.empty_like(x)
        force[:,0]=.64+1.18*sin(5.77*t)+3.02*gust
        force[:,1]=4.19-.59*sin(t*4.66)+.42*cos(6.61*t)
        force[:,2]=.91+1.76*cos(t*6.18)+1.84*gust
        vel=(x-prev)*.981
        prev=x.copy()
        x+=vel+force*dt2
        x[0]=a;x[-1]=b
        for k in range(9):
            vec=np.diff(x,axis=0)
            r=np.sqrt((vec*vec).sum(axis=1,keepdims=True))
            c=.906*vec*(1.-length/np.maximum(r,1e-8))/(w[1:]+w[:-1])
            x[:-1]+=c*w[:-1];x[1:]-=c*w[1:]
        if not step%4 and step>=first*4:
            assert np.allclose(x[0],a) and np.allclose(x[-1],b)
            assert np.isfinite(x).all() and x[:,1].max()<.74
            cache[step//4]=x.astype('f4').tobytes()
    return cache

def simulate():
    return {**make_thread([640.,446.],[983.,692.],219,266),
            **make_thread([728.,411.],[1020.,553.],267,479)}

