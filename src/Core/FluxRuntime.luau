--!nocheck
--!nolint
-- Generated Flux 0.6.0 runtime subset. See tools/vendor-flux.py.
--[[
MIT License

Copyright (c) 2025 Kohl (https://github.com/kohltastrophe)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
local a={cache={}}do do local function b()local c,d,e,f,g=game~=nil,1767225600,
1e-9,10000,os.clock local h=task local i=if c then(select(2,pcall(game.
GetService,game,'RunService')))else nil local j,k,l,m,n,o,p,q=not c,0,0,0,1,0,
false,0 local r,s,t,u=nil,nil,nil,nil local v=if c then warn else print local w,
x,y={},{},{}local z,A,B={},{},{}local C,D,E={},{},{}local function F(G)return if
type(G)=='thread'then G else coroutine.create(G)end@native local function G(H,I,
J)l+=1 local K=l while K>1 do local L=K//2 local M=w[L]if H>M or(H==M and I>=x[L
])then break end w[K],x[K],y[K],K=M,x[L],y[L],L end w[K],x[K],y[K]=H,I,J end
@native local function H()local I,J,K,L=w[1],x[1],y[1],l l=L-1 if L==1 then y[1]
=nil return I,J,K end local M,N,O,P=w[L],x[L],y[L],L-1 y[L]=nil local Q=1 while
true do local R=Q*2 if R>P then break end local S=R+1 local T=if S<=P and(w[S]<w
[R]or(w[S]==w[R]and x[S]<x[R]))then S else R local U,V=w[T],x[T]if M<U or(M==U
and N<=V)then break end w[Q],x[Q],y[Q],Q=U,V,y[T],T end w[Q],x[Q],y[Q]=M,N,O
return I,J,K end local function I(J,...)if coroutine.status(J)~='suspended'then
return elseif(c or not j)and h~=nil and h.spawn~=nil then h.spawn(J,...)return
end local K,L=coroutine.resume(J,...)if not K then v(debug.traceback(J,`[Flux] Clock: error in a resumed thread: {
L}`))end end local function J(K,L)if L~=nil then I(K,table.unpack(L,1,L.n))else
I(K)end end local function K(L,M,N,O)A[M],m=nil,m+1 z[M]=m G(k+(if L~=nil and L
==L and L>0 then L else 0),m,{M,N,O})end local function L()if not coroutine.
isyieldable()then return false elseif c then return true end local M,N=2,nil
while true do local O=debug.info(M,'f')if O==nil then break end N,M=O,M+1 end if
N==nil or debug.info(N,'s')=='[C]'then return true end local O,P=debug.info(N,
'a')return not(debug.info(N,'l')<=1 and O==0 and P)end local M={}@native
function M.now()return if j then k else g()end function M.wall()return if j then
d+k elseif c and workspace~=nil then workspace:GetServerTimeNow()else os.time()
end function M.delay(N,O,...)if not j then assert(h~=nil and h.delay~=nil,
'Clock.delay requires a task scheduler or Clock.manual(true)')return h.delay(N,O
,...)end local P=F(O)K(N,P,nil,if select('#',...)==0 then nil else(table.pack)(
...))return P end function M.wait(N)if not j then assert(h~=nil and h.wait~=nil,
'Clock.wait requires a task scheduler or Clock.manual(true)')return h.wait(N)end
assert(L(),
[[Clock.wait on a manual clock needs a yieldable coroutine; run it in a thread a step can resume]]
)K(N,coroutine.running(),k,nil)return coroutine.yield()end function M.defer(N,
...)if not j then if h~=nil and h.defer~=nil then return h.defer(N,...)end local
O=F(N)I(O,...)return O end local O=F(N)z[O],m=nil,m+1 A[O]=m B[o+1],B[o+2],B[o+3
],o=m,O,if select('#',...)==0 then nil else(table.pack)(...),o+3 return O end
function M.cancel(N)if j then z[N],A[N]=nil,nil end if(not j or c)and h~=nil and
h.cancel~=nil then if not j or coroutine.status(N)=='suspended'then h.cancel(N)
end elseif coroutine.status(N)=='suspended'then coroutine.close(N)end end
function M.connect(N,O)local P=if N=='Heartbeat'then D elseif N=='PreRender'or N
=='RenderStepped'then C else error(`Clock.connect: unknown phase "{N}" (PreRender, RenderStepped or Heartbeat)`
,2)local Q=not j assert(not Q or i~=nil,
[[Clock.connect requires Roblox RunService or Clock.manual(true)]])local R={fn=O
,active=true,live=Q,conn=nil}R.conn=if Q then i[N]:Connect(function(S)if not j
and R.active then O(S)end end)else nil P[#P+1]=R return function()if not R.
active then return end R.active=false if R.conn~=nil then R.conn:Disconnect()R.
conn=nil end local S=table.find(P,R)if S then table.remove(P,S)end end end
function M.slot()local N,O,P=nil,0,-1 local function Q()local R=N N,O=nil,O+1 if
R~=nil and R~=coroutine.running()and coroutine.status(R)=='suspended'then M.
cancel(R)end end local function R(S,T,...)P,N=S,if O==S then nil else N T(...)
end local function S(T,U,V,...)Q()local W=O local X=if T then M.delay(U,R,W,V,
...)else M.defer(R,W,V,...)N=if P~=W and O==W then X else N end if t~=nil and t(
)~=nil and u~=nil then u(Q)end return table.freeze({defer=function(T,...)S(false
,nil,T,...)end,delay=function(T,U,...)S(true,T,U,...)end,cancel=Q,Destroy=Q,
active=function()local T=N~=nil and not(j and z[N]==nil and A[N]==nil)and
coroutine.status(N)=='suspended'N=if T then N else nil return T end})end
function M.manual(N)if N==j then return elseif N then k,j=math.max(k,g()),true
else M.reset()j=false end if r~=nil then r(j)end end function M.isManual()return
j end function M.drain()local N=0 while n<=o do N+=1 if N>f then table.clear(B)
table.clear(A)n,o=1,0 error(`Clock.drain: deferred work did not settle after {f} calls`
,2)end local O,P,Q=B[n],B[n+1],B[n+2]B[n+1],B[n+2],n=nil,nil,n+3 if A[P]==O then
A[P]=nil J(P,Q)end end n,o=1,0 end local function N(O,P,Q)local R=#O if R==0
then return true end table.move(O,1,R,1,E)for S=1,R do local T=E[S]E[S]=nil if T
.active then T.fn(P)if q~=Q or not j then for U=S+1,R do E[U]=nil end return
false end end end M.drain()return q==Q and j end local function O(P)local Q,R,S=
q,m,math.max(e,math.abs(k)*1e-12)local T,U=nil,0 while l>0 and w[1]<=k+S do
local V,W,X=H()local Y=X[1]if z[Y]~=W then continue elseif W>R then local Z=T or
{}T,Z[U+1],Z[U+2],Z[U+3],U=Z,V,W,X,U+3 continue end z[Y]=nil if X[2]then I(Y,k-X
[2])else J(Y,X[3])end if q~=Q or not j then return end end if T~=nil then for V=
1,U,3 do if z[T[V+2][1] ]==T[V+1]then G(T[V],T[V+1],T[V+2])end end end M.drain()
if q~=Q or not j or not N(C,P,Q)then return elseif s then s(P)if q~=Q or not j
then return end M.drain()end if q==Q and j then N(D,P,Q)end end function M.step(
P,Q)assert(j,[[Clock.step needs a manual clock; call Clock.manual(true) first]])
assert(not p,'Clock.step cannot be called re-entrantly')local R=if Q==nil then 1
/60 else Q assert(type(P)=='number'and P>=0 and P<math.huge,
'Clock.step: seconds must be a finite non-negative number')assert(type(R)==
'number'and R>0 and R<math.huge,
[[Clock.step: the frame length must be a finite positive number]])local S,T=k,
math.max(math.ceil(P/R-e),1)p=true local U,V=(pcall)(function()for U=1,T do if
not j then break end k=if U==T then S+P else S+U*R O(if U<T then R else math.
max(P-(T-1)*R,0))end end)p=false if not U then error(V,0)end end function M.
reset()q+=1 local P=coroutine.running()for Q,R in{z,A}do for S in R do if S~=P
and coroutine.status(S)=='suspended'then local T=pcall(coroutine.close,S)end end
table.clear(R)end for Q=1,l do y[Q]=nil end l,n,o=0,1,0 table.clear(B)for Q,R in
{C,D}do local S=1 for T=1,#R do local U=R[T]if U.live and U.active then R[S],S=U
,S+1 else U.active=false end end for T=S,#R do R[T]=nil end end end return table
.freeze({Clock=table.freeze(M),_internal=table.freeze({setFrame=function(P)s=P
end,setManualHook=function(P)r=P end,setReport=function(P)v=P end,setOwnerHooks=
function(P,Q)t,u=P,Q end,spawn=function(P,...)if(c or not j)and h~=nil and h.
spawn~=nil then return h.spawn(P,...)end local Q=F(P)I(Q,...)return Q end})})end
function a.a()local c=a.cache.a if not c then c={c=b()}a.cache.a=c end return c.
c end end do local function b()local c=a.a()local d=c.Clock local e=game~=nil
local f=warn or print local g=nil local function h(...)local i=g if i then local
j=table.pack(...)for k=1,j.n do j[k]=tostring(j[k])end i(table.concat(j,' ',1,j.
n))return end f(...)end c._internal.setReport(h)local function i()local j=if
Enum~=nil then(Enum).ContentSourceType else nil local k=if j then j.None else
table.freeze({Name='None',Value=0})local l=if j then j.Uri else table.freeze({
Name='Uri',Value=1})local m=if j then j.Object else table.freeze({Name='Object',
Value=2})local n=table.freeze({__type='Content',__eq=function(n,o)return type(n)
=='table'and type(o)=='table'and n.SourceType==o.SourceType and n.Uri==o.Uri and
n.Object==o.Object end,__tostring=function(n)return if n.Uri~=nil then n.Uri
elseif n.Object~=nil then tostring(n.Object)else''end})local function o(p,q,r)
return table.freeze(setmetatable({SourceType=p,Uri=q,Object=r},n))end local p=o(
k,nil,nil)return table.freeze({none=p,fromUri=function(q)return if q==''then p
else o(l,q,nil)end,fromAssetId=function(q)return o(l,`rbxassetid://{q}`,nil)end,
fromObject=function(q)return if q==nil then p else o(m,nil,q)end})end local j={
isRoblox=e,warn=h,clock=d.now,typeof=typeof,Instance=if e then Instance else nil
,traceback=function(j,k)return if type(j)=='string'then debug.traceback(j,k)else
j end,setWarnHook=function(j)g=j end,task=table.freeze({spawn=c._internal.spawn,
defer=d.defer,delay=d.delay,wait=d.wait,cancel=d.cancel}),Color3=Color3,UDim=
UDim,UDim2=UDim2,Vector2=Vector2,Vector3=Vector3,CFrame=CFrame,Rect=Rect,
NumberRange=NumberRange,Font=Font,TweenInfo=TweenInfo,Enum=Enum,ColorSequence=
ColorSequence,ColorSequenceKeypoint=ColorSequenceKeypoint,NumberSequence=
NumberSequence,NumberSequenceKeypoint=NumberSequenceKeypoint,Content=if(Content)
~=nil then Content else i(),services=if e then setmetatable({},{__index=function
(j,k)local l,m=pcall(game.GetService,game,k)if l and m~=nil then j[k]=m return m
end return nil end})else{}}local k={'isRoblox','typeof','Color3','UDim','UDim2',
'Vector2','Vector3','CFrame','Rect','NumberRange','Font','TweenInfo','Enum',
'ColorSequence','ColorSequenceKeypoint','NumberSequence',
'NumberSequenceKeypoint','Content'}local l={}for m,n in k do l[n]=true end j.
Public=(table.freeze((setmetatable({},table.freeze({__index=function(m,n)return
if l[n]then j[n]else nil end,__newindex=function(m,n)error(`Flux.Compat is read-only (attempted to assign key "{
tostring(n)}")`,2)end,__iter=function()local m=0 return function()m+=1 local n=k
[m]return n,if n~=nil then j[n]else nil end end})))))function j.getService(m)
return j.services[m]end function j.requireRoblox(m)if j.Instance==nil then
error(`{m} requires a Roblox environment`,3)end end if e then table.freeze(j)end
return j end function a.b()local c=a.cache.b if not c then c={c=b()}a.cache.b=c
end return c.c end end do local function b()local c=a.b()local d,e=c.isRoblox,c.
typeof@native local function f(g)local h=typeof(g)return if h=='table'and not d
then e(g)else h end local g=if d then(game).Destroy else function(g)g:Destroy()
end local function h(i,j)return i[j]end local i=setmetatable({},{__mode='k'})
local j={'Destroy','destroy','Disconnect','disconnect'}local k={}local function 
l(m)for n,o in j do local p=m[o]if type(p)=='function'then return p end end
return nil end local function m(n,o)if getmetatable(n)==nil then return if o
then l(n)else nil,true end local p,q=pcall(l,n)if p then return q,true end for r
,s in j do local t=if o then rawget(n,s)else nil if type(t)=='function'then
return t,true end local u,v=pcall(h,n,s)if u and type(v)=='function'then return
v,true end end return nil,false end local function n(o)if rawget(o,1)~=nil then
return true,true end local p,q=true,nil if getmetatable(o)~=nil then p,q=pcall(h
,o,1)if p and q~=nil then return true,true end end for r in next,o do if type(r)
=='number'then return true,p end end return false,p end local function o(p,...)
local q,r=xpcall(p,c.traceback,...)if not q then c.warn(`[Flux] cleanup error:\n{
r}`)end end local p local function q(r)if not k[r]then k[r]=true local s,t=
pcall(function()for s,t in r do if type(s)=='number'then p(t)end end end)k[r]=
nil if not s then error(t,0)end end end local function r(s)local t=m(s,true)if t
~=nil then t(s)elseif n(s)then q(s)end end local function s(t)if t.Connected
then t:Disconnect()end end function p(t)local u=f(t)if u=='function'then o(t)
elseif u=='table'then local v=getmetatable(t)local w=i[t]or(if v~=nil then i[v]
else nil)if w~=nil then o(w,t)elseif v==nil and l(t)==nil then if n(t)then q(t)
end else o(r,t)end elseif u=='Instance'then local v,w=(xpcall)(g,c.traceback,t)
if not v and not(d and type(w)=='string'and string.find(w,'is locked',1,true)~=
nil)then c.warn(`[Flux] cleanup error:\n{w}`)end elseif u=='RBXScriptConnection'
then o(s,t)elseif u=='userdata'then local v=m(t,false)if v~=nil then o(v,t)end
elseif u=='thread'and coroutine.status(t)=='suspended'then o(c.task.cancel,t)end
end local function t(u)local v=f(u)if v=='table'then local w=getmetatable(u)if i
[u]~=nil or(w~=nil and i[w]~=nil)then return true end local x,y=m(u,true)if x~=
nil then return true end local z,A=n(u)return z or(w==nil and y and A and next(u
)==nil)elseif v=='userdata'then return m(u,false)~=nil end return v=='function'
or v=='Instance'or v=='RBXScriptConnection'or v=='thread'end return table.
freeze({_internal=table.freeze({kindOf=f,register=function(u,v)i[u]=v end,
isCleanable=t,clean=p})})end function a.c()local c=a.cache.c if not c then c={c=
b()}a.cache.c=c end return c.c end end do local function b()local c=a.b()local d
=nil local e,f=nil,nil local function g(h,i,j,...)d=h if f~=nil then f(h,i)end
if not j then error((...),0)end return...end local function h(i,j,...)local k=d
d=i return g(k,if e~=nil then e(i)else nil,xpcall(j,c.traceback,...))end local i
={}i.__index=i@native function i.get(j)local k=d while k do if k.key==j then
return k.value end k=k.parent end return j.default end function i.provide(j,k,l)
if type(l)~='function'then error(
'Context:provide() expects a function as its second argument',2)end return h({
parent=d,key=j,value=k},l)end local function j(k)return(table.freeze(
setmetatable({default=k},i)))end local function k(l)if type(l)~='function'then
error('Flux.bindContext expects a function',2)end local m=d return function(...)
if d==m then return l(...)end return h(m,l,...)end end table.freeze(i)return
table.freeze({context=j,bindContext=k,_internal=table.freeze({current=@native
function()return d end,setCurrent=@native function(l)d=l end,setHooks=function(l
,m)e,f=l,m end})})end function a.d()local c=a.cache.d if not c then c={c=b()}a.
cache.d=c end return c.c end end do local function b()local function c()end
local function d(e)return function(f,g,h)local i,j,k,l=nil,nil,false,false
return e.computed(function()local m,n,o=e.runProtected(f)if m then return n
elseif o==nil then return nil elseif type(g)~='function'then return g end if i==
nil and not k then local p=e.signal(0)i=p j=function()if k then return elseif l
then e.warn(
[[[Flux] Flux.safe: reset() called synchronously inside fallback; call reset() asynchronously or from an event handler]]
)else p:set(p:peek()+1)end end e.onDestroy(o,function()k=true p:Destroy()end)end
if i~=nil then i:get()end l=true local p,q=pcall(e.recover,o,g,n,j or c)l=false
if not p then error(q,0)end return q end,h)end end return table.freeze({create=d
})end function a.e()local c=a.cache.e if not c then c={c=b()}a.cache.e=c end
return c.c end end do local function b()local c=a.c()local d=a.b()local e=a.d()
local f=a.e()local g=a.a()local h,i,j=d.typeof,d.traceback,d.warn local k,l,m,n=
c._internal.kindOf,c._internal.register,c._internal.isCleanable,c._internal.
clean local o,p,q,r,s,t,u,v,w,x,y=1,2,3,4,5,6,7,8,9,10,11 local z,A,B,C=3,5,6,3
local D,E,F,G=1,4,5,6 local H,I,J,K,L,M,N=math.huge,-1,-1,-2,-3,-4,-1073741824
local O,P,Q,R=100,32,2,2^30 local S,T,U,V,W={},{},{},{},{}local X=
'Flux detected a circular dependency between computeds'local Y,Z,_,aa,ab=1,0,H,M
,0 local ac=setmetatable({},{__mode='k'})local ad=table.create(4096,false)local
ae,af,ag,ah,ai={},1,0,0,false local aj=nil local ak,al,am,an=0,0,false,false
local ao,ap,aq={},{},{}local ar,as,at,au,av=nil,0,nil,-1,0 local aw,ax,ay,az=nil
,nil,false,nil local aA,aB,aC=nil,nil,nil local aD,aE={},{0,nil,-1,true,false,-1
}local aF,aG,aH,aI,aJ=0,-1,-1,nil,false local aK=nil local aL,aM,aN,aO=0,0,0,0
local aP,aQ,aR,aS,aT,aU,aV=false,false,false,false,false,false,false local aW,aX
=nil,nil@native local function aY()return _~=H or af<=ag end@native local 
function aZ()if aj~=nil and not ai and aY()then(aj)()end end@native local 
function a_(a0)if aX~=a0 then aX=a0 e._internal.setCurrent(a0)end end@native
local function a0(a1)local a2=a1[p]if a2==nil then local a3=a1[r]return a3~=nil
and a3>0 end return a2~=H and a2~=I and a1[r]~=nil and a1[r]~=false end@native
local function a1(a2)return a0(rawget(a2,1))end@native local function a2()return
if ay then aw else(ar or aw)end@native local function a3(a4)local a5=a4[p]return
if a5==nil then a4[r]==nil else not a4[if a5==H then D else u]end@native local 
function a4(a5,a6)return a5==a6 or(type(a5)=='number'and a5~=a5 and type(a6)==
'number'and a6~=a6)end@native local function a5(a6)return a6[r]~=false and a6[r]
~=nil end local function a6()aL-=1 if aL==0 then aP=false end end local function 
a7()aM-=1 if aM==0 then aQ=false end end local function a8(a9,ba,bb)for bc=ba,bb
do a9[bc]=nil end end local function a9()end@native local function ba()if aK~=
nil and ar==nil and aF==0 and not ai then while aK~=nil do local bb=aK aK=nil
for bc=1,#bb do bb[bc]()end end end end e._internal.setHooks(function(bb)local
bc=aU aX,ax,aU=bb,nil,true return bc end,function(bb)aX,ax,aU=bb,nil,ay or bb~=
nil end)@native local function bb(bc)if not bc[w]then local bd=bc[p]bc[w],ad[bd]
=ad[bd]or true,bc if bd<_ then _,aa=bd,bd+N end if bd>ab then ab=bd end end end
@native local function bc(bd,be,bf,bg,bh)if bg>0 then local bi=bh[s]if bi==bg
then return true elseif be==Q and bi<bg then return false end end for bi=if bd[p
]==H then G else y,(if be==Q then bf[1]else be)-2,2 do if bd[bi]==bh then return
true end end if be==Q then for bi=3,bf[2]do if bf[bi]==bh then return true end
end end return false end local function bd(be,...)an,am=true,true local bf=(aq[
be]or 0)+1 aq[be]=bf if bf>O then ar,as,at,az=be,be[v],nil,be error(
'Flux detected a cyclic or unstable computed in stabilize()',0)end end@native
local function be(bf)if bf[q]~=0 then bf[q]=0 if bf[p]==H then ag+=1 ae[ag]=bf
else bb(bf)end end end@native local function bf(bg,bh,bi,...)if bh~=nil then
local bj=aD[bh]if bj~=nil and(not bj[4]or bc(bh,bj[1],bj[2],bj[3],bg))then bj[5]
=true end return false end for bj,bk in aD do if(not bi or not bk[5])and bk[4]
and bc(bj,bk[1],bk[2],bk[3],bg)then if not bi then return true end bk[5]=true
end end return false end@native local function bg(bh,bi,bj)if bh==bj then if ar
~=nil or bc(bh,as,at,au,bi)then aC=bh end elseif aF>0 and aD[bh]~=nil then bf(bi
,bh,true)else be(bh)end end@native local function bh(bi,bj)local bk,bl=ar,aA for
bm=B,bj+A do local bn=bi[bm]if bn~=bk then if bl==nil then be(bn)else bg(bn,bi,
bl)end end end end@native local function bi(bj)local bk=ar if bk and bc(bk,as,at
,au,bj)then if bk[p]==H then aC=bk else be(bk)end elseif bk==nil and aA~=aB and
aC~=aA and(az==nil or az==aA)and bc(aA,as,at,au,bj)then aC=aA end if aF>0 and Y
~=aH then bf(bj,nil,true)end end local function bj(bk,bl,bm,bn,bo,bp,bq,...)if
bq and aF>0 and aD[bk]~=nil then return nil end local br=if aF==0 then aE else{
bl,bm,bn,bo,false,aH}if aF==0 then br[1],br[2],br[3],br[4],br[5],br[6],aH=bl,bm,
bn,bo,false,aH,bp else aH=-1 end aD[bk],aF,aB=br,aF+1,U if bq then aA=U end
return br end local function bk(bl,bm,...)local bn=bm[5]aH,aD[bl],aF=bm[6],nil,
aF-1 if bm==aE then aE[2],aE[4],aE[5]=nil,true,false end if aF==0 then aB=nil
end return bn end local function bl(bm,bn)bm[p]=bn if bm[q]<=M then bm[q]=bn+N
end end local function bm(bn,bo)local bp,bq=(xpcall)(bn,i)if not bp then j(`[Flux] {
bo} error:\n{bq}`)end end local bn do local bo,bp={},{}local bq=false@native
function bn(br,bs,bt)local bu=bt==nil if not bu then if br==bt then return false
end bl(br,bs)local bv=br[r]if not bv or(bv[p]and bv[p]>(bs))then return true end
end local bv,bw,bx=if bq then{}else bo,if bq then{}else bp,bq local by=if bu
then{}else nil bq,bv[1],bw[1]=true,br,bs or br[p]local bz=1 while bz>0 do local
bA,bB=bv[bz],bw[bz]bv[bz],bz=nil,bz-1 local bC=bA[r]if bu then if by[bA]or not
bB or bB==H or not bC then continue end by[bA]=true else if bA==bt then a8(bv,1,
bz)bq=bx return false elseif bA~=br then if bA[p]>=bB then continue end bl(bA,bB
)end if not bC then continue end end local bD=not bC[p]for bE=C,if bD then bC[1]
else C do local bF=if bD then bC[bE]else bC local bG=bF[p]if bu then if bG~=H
then if bG<=bB then bl(bF,bB+1)by[bF]=nil end bz+=1 bv[bz],bw[bz]=bF,bF[p]end
elseif bG<=bB then bz+=1 bv[bz],bw[bz]=bF,bB+1 end end end bq=bx return true end
end local bo=0 local bp local bq local br do local bs={}local bt,bu=1,0 local 
function bv(bw,bx)local by,bz,bA,bB,bC,bD,bE,bF=ar,az,aA,aw,ay,aX,aU,ax ar,az,aA
,aw,ay,aU,ax=nil,nil,aB,nil,false,false,nil a_(nil)if bw then bm(bw,bx)else
while bt<=bu do local bG=bs[bt]bs[bt],bt=nil,bt+1 local bH=bG.hooks if bH then
bH[4]=false if bH[5]then bG.hooks=nil end local bI=a0(bG)if bI~=bH[3]then bH[3]=
bI local bJ=bH[if bI then 1 else 2]if bJ then bm(bJ,if bI then'onObserved'else
'onUnobserved')end end end end bt,bu=1,0 end a_(bD)ar,az,aA,aw,ay,aU,ax=by,bz,bA
,bB,bC,bE,bF end bp=bv function bq(...)if bo==1 and bu>=bt then bv(nil,nil)end
bo-=1 end function br(bw,...)local bx=bw.hooks if not bx or(not bx[1]and not bx[
2])then return elseif not bx[4]then bx[4],bu=true,bu+1 bs[bu]=bw end if bo==0
then bo=1 bq()end end end@native local function bs(bt,bu,bv,bw)local bx=bt[p]==H
for by=if bx then G else y,bt[if bx then E else v]-2,2 do if bt[by]==bu and bt[
by+1]==bv then bt[by+1]=bw return end end end local bt={}local bu local bv
@native local function bw(bx,by)local bz=bx[p]if not bz then local bA=bx[r]if bA
==nil then return 0 end local bB=bA+1 bx[r],bx[bB+A]=bB,by if aP and bB==1 then
br(bx)end return bB elseif bx==by then return-1 end local bA=bx[r]local bB if bA
==nil then return 0 elseif not bA then bB=C if not bu(bx,by)then return-1 end bz
=bx[p]elseif bA==V then return-1 elseif bA[p]then bx[r],bB={4,false,bA,by,nil,
nil,nil,nil},4 else bB=bA[1]+1 bA[1],bA[bB]=bB,by end if bz>=by[p]then local bC=
by[r]if bC and bC~=V then if not bn(by,bz+1,bx)then if not bA then bx[r]=false
bv(bx)elseif bA[p]then bx[r]=bA else bA[bB],bA[1]=nil,bB-1 end if by[r]then bn(
by)end return-1 end else by[p]=bz+1 end end return bB end@native local function 
bx(by,bz,bA)if not by[p]then local bB=by[r]if bB==nil then return end local bC=
bB+A if bA~=bB then local bD=by[bC]by[bA+A]=bD bs(bD,by,bB,bA)end by[bC],by[r]=
nil,bB-1 if aP and bB==1 then br(by)end return end local bB=by[r]if bB==bz then
by[r]=false bv(by)return elseif not bB or bB[p]then return end local bC=bB[1]if
bA~=bC then local bD=bB[bC]bB[bA]=bD bs(bD,by,bC,bA)end bB[bC]=nil if bC==C then
by[r]=false bv(by)else bB[1]=bC-1 end end do local by,bz,bA={},{},{}local bB=
false local function bC()if aP then bo+=1 return true end return false end
@native local function bD(bE,bF,bG)local bH=bE[q]if bH==Y then bE[q]=bE[p]+N
elseif bH~=K and bH~=L then local bI=bH==0 or bH==J if not bI then for bJ=y,bF,2
do local bK=bE[bJ]local bL=if bK[p]then bK[t]else bK[z]if bL==nil or bL>bH then
bI=true break end end end if bI then bE[q],Y=0,Y+1 bb(bE)aZ()end end if bG then
br(bE)bq()end end local function bE(bF,bG,bH,bI,bJ,bK,bL,bM)bH[bK]=bL for bN=bK,
1,-1 do local bO=bG[bN]bG[bN]=nil for bP=bH[bN]-2,y,-2 do bx(bO[bP],bO,bO[bP+1])
bO[bP+1]=0 end bO[r]=false if bI[bN]then bq()end end bB=bJ if bM and bF[p]~=H
and bF[r]then bn(bF)end return false end local function bF(bG,bH,bI,bJ,bK)for bL
=bI,y,-2 do bx(bG[bL],bG,bG[bL+1])bG[bL+1]=0 end bG[r]=false if bJ then bq()end
if bK and bH[p]~=H and bH[r]then bn(bH)end return false end@native local 
function bG(bH,bI)local bJ,bK=bC(),bB local bL,bM,bN=if bK then{}else by,if bK
then{}else bz,if bK then{}else bA bH[r],bB,bL[1],bM[1],bN[1]=if bJ then bI else
V,true,bH,y,bJ local bO=1 while bO>0 do local bP,bQ,bR=bL[bO],bM[bO],false local
bS=bP[v]-2 while bQ<=bS do local bT=bP[bQ]if not bT[p]then local bU=bT[r]if bU
then local bV=bU+1 bT[r],bT[bV+A],bP[bQ+1]=bV,bP,bV if bN[bO]and bV==1 then br(
bT)end else bP[bQ+1]=0 end bQ+=2 elseif bT[r]==false then local bU=bC()bT[r],bM[
bO],bO=if bU then bP else V,bQ,bO+1 bL[bO],bM[bO],bN[bO],bR=bT,y,bU,true break
else local bU=bw(bT,bP)if bU<0 then return bE(bI,bL,bM,bN,bK,bO,bQ,false)end bP[
bQ+1],bQ=bU,bQ+2 end end if not bR then local bT=bN[bO]bP[r]=if bO>1 then bL[bO-
1]else bI if not bT and bP[q]==Y then bP[q]=bP[p]+N else bD(bP,bS,bT)end bL[bO],
bO=nil,bO-1 if bO>0 then local bU,bV,bW=bL[bO],bM[bO],bP[p]bU[bV+1],bM[bO]=C,bV+
2 if bW>=bU[p]then if bU[r]==V then bU[p]=bW+1 elseif not bn(bU,bW+1,bP)then
return bE(bI,bL,bM,bN,bK,bO,bV+2,true)end end end end end bB=bK return true end
@native function bu(bH,bI,bJ)local bK=bJ or 0 if bK>=64 then return bG(bH,bI)end
local bL=aP if bL then bo+=1 end bH[r]=if bL then bI else V local bM=bH[v]-2 for
bN=y,bM,2 do local bO=bH[bN]if not bO[p]then local bP=bO[r]if bP then local bQ=
bP+1 bO[r],bO[bQ+A],bH[bN+1]=bQ,bH,bQ if bL and bQ==1 then br(bO)end else bH[bN+
1]=0 end elseif bO[r]==false then if not bu(bO,bH,bK+1)then return bF(bH,bI,bN-2
,bL,false)end bH[bN+1]=C local bP=bO[p]if bP>=bH[p]then if bH[r]==V then bH[p]=
bP+1 elseif not bn(bH,bP+1,bO)then return bF(bH,bI,bN,bL,true)end end else local
bP=bw(bO,bH)if bP<0 then return bF(bH,bI,bN-2,bL,false)end bH[bN+1]=bP end end
bH[r]=bI if not bL and bH[q]==Y then bH[q]=bH[p]+N else bD(bH,bM,bL)end return
true end@native local function bH(bI)local bJ,bK=bC(),bB local bL,bM,bN=if bK
then{}else by,if bK then{}else bz,if bK then{}else bA bB,bL[1],bM[1],bN[1]=true,
bI,bI[v]-2,bJ local bO=1 while bO>0 do local bP,bQ,bR,bS=bL[bO],bM[bO],bN[bO],
false while bQ>=y do local bT,bU=bP[bQ],bP[bQ+1]local bV=bT[r]if bV==bU and not
bR then bT[bU+A],bT[r],bQ=nil,bU-1,bQ-2 elseif bV==bP then local bW=bC()bT[r],bM
[bO],bO=false,bQ-2,bO+1 bL[bO],bM[bO],bN[bO],bS=bT,bT[v]-2,bW,true break else
bx(bT,bP,bU)bQ-=2 end end if not bS then local bT=bP[q]if bT<=aa or(bT>0 and _==
H)then bP[q]=Y elseif bT<=M then Y+=1 bP[q]=Y-1 elseif bT==J then bP[q]=0 elseif
bT==L then bP[q]=K end if bR then br(bP)bq()end bL[bO],bO=nil,bO-1 end end bB=bK
end@native function bv(bI,bJ)local bK=bJ or 0 if bK>=64 then bH(bI)return end
local bL=aP if bL then bo+=1 end for bM=bI[v]-2,y,-2 do local bN,bO=bI[bM],bI[bM
+1]local bP=bN[r]if bP==bO and not bL then bN[bO+A],bN[r]=nil,bO-1 elseif bP==bI
then bN[r]=false bv(bN,bK+1)else bx(bN,bI,bO)end end local bM=bI[q]if bM<=aa or(
bM>0 and _==H)then bI[q]=Y elseif bM<=M then Y+=1 bI[q]=Y-1 elseif bM==J then bI
[q]=0 elseif bM==L then bI[q]=K end if bL then br(bI)bq()end end end local by do
local bz={}local bA=false@native local function bB(bC,bD,bE)bx(bC,bD,bE)if bC[x]
==false then bC[x]=nil end end@native function by(bC,bD,bE,bF,bG,bH)local bI=aP
and bH if bI then bo+=1 end local bJ=false if not bG then if bF>bE then if bH
then for bK=bE,bF-2,2 do local bL=bw(bC[bK],bC)if bL<0 then a8(bC,bK,bF-1)bF,as,
at,bJ=bK,bK,nil,true break end bC[bK+1]=bL end end else for bK=bE-2,bF,-2 do if
bH then bB(bC[bK],bC,bC[bK+1])end bC[bK],bC[bK+1]=nil,nil end end bC[bD]=bF
elseif not bH then local bK=bF for bL=3,bG[2]do bC[bK],bC[bK+1],bG[bL],bK=bG[bL]
,0,nil,bK+2 end bt,bC[bD]=bG,bK a8(bC,bK,bE-1)else local bK,bL=bG[2],bE-bF if bL
==2 and bK==3 then local bM,bN,bO=bC[bF],bC[bF+1],bG[3]bG[3],bt=nil,bG local bP=
bw(bO,bC)if bP<0 then as,at,bJ=bE,nil,true else bC[bF],bC[bF+1]=bO,bP bB(bM,bC,
bN)end else local bM,bN=if bA then{}else bz,bA bA=true table.move(bC,bF,bE-1,1,
bM)local bO,bP=bF,1 for bQ=3,bK do local bR=bG[bQ]bG[bQ]=nil local bS,bT=0,bP+2
if bT<=bL and bM[bT]==bR then bS,bM[bT],bP=bM[bT+1],false,bT else for bU=1,bL,2
do if bM[bU]==bR then bS,bM[bU],bP=bM[bU+1],false,bU break end end if bS==0 then
local bU=bw(bR,bC)if bU<0 then a8(bG,bQ+1,bK)as,at,bJ=bO,nil,true break end bS,
bP=bU,if bP==1 then-1 else bP end end bC[bO],bC[bO+1],bO=bR,bS,bO+2 end bt,bC[bD
]=bG,bO a8(bC,bO,bE-1)for bQ=bL-1,1,-2 do local bR=bM[bQ]if bR then bM[bQ]=false
bB(bR,bC,bM[bQ+1])end end bA=bN end end if bI then bq()end if bJ then error(X,0)
end end end@native local function bz(bA,bB)local bC=bA[p]==H for bD=if bC then G
else y,bA[if bC then E else v]-2,2 do if bA[bD]==bB then bA[bD]=W return end end
end local bA do local bB=0 local function bC(bD,bE,bF,bG)for bH=bE,#bD do bB=bH
local bI=bD[bH]if type(bI)=='function'then(bI)(bF,bG)else n(bI)end end end
function bA(bD,bE,bF,bG)local bH,bI,bJ,bK=ar,aw,ay,bB ar,ax,aw,ay=nil,nil,nil,
false local bL=1 while true do local bM,bN=(xpcall)(bC,i,bD,bL,bE,bF)if bM then
break end j(`[Flux] {bG} error:\n{bN}`)bL=bB+1 end ar,aw,ay,bB,ax=bH,bI,bJ,bK,
nil end end local bB local bC local bD local bE do@native local function bF(bG,
bH,bI)for bJ=bI-2,bH,-2 do bx(bG[bJ],bG,bG[bJ+1])bG[bJ],bG[bJ+1]=nil,nil end end
@native function bC(bG,bH,bI)ax=nil if not aP and not aQ and Z==0 then local bJ=
aO>0 local bK=bG[1]while bK>=2 do local bL=bG[bK]if not bL[r]then if bL[u]then
if not bL[x]then if bJ and bL.equals then aO-=1 aT=aO>0 end for bM=y,bL[v]-1 do
bL[bM]=nil end bL[u],bL[v],bL[q],bL[o],bL[r]=nil,R,M,nil,nil else bB(bL)end end
elseif bL[p]==H and bL[D]and not bL[F]then local bM=bL[E]bL[D],bL[q],bL[E]=nil,H
,R if bM==G+2 then local bN,bO=bL[G],bL[G+1]local bP=bN[r]if bP==bL and bG[bK-1]
==bN and not bN[x]and bN[u]then if bJ and bN.equals then aO-=1 aT=aO>0 end local
bQ=bN[v]for bR=bQ-2,y,-2 do local bS,bT=bN[bR],bN[bR+1]if bS[r]==bT then bS[bT+A
],bS[r]=nil,bT-1 else bx(bS,bN,bT)end bN[bR],bN[bR+1]=nil,nil end bN[u],bN[v],bN
[q],bN[o],bN[r],bK=nil,R,M,nil,nil,bK-1 elseif bP==bO then bN[bO+A],bN[r]=nil,bO
-1 else bx(bN,bL,bO)end bL[G],bL[G+1]=nil,nil elseif bM>G then bF(bL,G,bM)end
else bB(bL)end if aP or aQ or Z>0 then for bM=bK-1,2,-1 do bB(bG[bM])end break
end bK-=1 end else for bJ=bG[1],2,-1 do bB(bG[bJ])end end if aR and bG.fns then
bA(bG.fns,bH,bI,'cleanup')end end@native function bD(bG,bH,bI,bJ)local bK=bG[bH]
bG[bH]=false bC(bK,bI,bJ)end local function bG(bH,bI)if bH then a7()bA(bH,bI,
true,'onDestroy')end end local function bH(bI)if aP and bI.hooks then local bJ=
bI.hooks if bJ[4]then bJ[5]=true else bI.hooks=nil end a6()end end@native
function bB(bI)local bJ=bI[p]local bK,bL,bM=nil,nil,nil if bJ==nil then local bN
=bI[r]if bN==nil then return end local bO,bP=bI.hooks,bI.owned bL,bK=bI.destroys
,bI[o]if bO then a6()if bO[3]then bM,bO[1],bO[2],bO[3]=bO[2],nil,nil,false end
end if bI.equals then aN-=1 aS=aN>0 end for bQ=B,bN+A do bz(bI[bQ],bI)end table.
clear(bI)if bP then bC(bP,bK,true)end if bM then bp(bM,'onUnobserved')end bG(bL,
bK)return elseif bJ==I then if bI[u]==false then return end bI[u]=false if bI[x]
then bD(bI,x,nil,true)end if ah>4096 and af>ag and aw==nil and ar==nil and not
ai then ae,ah={},0 end else local bN=bJ==H local bO,bP,bQ=if bN then D else u,if
bN then F else x,if bN then E else v if bI[bO]==nil then return end local bR=aP
if bR then bo+=1 end if not bN then bK=bI[o]if aO>0 and bI.equals then aO-=1 aT=
aO>0 or Z>0 end if Z>0 then bE(bI)end end local bS,bT=if bN then true else bI[r]
,bI[bQ]bI[bO],bI[q],bI[bQ]=nil,if bN then H else M,R if bI[bP]then bD(bI,bP,bK,
true)end if bN then bF(bI,G,bT)else if bS then local bU=not bS[p]for bV=C,if bU
then bS[1]else C do bz(if bU then bS[bV]else bS,bI)end bI[r]=false bF(bI,y,bT)if
bR then br(bI)end else a8(bI,y,bT-1)end bI[o],bI[r]=nil,nil end if bR then bq()
end end bH(bI)if aQ and bI.destroys then bL,bI.destroys=bI.destroys,nil bG(bL,bK
)end end end@native local function bF(bG,...)local bH=bG[p]if bH==nil then local
bI=bG.owned if bI then bG.owned=nil bC(bI,nil,true)end return end local bI=if bH
==H then F else x if bG[bI]then bD(bG,bI,nil,true)end end@native local function 
bG(bH,bI)local bJ,bK,bL,bM=ar,az,aA,not bH[p]for bN=C,if bM then bH[1]else C do
local bO=if bM then bH[bN]else bH if bO~=bJ and bO~=bK then if bL==nil then be(
bO)else bg(bO,bI,bL)end end end end@native local function bH(bI,bJ,bK,bL)if bL
then if aF>0 and Y~=aH then bf(bI,nil,true)end elseif ar or aA~=aB or(aF>0 and Y
~=aH)then bi(bI)end if bJ and not bK then bG(bJ,bI)aZ()end end@native local 
function bI(bJ,bK)Y+=1 bJ[t]=Y bH(bJ,bJ[r],false,bK==true)end function bE(bJ)
local bK=ac[bJ]if bK==nil then return false end ac[bJ],Z=nil,Z-1 if Z==0 then aT
=aO>0 end return bK==bJ[t]end@native local function bJ(bK,bL,bM,bN,bO)bK[o],bK[t
]=bL,Y if Z>0 then bE(bK)end bH(bK,bM,bN,bO)end local function bK(bL,bM,bN,bO,bP
)local bQ,bR=if bN then bN[1]else bM,bL[p]==H if not bL[if bR then D else u]then
bF(bL)return end local bS=if bR then E else v local bT=bL[bS]if bN or bQ~=bT
then local bU,bV=as,at local bW,bX=pcall(by,bL,bS,bT,bQ,bN,bR or bL[r]~=false)as
,at=bU,bV if not bW then j(`[Flux] error reconciling failed node dependencies:\n{
bX}`)end end if bR then return end bL.err,bL[q]=bO,if bL[r]then L else K if aW==
bL then aW=nil end bI(bL,bP)if not ac[bL]then Z,aT=Z+1,true end ac[bL]=bL[t]end
@native local function bL(bM,bN,bO,bP)local bQ=aT and aW==bM if bQ then aW=nil
end if not bM[u]then bM[o]=nil bF(bM)return false end by(bM,v,bO,if bP then bP[1
]else bN,bP,bM[r]~=false)if not bM[u]then return false elseif bQ then aW=bM end
return true end local function bM(bN,bO,bP,bQ,bR,bS,...)local bT=aW==bN if bT
then aW=nil end if(not a4(bO,bP)or bT)and(bP==bP or bO~=T)then bJ(bN,bO,bQ,bR,bS
)elseif Z>0 and bE(bN)then bI(bN,bS)bN[q]=Y end end@native local function bN(bO)
local bP=aI local bQ=bP==bO aI=nil local bR,bS=bO[q]==J,0 if bR and bO[x]==nil
then bO[x]=false end while true do bO[q]=Y if bO[x]then bD(bO,x,bO[o],false)if
not bO[u]then break end end local bT,bU,bV,bW,bX=ar,as,at,au,az local bY,bZ=aU,
aA local b_,b0,b1=nil,nil,false if bY then b_,b0,b1=aX,aw,ay ay,aU=false,false
if b_~=nil then a_(nil)end end local b2=if bZ~=aB and aC~=bZ and(bX==nil or bX==
bZ)then bj(bZ,bU,bV,bW,true,aG,true)else nil az,au,ar,as,at,ax=bO,-1,bO,y,nil,
nil local b3=bO[u](bO[o])local b4,b5=as,at ar,as,at,au,ax,aA=bT,bU,bV,bW,nil,bZ
if bY then if b_~=nil or aX~=nil then a_(b_)end aw,ay,aU=b0,b1,b1 or b_~=nil
elseif aU then a_(nil)ay,aU=false,false end if b2~=nil and bk(bZ,b2)then aC=bZ
end local b6,b7=bO[r],bO[v]if b4~=b7 then if not b6 and b4>b7 then bO[v]=b4 else
if not aT and bO[u]then by(bO,v,b7,if b5 then b5[1]else b4,b5,b6~=false)if not
bO[u]then az=bX break end elseif not bL(bO,b4,b7,b5)then az=bX break end b6=bO[r
]end end az=bX local b8,b9=bO[q]==0,bO[o]bO[q]=if b6 and bO[p]<=_ then bO[p]+N
else Y if aT then bM(bO,b3,b9,b6,bR,bQ)elseif b3~=b9 and(type(b3)~='number'or b3
==b3 or type(b9)~='number'or b9==b9)then bO[o]=b3 bO[t]=Y if(b6 and not bR)or ar
or aA~=aB or aF>0 then bH(bO,b6,bR,bQ)end end if not b8 then break end bR,bS=
false,bS+1 if bS>O then ar,as,at,az=bO,bO[v],nil,bO error(
'Flux detected a cyclic or unstable computed',0)end end aI=bP end local bO,bP={}
,{}local bQ=false local bR do@native local function bS(bT)local bU,bV=bT[q],a5(
bT)return if(bV and bU==J)or(not bV and bU<=0)then 0 else y end@native function
bR(bT)local bU,bV=ar,bQ local bW,bX=if bV then{}else bO,if bV then{}else bP ar,
bQ,bW[1],bX[1]=nil,true,bT,bS(bT)local bY=1 while bY>0 do local bZ=bW[bY]local
b_,b0,b1=bX[bY],false,false local b2=a5(bZ)if b_<0 then b_=-b_ local b3=bZ[b_]if
not b3 then bW[bY],bY=nil,bY-1 continue end b_=if b3[t]==nil or b3[t]>bZ[q]then
0 else b_+2 end if bZ[u]and b_>0 then local b3,b4=bZ[q],bZ[v]-2 while b_<=b4 do
local b5=bZ[b_]if not b5 then break end local b6,b7=b5[q],b5[p]local b8=b7~=nil
and b6>aa and b6~=Y if b2 then b_+=2 if b8 and b7>=_ and(b6~=L or b7>_)then bX[
bY],bY=b_,bY+1 bW[bY],bX[bY],b1=b5,if b6==J then 0 else y,true break end else if
b6==K or(b8 and(b6~=L or(b5[r]and b7>_)))then local b9=a5(b5)if(b9 and(b6==J or
b6>=K or b7>_))or(not b9 and b5[u])then bX[bY],bY=if b6==K then 0 else-b_,bY+1
bW[bY],bX[bY],b1=b5,bS(b5),true break elseif b9 and b6~=L then b5[q]=b7+N elseif
b6==K then b0=true break end end local b9=if b7 then b5[t]else b6 if b9==nil or
b9>b3 then b0=true break end b_+=2 end end end if not b1 then bW[bY],bY=nil,bY-1
if bY==0 then ar=bU end if bZ[u]then local b3=bZ[q]if b_==0 or(b2 and b3<=0 and
b3>=K)or(not b2 and b0)then bN(bZ)elseif b3~=L then bZ[q]=if b2 and bZ[p]<=_
then bZ[p]+N else Y end end end end bQ,ar=bV,bU end end@native local function bS
(bT,bU,bV,bW,bX)local bY,bZ,b_,b0,b1,b2,b3=ar,as,at,au,az,aA,aH local b4=b2~=aB
and aF>0 and aD[b2]~=nil local b5,b6,b7,b8,b9,ca,cb=aI,aJ,aU,aX,aw,ay,bQ local
cc,cd=pcall(bT,bU)if cc then return end if not cb and bQ then bQ=false table.
clear(bO)end local ce,cf,cg=az,as,at ar,as,at,au,az,aA,ax=bY,bZ,b_,b0,b1,b2,nil
local ch=if not b4 and b2~=nil and b2~=U then aD[b2]else nil if ch~=nil then
local ci=bk(b2,ch)aH=b3 if ci then aC=b2 end end a_(if b7 then b8 else nil)aw,ay
,aU,aI,aJ=if b7 then b9 else aw,if b7 then ca else false,b7,nil,false if ce~=b1
and ce then bK(ce,cf,cg,cd,b5==ce)end local ci=ce and ce[q]if bV and bV<64 and
ce~=bU and(ci==K or ci==L)and bU[u]then local cj=ci==K if cj then ce[q]=L end aI
,aJ=b5,b6 cc,cd=pcall(bS,bT,bU,bV+1,bW,bX)if cj and ce[q]==L then ce[q]=K end if
cc then return end end aI,aJ=if bV~=nil then bW else b5,if bV~=nil then bX==true
else b6 ba()error(cd,0)end@native local function bT(bU,bV)local bW,bX,bY,bZ=bU[q
],aJ,aI,bU[r]aJ=bV==true and(bX or(ar~=nil and(ar[p]==H or ar[r]~=false)))aI=if
bV then bU else nil local b_=nil if bW==L and bU[u]then if bZ and not ai and ar
==nil and az==nil then bU[q],b_=0,bR else if bZ and bU[p]>_ then bS(bR,bU,1,bY,
bX)end if bU[q]==L then aI,aJ=bY,bX ba()error(bU.err,0)end end elseif(bW==0 and
not bZ)or(bZ and bW==J)then b_=bN elseif bW==0 or(bZ and(bW>=K or bU[p]>_))or(
not bZ and bU[u])then b_=bR elseif bZ then bU[q]=bU[p]+N end if b_ then bS(b_,bU
,1,bY,bX)end aI,aJ=bY,bX ba()end local function bU(bV,bW)local bX=bV[D]if bX~=
nil then local bY,bZ=(debug.info)(bX,'sl')j(`[Flux] an effect ({bY}:{bZ}) {bW} in one flush and was disposed: does it write what it reads?`
)bB(bV)end end@native local function bV(bW,...)local bX=(ao[bW]or 1)+1 if bX>O
then bU(bW,`ran {O} times`)else ao[bW],am=bX,true be(bW)aZ()end end@native local 
function bW(bX,bY,bZ,b_,b0,b1,b2,b3,b4,b5,b6)ar,as,at,au,az,aw,ay,ax=bX,bY,bZ,b_
,b0,b1,b2,b3 aI,aJ,aU=b4,b5,b2 or b6~=nil end@native local function bX(bY,bZ)if
not bZ then for b_=G,bY[E]-2,2 do local b0=bY[b_]if not b0 then break end local
b1,b2=b0[p],b0[q]if b1 and b2>aa and b2~=Y and(b2~=L or b1>_)and(b0[r]or b0[u])
then bR(b0)if not bY[D]then return true,nil end end end if bY[q]~=0 or not bY[D]
then return true,nil end end local b_,b0,b1,b2,b3,b4=ar,as,at,au,az,aX local b5,
b6,b7,b8,b9=aI,aJ,aw,ay,ax local ca,cb,cc=aA,aC,aG ay=false if bZ then aw=nil
else aI,aJ=nil,false if bY[F]then bD(bY,F,nil,false)if not bY[D]then aI,aJ,ay,aU
=b5,b6,b8,b8 or b4~=nil return true,nil end end end local cd=if not bZ and ca~=
aB then bj(ca,b0,b1,b2,b3==nil or b3==ca,cc,false)else nil bY[q],az=H,bY if not
bZ then a_(if aV then bY.ctx else nil)aG=if _==H and not aT then Y else-1 end aU
,aA,aC,ar,as,at,au,ax=aX~=nil,if bZ then aB else bY,nil,bY,G,nil,-1,nil local ce
,cf=pcall(bY[D])local cg,ch,ci=as,at,aC==bY a_(b4)aG,aA=cc,ca if cd~=nil and bk(
ca,cd)then bV(ca)end if not ce then aC=cb if not bZ then aI,aJ=b5,b6 error(cf,0)
end bW(b_,b0,b1,b2,b3,b7,b8,b9,b5,b6,b4)if ch then a8(ch,3,ch[2])bt=ch end bY[D]
=nil if bY[F]then bD(bY,F,nil,true)end return false,cf end if ci or aC==nil or
bZ then aC=cb end if bZ then bW(b_,b0,b1,b2,b3,b7,b8,b9,b5,b6,b4)if not bY[D]or(
cg==G and ch==nil and bY[F]==false)then bY[D]=nil return true,nil elseif cg==G
and ch==nil then return true,bY end elseif ci and bY[D]then bV(bY)end local cj=
bY[E]if bY[D]and(bZ or cg~=cj)then if not bZ then as,at=cj,nil end by(bY,E,cj,if
ch then ch[1]else cg,ch,true)end if bZ then if ci and bY[D]then be(bY)aZ()end
else bW(b_,b0,b1,b2,b3,b7,b8,nil,b5,b6,b4)if not bY[D]then bF(bY)end end ba()
return true,if bZ then bY else nil end@native local function bY(bZ)bX(bZ,false)
end@native local function bZ(b_)local b0={b_,H,H,G,false,nil,nil}if aX~=nil then
b0.ctx,aV=aX,true end return bX(b0,true)end local b_ do@native local function b0
(b1,b2,b3,...)if b3 then bD(b1,x,b1[o],false)return b1[u]~=nil end local b4=not
b2[p]for b5=C,if b4 then b2[1]else C do local b6=if b4 then b2[b5]else b2 local
b7=b6[q]if(b7~=0 and b7~=J)or b6[p]==H then return true end end b1[q]=J return
false end@native local function b1(b2,b3,b4)if b4 then return b0(b2,b3,b4)end
local b5=b3[p]if b5 then local b6=b3[q]if(b6==0 or b6==J)and b5~=H then b2[q]=J
return false end return true end return b0(b2,b3,nil)end@native local function 
b2(b3,b4,b5)local b6=at as,at=b5,nil if not aT and b3[u]then by(b3,v,b5,if b6
then b6[1]else b4,b6,b3[r]~=false)if not b3[u]then ar=nil return false end
elseif not bL(b3,b4,b5,b6)then ar=nil return false end if b3[q]~=0 then b3[q]=if
b3[r]~=false then b3[p]+N else Y end return true end@native local function b3(b4
)local b5,b6=ad,ae local b7,b8=ag,ab for b9=C,b4[1]do local ca=b4[b9]if ca[q]~=0
then ca[q]=0 local cb=ca[p]if cb~=H then if not ca[w]then ca[w],b5[cb]=b5[cb]or
true,ca if cb>b8 then b8=cb end end else b7+=1 b6[b7]=ca end end end ag,ab=b7,b8
end@native function b_()local b4,b5,b6=ad,ae,aF>0 at,ax=nil,nil local b7=_ while
b7<=ab do local b8=b4[b7]if not b8 then local b9=ab repeat b7+=1 until b7>b9 or
b4[b7]_=b7 if b7>b9 then break end b8=b4[b7]end local b9=b7+N aa=b9 repeat local
ca=b8[w]if ca==true then b4[b7],_=false,b7+1 else b4[b7]=ca end b8[w]=false if
b8[q]==0 then if b8[p]~=b7 then bb(b8)else local cb=b8[r]if cb and b8[x]~=false
and not b1(b8,cb,b8[x])then cb=nil end if cb then while true do b8[q]=b9 au=-1
ar,as=b8,y local cc=b8[o]local cd=b8[u](cc)local ce,cf=as,b8[v]if ce~=cf and not
b2(b8,ce,cf)then break end if cd~=cc and(type(cd)~='number'or cd==cd or type(cc)
~='number'or cc==cc)then if aT then if cd==T then bM(b8,cd,cc,b8[r],false,false)
break elseif Z>0 then bE(b8)end end b8[o]=cd b8[t]=Y if b6 and Y~=aH then bf(b8,
nil,true)end local cg=b8[r]if cg then local ch=cg[p]if ch then if cg[q]~=0 then
if ch==H then if b6 and aD[cg]~=nil then bf(b8,cg,true)else cg[q]=0 local ci=ag+
1 ag,b5[ci]=ci,cg end elseif ch<=_ and cg[x]==false then b7=ch local ci=b4[ch]if
ci then ca=ci else ca=true _=ch+1 end b9=ch+N aa=b9 b8=cg continue else cg[q]=0
if not cg[w]then cg[w]=b4[ch]or true b4[ch]=cg if ch>ab then ab=ch end end end
end elseif b6 then bG(cg,b8)else b3(cg)end end elseif aT then bM(b8,cd,cc,b8[r],
false,false)end break end end end end local cb=_ if cb==b7 then b8=b4[b7]if b8~=
ca then bd(b8)end else if cb<b7 and b4[cb]then bd(b4[cb])end b7=cb break end
until false end ar,_,aa,ab=nil,H,M,0 end end local b0 do local function b1(b2,
...)for b3=math.max(af,al+1),b2 do local b4=ae[b3]if b4[q]==0 and b4[D]then
local b5=(ap[b4]or 0)+1 if b5>O then bU(b4,'kept re-running')else ap[b4]=b5 end
end end al,am=b2,true end@native local function b2(b3,b4,b5)if b4==b5+2 and not
aP and b3[D]then local b6=b3[b5]if not b6[p]then local b7=b6[r]if b7~=nil then
local b8=b7+1 b6[r],b6[b8+A],b3[b5+1]=b8,b3,b8 else b3[b5+1]=0 end b3[E]=b4
return elseif b6[r]==false then if bu(b6,b3)then b3[b5+1],b3[E]=C,b4 return end
else local b7=bw(b6,b3)if b7>=0 then b3[b5+1],b3[E]=b7,b4 return end end ar,aA,
az,as,at=nil,aB,b3,b5,nil by(b3,E,b5,b4,nil,true)return end local b6=at ar,aA,az
,as,at=nil,aB,b3,b5,nil if b3[D]then by(b3,E,b5,if b6 then b6[1]else b4,b6,true)
end az=nil if not b3[D]then bF(b3)end end@native local function b3()while true
do if _~=H then b_()end local b4,b5=af,ag if b4>b5 then break end ak+=1 if ak>P
then b1(b5)end at,ax,aG=nil,nil,if not aT then Y else-1 local b6=ae for b7=b4,b5
do local b8=b6[b7]af=b7+1 if b8[q]~=0 or not b8[D]then continue end if b8[F]then
aA=aB bD(b8,F,nil,false)if not b8[D]then if _~=H then break end continue end end
local b9=b8[D]b8[q],au,aA,ar,as=H,-1,b8,b8,G if aV and b8.ctx~=aX then local ca=
aX a_(b8.ctx)aU=b8.ctx~=nil b9()a_(ca)aU=ca~=nil else b9()end local ca,cb=as,b8[
E]if aC==b8 then aC=nil if b8[D]then bV(b8)end end if ca~=cb then b2(b8,ca,cb)
end if _~=H then break end end ar,aA=nil,aB if af>ag then if ag>16384 then ae,ah
={},0 elseif af==2 and ag==1 then b6[1]=nil else ah=math.max(ah,ag)table.clear(
b6)end af,ag,al=1,0,0 if _==H then break end end end end local b4=nil local 
function b5(b6)b4=b6 return i(b6)end local function b6(b7)repeat if bQ then bQ=
false table.clear(bO)end local b8,b9,ca=ar or az,b4,as ar,az,b4,ax,aU,aA=nil,nil
,nil,nil,false,aB a_(nil)if b8 then bK(b8,ca,at,b9)at=nil local cb=b8[p]if(cb==H
and b8[D])or(cb and cb~=I and b8[u]and not b8[r])then j(`[Flux] suppressed effect error:\n{
b7}`)end end local cb cb,b7=(xpcall)(b3,b5)until cb b4=nil end local function b7
()table.clear(ao)table.clear(ap)am=false if an then table.clear(aq)an=false end
end local function b8()local b9,ca,cb,cc,cd,ce=aX,ar,as,at,au,az local cf,cg,ch,
ci,cj,ck=aI,aJ,aA,aC,aG,ay local cl=if ch~=aB then bj(ch,cb,cc,cd,ce==nil or ce
==ch,cj,false)else nil ar,az,ay,ax,aI,aJ,aG,aA,aC,aU=nil,nil,false,nil,nil,false
,-1,aB,nil,false if b9~=nil then a_(nil)end local cm,cn=(xpcall)(b3,b5)local co,
cp=true,nil if not cm then co,cp=pcall(b6,cn)end if am then b7()end ak=0 local
cq=if cl~=nil then bk(ch,cl)else false aG,ar,as,at,au,az,ax,aI,aJ=cj,ca,cb,cc,cd
,ce,nil,cf,cg a_(b9)aA,aC,ay,aU=ch,if cq then ch else ci,ck,ck or b9~=nil ai=
false if aK~=nil then ba()end if not co then error(cp,0)end end local function 
b9(ca,cb,cc,cd)local ce,cf=pcall(b6,ca)as,at,au,ak=cb,cc,cd,0 if am then b7()end
ai=false if aK~=nil then ba()end if not ce then error(cf,0)end end@native
function b0()if ai or(_==H and af>ag)then return end ai=true if ar==nil and az==
nil and aA==nil and not aU and not aJ and aI==nil then local ca,cb,cc=as,at,au
local cd,ce=(xpcall)(b3,b5)if not cd then b9(ce,ca,cb,cc)return end as,at,au,ak=
ca,cb,cc,0 if am then b7()end ai=false if aK~=nil then ba()end return end b8()
end end@native local function b1(b2)local b3=b2[p]local b4=if b3==nil then
'owned'elseif b3==H then F else x local b5=b2[b4]or{1}b2[b4]=b5 return b5 end
local b2 do@native local function b3(b4,...)local b5=if aU then a2()else(ar or
aw)if b5 then local b6=b1(b5)local b7=b6[1]+1 b6[1],b6[b7]=b7,b4 if not aU and
ar==nil and not ai and b5[p]==I then ax=b6 end end if aU and aX~=nil then local
b6,b7=aX,b4[p]b4.ctx=b6 if b7==H then aV=true elseif b7 and b7~=I then local b8=
b4[u]b4[u]=function(b9)local ca,cb=aX,aU a_(b6)aU=true local cc=b8(b9)a_(ca)aU=
cb return cc end end end end@native function b2(b4)local b5=ax if b5 then local
b6=b5[1]+1 b5[1],b5[b6]=b6,b4 elseif aU or ar or aw then b3(b4)end end end local
b3 do local b4,b5=0,0@native local function b6(b7,b8,b9,ca,cb,...)if ca then if
b4~=b9 then b4=b9 for cc=if b8[p]==H then G else y,ca[1]-2,2 do b8[cc][s]=b9 end
for cc=3,ca[2]do ca[cc][s]=b9 end if b7[s]==b9 then return false end end b7[s]=
b9 local cc=ca[2]+1 ca[2],ca[cc]=cc,b7 return true end local cc=b5 if b4~=b9
then b4,cc=b9,if cb<y or b8[p]==H then G else y end if cc<cb then for cd=cc,cb-2
,2 do b8[cd][s]=b9 end if b7[s]==b9 then b5=cb return false end end b7[s],b5,as=
b9,cb,Q local cd=bt if cd then bt,cd[1],cd[2],cd[3],at=nil,cb,3,b7,cd else at={
cb,3,b7}end return true end@native function b3(b7)local b8=ar if b7[r]==nil then
return false elseif b7==b8 then if b7[r]or aJ then error(X,0)end return false
end local b9=as if b9~=Q and b8[b9]==nil and(b9==G or b9==y)then b8[b9],b8[b9+1]
,as=b7,0,b9+2 return true end local ca=au if ca<=0 then ca=av+1 av,au=ca,ca end
local cb=at if not cb and b8[b9]==nil then local cc=b5 if b4~=ca then b4,cc=ca,
if b9<y or b8[p]==H then G else y end if cc<b9 then for cd=cc,b9-2,2 do b8[cd][s
]=ca end if b7[s]==ca then b5=b9 b8[b9]=false b8[b9]=nil return false end end b7
[s],b8[b9],b8[b9+1],as,b5=ca,b7,0,b9+2,b9+2 return true end return b6(b7,b8,ca,
cb,b9)end end@native local function b4(b5,b6,...)local b7=b6==1 if b6==2 then
local b8,b9=ar,as if(b9==y or b9==G)and b5[r]~=nil and b5~=b8 and b8[b9]==nil
then b8[b9],b8[b9+1],as,b7=b5,0,b9+2,true else b7=b3(b5)end end if b5[q]>aa and
b5[q]~=Y then bT(b5,b7)end return b5[o]end@native local function b5(b6,b7)if b7
==H then if b6[D]and(b6[q]==0 or _~=H)then bS(bY,b6)end return nil elseif b7~=I
and b6[q]>aa and b6[q]~=Y then bT(b6)end return b6[o]end@native local function 
b6(b7)local b8=ar if b8 then local b9=as if b8[b9]==b7 then as=b9+2 return b7[o]
elseif b7[s]~=au then b3(b7)end end return b7[o]end@native local function b7(b8)
local b9=ar if b9 then local ca=as if b9[ca]==b8 then as=ca+2 local cb=b8[q]
return if cb<=aa or cb==Y then b8[o]else(b4(b8,1))elseif b8[s]~=au then return(
b4(b8,2))end end local ca=b8[q]return if ca<=aa or ca==Y then b8[o]else(b4(b8,0)
)end@native local function b8(b9)if b9[q]>aa and b9[q]~=Y then bT(b9)end return
b9[o]end@native local function b9(ca)local cb=ca[p]return if cb==nil then b6(ca)
elseif cb~=H and cb~=I then b7(ca)else b5(ca,cb)end@native local function ca(cb)
return if cb[p]then b5(cb,cb[p])else cb[o]end@native local function cb(cc,cd,ce)
local cf=ar if cf==nil then return cc(cd,ce)end ar=nil local cg,ch=pcall(cc,cd,
ce)ar=cf if not cg then error(ch,0)end return ch end@native local function cc(cd
,ce,cf)if not cf then local cg=cd[o]if aS and cd.equals then if cb(cd.equals,cg,
ce)then return ce end elseif cg==ce or(type(ce)=='number'and ce~=ce and type(cg)
=='number'and cg~=cg)then return ce end end local cg=cd[r]if not cg then return
ce end local ch=Y+1 cd[o],Y,cd[z]=ce,ch,ch if not ar and not aA then if cg>0
then local ci,cj=ad,ae if cg==1 then local ck=cd[B]if ck[q]~=0 then local cl=ck[
p]ck[q]=0 if cl==H then local cm=ag+1 ag,cj[cm]=cm,ck elseif not ck[w]then ck[w]
,ci[cl]=ci[cl]or true,ck if cl<_ then _,aa=cl,cl+N end if cl>ab then ab=cl end
end end else local ck,cl,cm=ag,_,ab for cn=B,cg+A do local co=cd[cn]if co[q]~=0
then co[q]=0 local cp=co[p]if cp==H then ck+=1 cj[ck]=co elseif not co[w]then co
[w],ci[cp]=ci[cp]or true,co if cp<cl then cl=cp end if cp>cm then cm=cp end end
end end ag,ab=ck,cm if cl<_ then _,aa=cl,cl+N end end if aj~=nil and not ai then
(aj)()end end return ce end if cg>0 then bh(cd,cg)if aj~=nil and not ai then(aj
)()end end bi(cd)return ce end@native local function cd(ce,cf,cg)local ch=ce[p]
if ch==nil then return cc(ce,cf,cg)elseif ch~=H and ch~=I then error(
'cannot write to a read-only computed node',3)end return cf end@native local 
function ce(cf)local cg=cf[p]if cg==nil then cc(cf,cf[o],true)elseif cg~=H and
cg~=I then error('cannot update a read-only computed node',3)end aZ()end local 
function cf(cg,ch)if a3(cg)then bA({ch},nil,true,'onDestroy')elseif cg.destroys
then table.insert(cg.destroys,ch)else cg.destroys,aM,aQ={ch},aM+1,true end end
local function cg(ch,ci,cj)if a3(ch)then return nil end local ck=ch.hooks or{[3]
=a0(ch)}if ch.hooks==nil then ch.hooks,aL,aP=ck,aL+1,true end local cl=ck[ci]ck[
ci]=if cl then function()cl()cj()end else cj return ck end local function ch(ci,
cj)local ck=rawget(ci,1)if not ck or a3(ck)then return a9 end local cl=true
local function cm()if cl then cj()end end local cn=cg(ck,2,cm)return function()
if not cl then return end cl=false local co=ck.hooks if co==cn and not co[5]then
if co[2]==cm then co[2]=nil end if co[1]==nil and co[2]==nil then ck.hooks=nil
a6()end end end end local ci local cj,ck,cl=(function()local cj local function 
ck(cl,cm)local cn=getmetatable(cl)if cm and(cn==nil or type(cn)~='table'or cn.
__type~=cj)then return cl end local co=if cn~=nil and cn~=cj then cn.__refresh
else nil if co~=nil then co(cl)end return b9(rawget(cl,1))end@native local 
function cl(cm,cn)if cn~=nil then if type(cn)~='function'then error(`node:update expected a function or nil, got {
h(cn)}`,2)end local co=cm:peek()cm:set(if ar~=nil then ci(cn,co)else cn(co))else
ce(rawget(cm,1))end return cm end cj={__call=function(cm,cn,co)local cp=rawget(
cm,1)return if cn==nil and not co then b9(cp)else cd(cp,cn,co)end,__tostring=
function(cm)return tostring(ck(cm,false))end,__unm=function(cm)return-ck(cm,
false)end,__lt=function(cm,cn)return ck(cm,false)<ck(cn,false)end,__le=function(
cm,cn)return ck(cm,false)<=ck(cn,false)end,__concat=function(cm,cn)return ck(cm,
true)..ck(cn,true)end,__add=function(cm,cn)return ck(cm,true)+ck(cn,true)end,
__sub=function(cm,cn)return ck(cm,true)-ck(cn,true)end,__mul=function(cm,cn)
return ck(cm,true)*ck(cn,true)end,__div=function(cm,cn)return ck(cm,true)/ck(cn,
true)end,__idiv=function(cm,cn)return ck(cm,true)//ck(cn,true)end,__mod=function
(cm,cn)return ck(cm,true)%ck(cn,true)end,__pow=function(cm,cn)return ck(cm,true)
^ck(cn,true)end,peek=function(cm)return ca(rawget(cm,1))end,get=function(cm)
return b9(rawget(cm,1))end,set=function(cm,cn,co)return cd(rawget(cm,1),cn,co)
end,update=cl,Destroy=function(cm)bB(rawget(cm,1))end,onDestroy=function(cm,cn)
cf(rawget(cm,1),cn)end,onObserved=function(cm,cn)cg(rawget(cm,1),1,cn)end,
onUnobserved=function(cm,cn)cg(rawget(cm,1),2,cn)end}cj.__type,cj.__index=cj,cj
local function cm(cn,co)local cp=table.clone(cj)if co then cp.set,cp.update=nil,
nil end for cq,cr in cn do cp[cq]=cr end cp.__index=cp return table.freeze(cp)
end@native local function cn(co,cp,cq)return cc(rawget(co,1),cp,cq)end@native
local function co(cp)return rawget(cp,1)[o]end@native local function cp(cq)local
cr=rawget(cq,1)local cs=ar if cs then local ct=as if cs[ct]==cr then as=ct+2
return cr[o]elseif cr[s]~=au then b3(cr)end end return cr[o]end@native local 
function cq(cr,cs,ct)local cu=rawget(cr,1)if cs==nil and not ct then local cv=ar
if cv then local cw=as if cv[cw]==cu then as=cw+2 return cu[o]elseif cu[s]~=au
then b3(cu)end end return cu[o]end return cc(cu,cs,ct)end@native local function 
cr(cs)local ct=rawget(cs,1)if ct[q]>aa and ct[q]~=Y then bT(ct)end return ct[o]
end@native local function cs(ct)local cu=rawget(ct,1)local cv=ar if cv then
local cw=as if cv[cw]==cu then as=cw+2 local cx=cu[q]return if cx<=aa or cx==Y
then cu[o]else(b4(cu,1))elseif cu[s]~=au then return(b4(cu,2))end end local cw=
cu[q]return if cw<=aa or cw==Y then cu[o]else(b4(cu,0))end@native local function 
ct(cu,cv,cw)if cv~=nil or cw then error(
'cannot write to a read-only computed node',2)end local cx=rawget(cu,1)local cy=
ar if cy then local cz=as if cy[cz]==cx then as=cz+2 local cA=cx[q]return if cA
<=aa or cA==Y then cx[o]else(b4(cx,1))elseif cx[s]~=au then return(b4(cx,2))end
end local cz=cx[q]return if cz<=aa or cz==Y then cx[o]else(b4(cx,0))end local cu
=cm({__call=cq,peek=co,get=cp,set=cn},false)local cv=cm({__call=ct,peek=cr,get=
cs},true)l(cj,cj.Destroy)l(cu,cj.Destroy)l(cv,cj.Destroy)return cj,cu,cv end)()
@native local function cm(cn)return cn~=nil and(cn==ck or cn==cl or cn==cj or(
type(cn)=='table'and cn.__type==cj))end@native local function cn(co)return cm(
getmetatable(co))end@native local function co(cp)return type(cp)=='function'or
cn(cp)end@native local function cp()local cq,cr,cs,ct=ar,aw,ay,az ar,ax=nil,nil
if cq then if ct==nil and cq~=aA then az=cq end if not cs then aw,ay,aU=cq,true,
true end end return cq,cr,cs,ct end@native local function cq(cr,cs)local ct=
type(cr)if ct=='table'then local cu=getmetatable(cr)if cu==ck then return if cs
then b6(rawget(cr,1))else rawget(cr,1)[o]elseif cu==cl then return if cs then
b7(rawget(cr,1))else b8(rawget(cr,1))elseif cm(cu)then local cv=(cu).__refresh
if cv~=nil then cv(cr)end return if cs then b9(rawget(cr,1))else ca(rawget(cr,1)
)end elseif ct=='function'then if cs or ar==nil then return(cr)()end local cu,cv
,cw,cx=cp()local cy,cz=pcall(cr)ar,ax,aw,ay,az,aU=cu,nil,cv,cw,cx,cw or aX~=nil
if not cy then error(cz,0)end return cz end return cr end@native local function 
cr(cs)local ct=a2()if not ct then error(
'cannot cleanup outside a reactive owner',2)elseif type(cs)~='function'and not
m(cs)then error(`cannot cleanup given object: {typeof(cs)}`,2)end aR=true local
cu=b1(ct)if cu.fns then table.insert(cu.fns,cs)else cu.fns={cs}end end local cs=
setmetatable({},{__mode='kv'})@native local function ct()local cu,cv=a2(),aX if
cu~=nil and cu.ctx~=cv then local cw=if cv~=nil then(cv.tokens or setmetatable({
},{__mode='kv'}))else cs if cv~=nil then cv.tokens=cw end local cx=cw[cu]or{[p]=
S,owner=cu,ctx=cv}cw[cu]=cx return cx end return cu end g._internal.
setOwnerHooks(ct,cr)@native local function cu()local cv,cw,cx,cy,cz=ar,aw,ay,az,
ax if cv==nil and cw==nil and not cx and cy==nil and cz==nil then return false,
nil,nil,false,nil,nil,nil end local cA=aX ar,aw,ay,aU,az,ax=nil,nil,false,cA~=
nil,nil,nil return true,cv,cw,cx,cA,cy,cz end@native local function cv(cw,cx,cy,
cz,cA,cB,cC)if cw then ar,aw,ay,az,ax=cx,cy,cz,cB,cC a_(cA)aU=cz or cA~=nil end
end local function cw(cx,cy,cz,cA,cB,cC,cD,cE,cF,cG,...)cv(true,cx,cy,cz,cA,cB,
cC)if cF then bB(cF)elseif cE and a3(cE)then bF(cE)end if not cG then local cH=
...error(if cD and type(cH)=='string'then`error while running {cD}():\n{cH}`else
cH,0)end return...end local function cx(cy,cz)local cA=if cy==nil then nil
elseif cn(cy)then rawget(cy,1)else cy local cB=cA~=nil and cA[p]==S local cC=if
cB then cA.owner else cA local cD,cE,cF,cG,cH=ar,aw,ay,aX,az local cI=nil if cC
then a_(if cB then cA.ctx else cC.ctx)if a3(cC)then cI={nil,I,H,true,false,false
,true,false,false,false}cC=cI end else a_(nil)end aw,ay,aU,ax=cC,true,true,nil
return cw(cD,cE,cF,cG,cH,nil,'withOwner',cC,cI,xpcall(cz,i))end@native function
ci(cy,...)if type(cy)~='function'then error('Flux.untrack expects a function',2)
end local cz,cA,cB,cC=cp()return cw(cz,cA,cB,aX,cC,nil,'untrack',nil,nil,(xpcall
)(cy,i,...))end local function cy(cz,...)local cA,cB,cC,cD,cE,cF,cG=cu()if not
cA then return cz(...)end return cw(cB,cC,cD,cE,cF,cG,nil,nil,nil,(pcall)(cz,...
))end local function cz(cA,cB,cC,...)aO,aT,cA.equals=aO+1,true,cC local cD=false
cA[u]=function(cE)local cF=cB(cE)if cD then local cG,cH=ar,az ar,az=nil,cA local
cI,cJ=pcall(cC,cE,cF)ar,az=cG,cH if not cI then error(cJ,0)elseif cJ then return
if type(cE)=='number'and cE~=cE then T else cE end else cD=true end if a4(cF,cE)
and cA[u]~=nil then aW=cA end return cF end end@native local function cA(cB)
@native local function cC()local cD=ar if cD then local cE=as if cD[cE]==cB then
as=cE+2 return cB[o]elseif cB[s]~=au then b3(cB)end end return cB[o]end return
cC end@native local function cB(cC)@native local function cD()local cE=ar if cE
then local cF=as if cE[cF]==cC then as=cF+2 local cG=cC[q]if cG<=aa or cG==Y
then return cC[o]end return(b4(cC,1))elseif cC[s]~=au then return(b4(cC,2))end
end local cF=cC[q]if cF<=aa or cF==Y then return cC[o]end return(b4(cC,0))end
return cD end@native local function cC(cD,cE)if cE then return@native function(
cF,cG)if not cD[r]then return cF end return if not cG and cb(cE,cD[o],cF)then cF
else cc(cD,cF,true)end end return@native function(cF,cG)return cc(cD,cF,cG)end
end@native local function cD(cE,cF)local cG={cE,nil,0,0,0}@native local function 
cH()local cI=ar if cI then local cJ=as if cI[cJ]==cG then as=cJ+2 return cG[o]
elseif cG[s]~=au then b3(cG)end end return cG[o]end if cF then local cI=cF
return cH,@native function(cJ,cK)return if not cK and cb(cI,cG[o],cJ)then cJ
else cc(cG,cJ,true)end end return cH,@native function(cI,cJ)return cc(cG,cI,cJ)
end end@native local function cE(cF,cG)local cH={nil,1,0,false,0,0,cF,y,false,
false,nil,nil}if cG then cz(cH,cF,cG)end local cI=ax if cI then local cJ=cI[1]+1
cI[1],cI[cJ]=cJ,cH elseif aU or ar or aw then b2(cH)end@native local function cJ
()local cK=ar if cK then local cL=as if cK[cL]==cH then as=cL+2 local cM=cH[q]if
cM<=aa or cM==Y then return cH[o]end return(b4(cH,1))elseif cH[s]~=au then
return(b4(cH,2))end end local cL=cH[q]if cL<=aa or cL==Y then return cH[o]end
return(b4(cH,0))end return cJ end@native local function cF(cG)local cH={cG,H,0,G
,false,nil,nil}local cI=ax if cI then local cJ=cI[1]+1 cI[1],cI[cJ]=cJ,cH elseif
aU or ar or aw then b2(cH)else j(
[[[Flux] Flux.createEffect called outside an owning scope; it will run forever and cannot be disposed]]
)end local cJ=ag+1 ag,ae[cJ]=cJ,cH if aj~=nil and not ai and _==H and cJ==af
then(aj)()end end@native local function cG(cH)local cI={nil,I,H,true,false,false
,true,false,false,false}b2(cI)local cJ=setmetatable({cI},cj)local cK,cL,cM,cN,cO
,cP=ar,aw,ay,as,at,az if cP==nil and cK~=nil and cK~=aA then az=cK end ar,aw,ay,
ax=nil,cI,false,nil local cQ,cR=xpcall(cH,i,cJ)ar,aw,ay,as,at,az,ax,aU=cK,cL,cM,
cN,cO,cP,nil,cM or aX~=nil if cI[u]==false then bF(cI)end if not cQ then bB(cI)
error(if type(cR)=='string'then`error while running scope():\n{cR}`else cR,0)end
return cJ,cR end@native local function cH(cI,cJ)local cK={nil,1,0,false,0,0,cI,y
,false,false,nil,nil}if cJ then cz(cK,cI,cJ)end b2(cK)return cK end@native local 
function cI(cJ)local cK={cJ,H,0,G,false,nil,nil}b2(cK)local cL=ag+1 ag,ae[cL]=cL
,cK if aj~=nil and not ai and _==H and cL==af then(aj)()end return cK end@native
local function cJ(cK,cL)local cM={cK,nil,0,0,0}if cL then cM.equals,aN,aS=cL,aN+
1,true end return setmetatable({cM},ck)end@native local function cK(cL,cM)return
setmetatable({cH(cL,cM)},cl)end@native local function cL(cM)return setmetatable(
{cI(cM)},cj)end@native local function cM(cN)local cO=getmetatable(cN)if cO==ck
then return cA(rawget(cN,1))elseif cO==cl then return cB(rawget(cN,1))elseif cm(
cO)then local cP,cQ=rawget(cN,1),if cO~=cj then(cO).__refresh else nil return
function()if cQ~=nil then cQ(cN)end return b9(cP)end end error(`Flux.getter expects a node, got {
h(cN)}`,2)end@native local function cN(cO)local cP=getmetatable(cO)if cP==ck
then local cQ=rawget(cO,1)return cC(cQ,cQ.equals)elseif cP==cl then error(
'Flux.setter expects a writable signal, got computed',2)elseif cm(cP)then local
cQ=if cP~=cj and type((cP).set)=='function'then(cP).set else nil local cR=
rawget(cO,1)if cQ==nil and cR[p]~=nil then error(
'Flux.setter expects a writable signal',2)end return function(cS,cT)return if cQ
~=nil then cQ(cO,cS,cT)else cd(cR,cS,cT)end end error(`Flux.setter expects a node, got {
h(cO)}`,2)end@native local function cO(cP,cQ)local cR,cS=ar,az if cS==nil and cR
~=nil and cR~=aA then az=cR end ar,ax=nil,nil local cT=if not cQ and type(cP)==
'table'then getmetatable(cP)else nil if cQ then bB(cP)elseif cT==cj or cT==ck or
cT==cl then bB(rawget(cP,1))else n(cP)end ar,az,ax=cR,cS,nil end local cP=f.
create({computed=cK,signal=cJ,onDestroy=cf,warn=j,runProtected=function(cP)local
cQ,cR,cS,cT,cU=ar,aw,ay,aX,az local cV,cW=pcall(cP)if cV then return true,cW,cQ
end cv(true,cQ,cR,cS,cT,cU,nil)if cQ and cQ[x]then bD(cQ,x,cQ[o],false)end
return false,cW,if cQ and cQ[u]~=nil then cQ else nil end,recover=function(cP,cQ
,cR,cS)local cT,cU,cV=ar,aw,ay ar,ax,aw,ay,aU=nil,nil,cP,true,true local cW,cX=
pcall(cQ,cR,cS)ar,ax,aw,ay,aU=cT,nil,cU,cV,cV or aX~=nil if not cW then error(cX
,0)end return cX end})local function cQ(cR,cS,cT)return cP(cR,cS,cT)end local cR
={signal=cJ,computed=cK,effect=cL,getter=cM,setter=cN,createSignal=cD,createMemo
=cE,createEffect=cF,flush=b0,scope=cG,here=function()if a2()==nil then error(
[[Flux.here() must be called inside a reactive scope or effect]],2)end local cR=
cG(a9)local cS=rawget(cR,1)return function(cT)return if cS[u]~=false then cx(cR,
cT)else nil end end,cleanup=cr,dispose=function(cR)cO(cR,false)end,getOwner=ct,
withOwner=cx,untrack=ci,raw=(function(cR)return cq(cR,false)end),read=(function(
cR)return cq(cR,true)end),safe=cQ,context=e.context,bindContext=e.bindContext,
isNode=cn,isReactive=co,isTracking=function()return ar~=nil end,_internal=table.
freeze({new=function(cR,cS,cT)return if cn(cR)then cR elseif type(cR)==
'function'then(if cS then cL(cR)else cK(cR,cT))else cJ(cR,cT)end,isDynamic=co,
isRawStale=function(cR)return cR[q]==0 end,isSignal=function(cR)return type(cR)
=='table'and getmetatable(cR)==ck end,isComputed=function(cR)return type(cR)==
'table'and getmetatable(cR)==cl end,signalGet=ck.get,signalSet=ck.set,
computedGet=cl.get,syncEffect=bZ,disposeRaw=function(cR)if cR~=nil and cR[D]~=
nil then cO(cR,true)end end,version=function(cR)local cS=rawget(cR,1)local cT=cS
[p]return if cT==nil then cS[z]elseif cT==H or cT==I then 0 else cS[t]end,
isObserved=a1,isLiveTracking=function()return ar~=nil and(aJ or ar[p]==H or ar[r
]~=false)end,liveHooks=function()return aL end,isCleanable=m,register=l,
watchUnobserved=ch,getCtx=function()return aX end,isolate=cy,suspend=cu,restore=
cv,hasPending=aY,snapshot=function()return ar,aw,ay,aX,az,ax end,setWake=
function(cR)local cS=aj aj=cR return cS end,kindOf=k,SignalMT=ck,Node=table.
freeze(cj),isStale=function(cR)local cS=rawget(cR,1)if cS[q]==0 or _==H then
return cS[q]==0 end local cT=cS[p]==H for cU=if cT then G else y,cS[if cT then E
else v]-2,2 do local cV=cS[cU]if cV[p]~=nil and cV[q]>aa and cV[q]~=Y then
return true end end return false end,isObservedOrTracking=function(cR)local cS=
rawget(cR,1)return a1(cR)or(cS~=nil and((ar~=nil and(aJ or ar[p]==H or ar[r]~=
false)and bc(ar,as,at,au,cS))or(aF>0 and bf(cS,nil,false))))end,offDestroy=
function(cR,cS)local cT=rawget(cR,1)local cU=cT and cT.destroys local cV=if cU
then table.find(cU,cS)else nil if cV then local cW=#cU if cW==1 then cT.destroys
=nil a7()else cU[cV],cU[cW]=cU[cW],nil end end end,pruneWhenUnobserved=function(
cR,cS)local cT=rawget(cR,1)if not cT or a3(cT)then return a9 elseif a1(cR)then
return ch(cR,cS)end local cU,cV=true,nil aK=aK or{}table.insert(aK,function()if
cU and a1(cR)then cV=ch(cR,function()if cU then cS()end end)elseif cU then cU=
false cS()end end)return function()if cU then cU=false if cV~=nil then cV()cV=
nil end end end end})}return table.freeze(cR)end function a.f()local aa=a.cache.
f if not aa then aa={c=b()}a.cache.f=aa end return aa.c end end do local 
function aa()local ab,ac,ad=a.c(),a.b(),a.f()local ae,af,ag,ah,ai=ac.task,ac.
isRoblox,ac.typeof,ac.warn,ad._internal local aj,ak,al,am,an,ao,ap,aq,ar,as=ad.
bindContext,ad.cleanup,ab._internal.clean,ad.effect,ad.getOwner,ad.signal,ad.raw
,ad.read,ad.untrack,ad.isNode local at,au,av,aw,ax,ay,az=ai.Node.get,ai.Node.
peek,ai.isolate,ai.suspend,ai.restore,ai.kindOf,ai.new local aA,aB,aC,aD,aE,aF,
aG,aH,aI=ai.isSignal,ai.isComputed,ai.isStale,ai.signalGet,ai.computedGet,ai.
syncEffect,ai.disposeRaw,ai.offDestroy,ai.version local aJ,aK,aL,aM,aN=table.
freeze({type='Model'}),table.freeze({type='Portal'}),table.freeze({}),nil,
function()end local aO=(table.freeze({}))local aP,aQ=table.freeze({__mode='v'}),
table.freeze({})local function aR(aS)return setmetatable({},{__mode=aS or'k'})
end local aS,aT=aR(),aR()local aU,aV,aW,aX=aR(),aR(),aR(),aR()local aY,aZ,a_=aR(
),aR('kv'),aR()local a0,a1=0,0 local a2 local function a3(a4)if type(a4)==
'table'and not table.isfrozen(a4)then return rawget(a4,aQ)end return aS[a4]end
local function a4(a5,a6)if type(a5)=='table'and not table.isfrozen(a5)then
rawset(a5,aQ,a6)else aS[a5]=a6 end end local function a5(a6)local a7=a6.
parentRef return if a7~=nil then a7[1]else nil end local function a6(a7)if a7~=
nil then a7:Disconnect()end return nil end local function a7(a8)if a8~=nil then
a8:Destroy()end return nil end local function a8(a9)if an()~=nil then ak(a9)end
end local function a9(b,ba)local bb=table.find(b,ba)if bb~=nil then table.
remove(b,bb)end end local function b(ba)return ay(ba)=='Instance'end local 
function ba(bb)return type(bb)=='table'and rawget(bb,1)==aK end local function 
bb(bc,bd,be)bc:SetAttribute(bd,be)end local function bc(bd,be,bf)(bd)[be]=bf end
local function bd(be,bf)return be[bf]end local function be(bf,bg,bh,bi)ah(`[Flux] failed to set {
if bf then'attribute'else'property'} "{bg}" of {bh:GetFullName()}: {bi}`)end
local function bf(bg,bh)return if bh then'$'..bg else bg end local function bg(
bh,bi,bj,bk)local bl=aT[bh]local bm=bl and bl[bi]if bl~=nil and(bm==bj or(bk and
type(bm)=='table'and(bm)[1]==bj))then bl[bi]=nil aT[bh]=if next(bl)==nil then
nil else bl end end local function bh(bi,bj)if not af then bi.Parent=bj return
true end local bk,bl=pcall(bc,bi,'Parent',bj)if not bk and not(type(bl)==
'string'and string.find(bl,'is locked',1,true)~=nil)then error(bl,0)end return
bk end local function bi(bj,bk,...)local bl=if bj~=nil then bj[bk]else nil if
type(bl)=='function'then return av(pcall,bl,bj,...)end return false,nil end
local function bj(bk,bl)local bm,bn=bi(bk,'IsDescendantOf',bl)return bm and bn==
true end local function bk(bl,...)return bl(...)end local function bl(bm,bn,bo)
local bp,bq=bm.fn,bm.skipVer bm.skipVer=nil if bp~=nil and(bq==nil or bo~=bq)
then ae.spawn(bp,bn)end end local function bm(bn,bo,bp,bq,br)local bs,bt,bu,bv,
bw,bx,by=aw()local bz,bA=(pcall)(if bp then bb else bc,bn,bo,bq)ax(bs,bt,bu,bv,
bw,bx,by)if not bz and br then be(bp,bo,bn,bA)elseif not bz then error(bA,0)end
end local function bn(bo,bp,bq,br)bo[bq]=br return function()bg(bp,bq,br,true)
br()end end local function bo(bp,bq,br)local bs,bt=aT[bp],bf(bq,br)local bu=bs
and bs[bt]if bs==nil or bu==nil then return end bs[bt]=nil aT[bp]=if next(bs)==
nil then nil else bs if type(bu)=='function'then bu()elseif type(bu)=='table'
then for bv,bw in bu do if type(bw)=='function'then(bw)()else al(bw)end end end
end local function bp(bq)local br=if a_[bq]==nil then(bq).Destroying else nil if
br~=nil then a_[bq]=true br:Once(function()a_[bq],aX[bq],aU[bq],aV[bq],aW[bq]=
nil,nil,nil,nil,nil local bs=aY[bq]if bs~=nil then bs.remConn,aY[bq]=a6(bs.
remConn),nil end end)end end local function bq(br)bp(br)local bs=aY[br]if bs~=
nil then return bs end local bt=(br).ChildRemoved local bu={slots={},tail=(aX[br
]or 0)+1,dirty=bt==nil,remConn=nil}bu.remConn=if bt~=nil then bt:Connect(
function()bu.dirty=true end)else nil aY[br]=bu return bu end@native local 
function br(bs,bt)local bu=aV[bs]if aU[bs]or(bu==nil and not bs:IsA('GuiObject')
)then return bt end local bv=bs local bw=bv.LayoutOrder if bw~=0 and bw~=bu then
return bt elseif bw~=bt then bv.LayoutOrder=bt end aV[bs]=bt return bt+1 end
local function bs(bt,bu,bv)local bw=if bv~=nil and bu<bv and not aU[bt]then(bt).
LayoutOrder else-1 local bx=if bw==0 or aV[bt]==bw then bv else bu return bx,br(
bt,bx)end local function bt(bu,bv,bw,bx,by,bz)local bA=bv.slots local bB,bC=bw,
bx for bD=bw,#bA do local bE=bA[bD]local bF,bG=bE.child,bE.bind if bF~=nil and
bF~=by and bF.Parent==bu then local bH,bI=bs(bF,bC,bE.offset)bA[bB],bB,bC=bE,bB+
1,bI elseif bG~=nil and bG~=bz and a5(bG)==bu then local bH=if bE.offset~=nil
and bC<bE.offset then bE.offset else bC bG.order=bH for bI,bJ in bG.list do bH=
if bJ.Parent==bu then br(bJ,bH)else bH end bG.lastEndOrder,bA[bB],bB,bC=bH,bE,bB
+1,bH end end for bD=bB,#bA do bA[bD]=nil end bv.tail,bv.dirty=bC,if bw==1 and
bv.remConn~=nil then false else bv.dirty return bC end local function bu(bv)
local bw=aY[bv]if bw~=nil then bt(bv,bw,1,(aX[bv]or 0)+1,nil,nil)if#bw.slots==0
then bw.remConn,aY[bv]=a6(bw.remConn),nil end end end local function bv(bw,bx,by
,bz,bA)return if not bx.dirty and by then bx.tail else bt(bw,bx,1,(aX[bw]or 0)+1
,bz,bA)end local function bw(bx,by,bz)local bA=bq(bx)local bB=bv(bx,bA,a5(by)~=
bx,nil,by)local bC=if bz~=nil and bB<bz then bz else bB bA.tail,bA.slots[#bA.
slots+1]=bC,{bind=by,offset=bz}return bC end local function bx(by,bz)if aV[bz]==
nil and not bz:IsA('GuiObject')then return end bp(by)local bA,bB=aW[bz],aY[by]if
bB==nil then local bC,bD=bs(bz,(aX[by]or 0)+1,bA)aX[by]=if bD>bC then bC else aX
[by]return end local bC,bD=bs(bz,bv(by,bB,aZ[bz]~=by,bz,nil),bA)bB.tail,aZ[bz],
bB.slots[#bB.slots+1]=bD,by,{child=bz,offset=bA}end local function by(bz,bA,bB)
local bC=if bz~=nil then aY[bz]else nil if bC==nil then return elseif bB~=nil
and bC.dirty then bu(bz)return end local bD,bE=bC.slots,#bC.slots if bB~=nil and
bE>0 and bD[bE].bind==bA then bC.tail=bB return end for bF=1,bE do if bD[bF].
bind==bA then if bB==nil then table.remove(bD,bF)bu(bz)elseif bD[bF+1]~=nil then
bt(bz,bC,bF+1,bB,nil,nil)else bC.tail=bB end return end end end@native local 
function bz(bA,bB,bC,bD)if b(bA)then bB[#bB+1]=bA elseif as(bA)then bz(at(bA),bB
,bC,bD)elseif ba(bA)then bC[#bC+1]=bA elseif type(bA)=='table'and not(bD~=nil
and bD[bA])then local bE,bF=bD,#bB for bG,bH in bA do if b(bH)then bF+=1 bB[bF]=
bH else bE=bE or{}(bE)[bA]=true bz(bH,bB,bC,bE)bF=#bB end end end return bB end
local function bA(bB,bC,bD)local bE=bB.portals if bD==0 then for bF=1,if bE~=nil
then#bE else 0 do bE[bF].stop()end if bE~=nil then table.clear(bE)end return end
local bF,bG=bB.nextPortals or{},if bE~=nil then#bE else 0 bB.nextPortals=nil
table.clear(bF)for bH=1,bD do local bI=nil for bJ=1,bG do if bE[bJ]and bE[bJ].
spec==bC[bH]then bI,bE[bJ]=bE[bJ],false break end end bF[bH]=bI or{spec=bC[bH],
stop=aN}end for bH=1,bG do if bE[bH]then bE[bH].stop()end end if bE~=nil then
table.clear(bE)end bB.portals,bB.nextPortals=bF,bE for bH=1,bD do bF[bH].stop=if
bF[bH].stop==aN then av(a2,bF[bH].spec)else bF[bH].stop end end@native local 
function bB(bC,bD,bE,bF,bG)local bH,bI,bJ=bD.list,#bD.list,#bF local bK,bL=bD.
order or 1,0 if bI>0 then local bM=if bI<bJ then bI else bJ while bL<bM and bH[
bL+1]==bF[bL+1]do bL+=1 end local bN=0 local bO=bM-bL while bN<bO and bH[bI-bN]
==bF[bJ-bN]do bN+=1 end local bP,bQ=bI-bN,bJ-bN if bL<bP then local bR=bC.
scratchIncoming or{}bC.scratchIncoming=nil for bS=bL+1,bQ do bR[bF[bS] ]=true
end for bS=bL+1,bP do if bH[bS].Parent==bE and bR[bH[bS] ]==nil then bh(bH[bS],
nil)end end table.clear(bR)bC.scratchIncoming=bR end for bR=bJ+1,bI do bH[bR]=
nil end end for bM=1,bJ do local bN=bF[bM]bK=br(bN,bK)if bM>bL then bH[bM]=bN
end if bN.Parent~=bE then bh(bN,bE)end end bA(bD,bG,#bG)table.clear(bF)table.
clear(bG)bC.scratchChildren,bC.scratchPortals,bD.lastEndOrder=bF,bG,bK by(bE,bD,
bK)end local function bC(bD,bE)local bF=bD.children local bG=if bF~=nil then a5(
bF)else nil if bF==nil or bG==nil then return end while as(bE)do bE=at(bE)end
local bH,bI=bD.scratchChildren or{},bD.scratchPortals or{}bD.scratchChildren,bD.
scratchPortals=nil,nil if ba(bE)then bI[1]=bE elseif b(bE)then bH[1]=bE elseif
type(bE)=='table'then bz(bE,bH,bI,nil)end av(bB,bD,bF,bG,bH,bI)end local 
function bD(bE,bF)if bF~=nil then return bE,bF,false end local bG=string.byte(bE
)local bH,bI=bG==95 and string.sub(bE,1,6)=='_attr_',bG==95 and string.sub(bE,1,
5)=='_tag_'local bJ=if bG==36 or bG==35 then 1 elseif bH then 6 elseif bI then 5
else 0 if bJ==0 then return bE,false,false end local bK,bL=string.sub(bE,bJ+1),
bG==36 or bH if bK==''then local bM=if bG==36 then'attribute name after "$"'
elseif bG==35 then'tag name after "#"'elseif bH then
'attribute name after "_attr_"'else'tag name after "_tag_"'error(`{bM} cannot be empty`
,4)end return bK,bL,not bL end local function bE(bF,bG,bH)local bI=ac.
getService('CollectionService')if bI==nil then return aN end local bJ=bF:HasTag(
bG)local function bK(bL)local bM=if bL==bF then bF:HasTag(bG)else bJ if bM~=bJ
then bJ=bM bH(bM)end end local bL={bI:GetInstanceAddedSignal(bG):Connect(bK),bI:
GetInstanceRemovedSignal(bG):Connect(bK),bF.AncestryChanged:Connect(function()
bK(bF)end)}local function bM()for bN,bO in bL do bO:Disconnect()end end bL[4]=bF
.Destroying:Connect(bM)return bM end local function bF(bG,bH,bI)local bJ=bG
local bK=false return function()if bK or not bG:IsDescendantOf(game)then return
end bK=true local bL,bM=pcall(bI,bJ[bH])bK=false if not bL then error(bM,0)end
end end local function bG(bH,bI,bJ,bK)if bJ then return bH:
GetAttributeChangedSignal(bI):Connect(function()bK(bH:GetAttribute(bI))end)
elseif af and(bI=='AbsoluteSize'or bI=='AbsolutePosition')then return bH:
GetPropertyChangedSignal(bI):Connect(bF(bH,bI,bK))end local bL=bH return bH:
GetPropertyChangedSignal(bI):Connect(function()bK(bL[bI])end)end local function 
bH(bI,bJ,bK,bL)local bM,bN=bI.inst,bI.skip bI.skip=nil if bM==nil or(bN~=nil and
bN==bK)then return end local bO=if bI.attr then bb else bc if not bL then bO(bM,
bI.prop,bJ)return end local bP,bQ=pcall(bO,bM,bI.prop,bJ)if not bP then be(bI.
attr,bI.prop,bM,bQ)end end local function bI(bJ,bK,bL,bM)for bN=1,bK do a1=bN
bH(bJ[bN],bL,bM,false)end end local function bJ(bK,bL,bM)local bN=bK.binds local
bO=if bN~=nil then#bN else 0 if bO==1 and bN~=nil then bH(bN[1],bL,bM,true)
elseif bO>1 and bN~=nil then local bP,bQ=table.move(bN,1,bO,1,(table.create(bO))
),a1 a1=1 local bR=pcall(bI,bP,bO,bL,bM)local bS=a1 a1=bQ if not bR then for bT=
bS,bO do bH(bP[bT],bL,bM,true)end end end end local function bK(bL,bM)if bM.pin
~=nil or(bM.fn~=nil and#bM.fn>0)or(bM.binds~=nil and#bM.binds>0)then return end
bM.eff,bM.flushed,bM.value=a7(bM.eff),false,nil if a3(bL)==bM and bM.children==
nil then local bN=bM.destroyCleanup a4(bL,nil)bM.destroyCleanup=nil if bN~=nil
then aH(bL,bN)end end end local function bL(bM,bN)local bO=a3(bM)local bP=if bO
~=nil then bO.children else nil if bO==nil or bP==nil then return end bP.
cleanupConnection,bP.eff=a6(bP.cleanupConnection),a7(bP.eff)by(bN or a5(bP),bP,
nil)bA(bP,aO,0)for bQ,bR in bP.list do if bR and bR.Parent~=nil and(bN==nil or
bR.Parent==bN)then bh(bR,nil)end end table.clear(bP.list)table.clear(bP)bO.
children=nil bK(bM,bO)end local function bM(bN,bO)bO.flushed=false local bP=if
aA(bN)then aD elseif aB(bN)then aE else aq@native local function bQ()local bR,bS
,bT=bO.flushed,bO.binds,bO.fn bO.flushed=true local bU,bV=bP(bN),aI(bN)bO.value,
bO.ver=bU,bV local bW=bT~=nil and#bT>0 if bW and not bR then bW=false for bX,bY
in bT do if bY.skipVer~=nil and bY.skipVer~=bV then bW=true elseif not bW and bY
.skipVer==bV then bY.skipVer=nil end end end local bX=if bS~=nil then#bS else 0
if not bW and bX==1 and bS~=nil and bS[1].skip~=nil then local bY=bS[1].skip bS[
1].skip=nil if bY==bV then return end end if bW or bX>0 then local bY,bZ,b_,b0,
b1,b2,b3=aw()if bW and bT~=nil then local b4=#bT if b4==1 then bl(bT[1],bU,bV)
else for b5,b6 in table.move(bT,1,b4,1,(table.create(b4)))do bl(b6,bU,bV)end end
end bJ(bO,bU,bV)ax(bY,bZ,b_,b0,b1,b2,b3)end end return av(am,bQ)end local 
function bN(bO,bP)local bQ,bR=false,false local bS local function bT()bR=true
bS()end function bS()if bQ then return end bQ=true if not bR then aH(bO,bT)end
bP()end bO:onDestroy(bT)return bS end local function bO(bP)local bQ=a3(bP)if bQ
~=nil then return bQ end local bR={flushed=false}a4(bP,bR)local function bS()if
a3(bP)~=bR then return end bR.destroyCleanup,bR.eff=nil,a7(bR.eff)local bT,bU=bR
.fn,bR.binds if bT~=nil then for bV,bW in bT do bW.fn=nil end table.clear(bT)end
if bU~=nil then for bV,bW in bU do bW.inst=nil end table.clear(bU)end if bR.
children~=nil then bL(bP)end a4(bP,nil)end bR.destroyCleanup=bS bP:onDestroy(bS)
return bR end local bP={pinOrder=function(bP)aU[bP],aV[bP],aW[bP]=true,nil,nil
end,setAutoOrder=function(bP,bQ)if not bP:IsA('GuiObject')or aU[bP]then return
end local bR=bP if bR.LayoutOrder~=0 and aV[bP]~=bR.LayoutOrder then return end
bR.LayoutOrder=bQ aU[bP]=if bQ==0 then true else aU[bP]aV[bP],aW[bP]=if bQ>0
then bQ else nil,if bQ>0 then bQ else nil end,placeChildOrder=bx,
applyLayoutOrder=br,setAttribute=bb,setProperty=bc,onChanged=bG,onTagChanged=bE,
syncPortals=bA,bindDestroy=bN,release=bo,isPortal=ba}function bP.model(bQ)if not
as(bQ)then error('Flux.model expects a reactive node',2)end return(table.freeze(
{aJ,bQ}))end function bP.isModel(bQ)return type(bQ)=='table'and rawget(bQ,1)==aJ
end bP.modelNode=(function(bQ)return if bP.isModel(bQ)then(bQ)[2]else nil end)
function bP.children(bQ,bR,bS)a0+=1 local bT,bU=bO(bQ),a0 local bV=(
setmetatable({bR},aP))local function bW()if bT.children~=nil and bT.children.
token==bU then bL(bQ,bV[1])end end local bX=bT.children or{list={}}if bT.
children~=nil then bX.cleanupConnection,bX.eff=a6(bX.cleanupConnection),a7(bX.
eff)local bY=a5(bX)if bY~=nil and bY~=bR then by(bY,bX,nil)for bZ,b_ in bX.list
do if b_ and b_.Parent==bY then bh(b_,nil)end end table.clear(bX.list)end end bT
.children=bX local bY=bw(bR,bX,bS)bX.cleanupConnection,bX.offset,bX.order,bX.
lastEndOrder,bX.parentRef,bX.token=bR.Destroying:Once(bW),bS,bY,bY,bV,bU local
bZ=av(am,function()bC(bT,at(bQ))end)bX.eff=bZ local b_,b0=pcall(au,bZ)if not b_
then if bT.children==bX and bX.token==bU then bL(bQ,bR)else bZ:Destroy()end
error(b0,0)end return bW end function bP.listen(bQ,bR)if not as(bQ)then error(`Flux.listen expects a reactive node, got {
ag(bQ)}`,2)elseif type(bR)~='function'then error(`Flux.listen expects a function, got {
ag(bR)}`,2)end local bS=bO(bQ)local bT=bS.eff or bM(bQ,bS)bS.eff=bT local bU={fn
=bR}local bV,bW if not bS.flushed and not(bS.binds~=nil and#bS.binds>0)then bV,
bW=pcall(au,bT)else bV,bW=pcall(ap,bQ)bU.skipVer=if bV and(not bS.flushed or aC(
bT))then aI(bQ)else nil end if not bV then bK(bQ,bS)error(bW,0)elseif a3(bQ)~=bS
then return aN end local bX=bS.fn or{}bS.fn,bX[#bX+1]=bX,bU local function bY()
if bU.fn~=nil then bU.fn,bU.skipVer=nil,nil a9(bX,bU)bK(bQ,bS)end end a8(bY)
return bY end function bP.from(bQ,bR,bS,bT)local bU,bV,bW=bD(bS,bT)local bX,bY=
bQ,bR local function bZ(b_)bX:set(b_)end local b_ if bW then bX:set(bR:HasTag(bU
))b_=bE(bR,bU,bZ)else bX:set(if bV then bR:GetAttribute(bU)else bY[bU])local b0=
bG(bR,bU,bV,bZ)if af and not bV and(bU=='AbsoluteSize'or bU=='AbsolutePosition')
then local b1,b2=ac.getService('RunService'),bF(bR,bU,bZ)local b3,b4=false,nil
local b5=bR.AncestryChanged:Connect(function()b4=a6(b4)if b3 or not bR:
IsDescendantOf(game)then return end b2()b4=if not b3 and b4==nil and b1~=nil
then b1.Heartbeat:Once(function()b4=nil if not b3 then b2()end end)else b4 end)
b_=function()b3,b4=true,a6(b4)b0:Disconnect()b5:Disconnect()end else b_=function
()b0:Disconnect()end end end local b0=nil local b1=bN(bQ,function()b0=a6(b0)b_()
end)b0=bR.Destroying:Once(b1)a8(b1)return bQ,b1 end local function bQ(bR)local
bS=type(bR)if as(bR)or b(bR)or(bS~='table'and bS~='userdata')then return nil
elseif ay(bR)=='RBXScriptSignal'then return bR.Connect end local bT=bS=='table'
and getmetatable(bR)==nil for bU,bV in{'Connect','connect'}do if bT then local
bW=rawget(bR,bV)if type(bW)=='function'then return bW end else local bW,bX=av(
pcall,bd,bR,bV)if bW and type(bX)=='function'then return bX end end end return
nil end local function bR(bS,bT)local bU=bQ(bS)if bU==nil then error(`Flux.fromSignal expects an RBXScriptSignal or signal with :Connect(), got {
ag(bS)}`,2)end local bV=ao(bT)local bW,bX=false,nil local bY=bN(bV,function()
local bY=bX bW,bX=true,nil if bY~=nil then al(bY)end end)local bZ,b_=av(pcall,bU
,bS,function(bZ)if not bW then bV:set(bZ)end end)if not bZ then bV:Destroy()
error(b_,0)elseif bW then al(b_)else bX=b_ a8(bY)end return bV end bP.fromSignal
=bR function bP.property(bS,bT)if not b(bS)then error(`Flux.property expects an Instance, got {
ag(bS)}`,2)elseif type(bT)~='string'then error(`Flux.property expects a property, "$Attribute" / "_attr_Attribute", or "#Tag" / "_tag_Tag" name, got {
ag(bT)}`,2)end return(bP.from(ao(aM),bS,bT))end function bP.collection(bS,bT)if
type(bS)~='string'then error(`Flux.collection expects a query string, got {ag(bS
)}`,2)elseif bT~=nil and not b(bT)then error(`Flux.collection expects an Instance root or nil, got {
ag(bT)}`,2)end local bU,bV=ao({}),{}local bW,bX,bY,bZ={},{},false,nil local 
function b_(b0,b1)local b2=if not bY and b0~=nil and type(b0.Connect)==
'function'then(b0):Connect(b1)else nil if b2~=nil and bY then al(b2)elseif b2~=
nil then bV[#bV+1]=b2 end end local function b0()if not bY then bU:set(table.
clone(bW),true)end end local function b1(b2)if bX[b2]then return false end bX[b2
],bW[#bW+1]=true,b2 return true end local function b2(b3)if not bY and b1(b3)
then b0()end end local function b3(b4)if not bY and bX[b4]then bX[b4]=nil a9(bW,
b4)b0()end end local function b4(b5)if bY or#bW==0 then return end local b6=0
for b7=1,#bW do local b8=bW[b7]if b8==b5 or bj(b8,b5)then bX[b8]=nil else b6+=1
bW[b6]=b8 end end if b6<#bW then for b7=b6+1,#bW do bW[b7]=nil end b0()end end
local b5=bN(bU,function()local b5=bZ bY,bZ=true,nil if b5~=nil then local b6=
pcall(b5.Destroy,b5)end for b6=1,#bV do al(bV[b6])end table.clear(bV)end)local
b6,b7=if bT~=nil then bT else game,ac.getService('CollectionService')local b8,b9
=bi(b7,'CreateCollection',bS,b6)local c=b8 and b9~=nil if c and bY then local ca
=pcall(b9.Destroy,b9)elseif c then bZ,b9.OnAdded,b9.OnRemoved=b9,b2,b3 if type(
b9.ForEach)=='function'then local ca,cb=pcall(b9.ForEach,b9,b1)if not ca then
ah(`[Flux] collection ForEach error:\n{cb}`)end if#bW>0 then b0()end end end if
not c and not bY and b7~=nil and string.match(bS,'^%.[%w_%-]+$')~=nil then local
ca=string.sub(bS,2)local cb,cc=bi(b7,'GetTagged',ca)local cd,ce=bi(b7,
'GetInstanceAddedSignal',ca)local cf,cg=bi(b7,'GetInstanceRemovedSignal',ca)if
cb and type(cc)=='table'and cd and cf and ce and cg and type(ce.Connect)==
'function'and type(cg.Connect)=='function'then c=true for ch,ci in cc do if bT==
nil or bj(ci,bT)then b1(ci)end end if#bW>0 then b0()end b_(ce,function(ch)if bT
==nil or bj(ch,bT)then b2(ch)end end)b_(cg,b3)if bT~=nil then b_((bT).
DescendantAdded,function(ch)if bY then return end local ci,cj=bi(ch,'HasTag',ca)
if if ci then cj==true else select(2,bi(b7,'HasTag',ch,ca))==true then b2(ch)end
end)b_((bT).DescendantRemoving,b4)end end end if not c and not bY and b6~=nil
and type(b6.QueryDescendants)=='function'then local ca=not(string.find(bS,':not'
,1,true)or string.find(bS,':has',1,true)or string.find(bS,':empty',1,true))local 
function cb(cc)if bY then return end local cd,ce=bi(b6,'QueryDescendants',bS)if
not cd or type(ce)~='table'then return end local cf,cg={},{}for ch,ci in ce do
if(cc==nil or(ci~=cc and not bj(ci,cc)))and not cg[ci]then cg[ci],cf[#cf+1]=true
,ci end end local ch=#cf~=#bW for ci=1,if ch then 0 else#cf do if bW[ci]~=cf[ci]
then ch=true break end end if ch then bW,bX=cf,cg b0()end end cb(nil)b_(b6.
DescendantAdded,function()cb(nil)end)local cc=false local function cd()cc=false
cb(nil)end b_(b6.DescendantRemoving,function(ce)if bY then return elseif ca then
b4(ce)else cb(ce)if not bY and not cc then cc=true ae.defer(cd)end end end)if
not bY and b7~=nil then local ce={}local function cf(cg)if not bY and bj(cg,b6)
then cb(nil)end end for cg in string.gmatch(bS,'%.([%w_%-]+)')do if not ce[cg]
then ce[cg]=true local ch,ci=bi(b7,'GetInstanceAddedSignal',cg)local cj,ck=bi(b7
,'GetInstanceRemovedSignal',cg)b_(if ch then ci else nil,cf)b_(if cj then ck
else nil,cf)end end end end a8(b5)return bU end function bP.node(bS,bT)if b(bS)
then if type(bT)~='string'then error(`Flux(instance, property) expects a property, "$Attribute", or "#Tag" name, got {
ag(bT)}`,3)end return(bP.from(ao(aM),bS,bT))elseif bQ(bS)~=nil then return(bP.
fromSignal)(bS,bT)elseif bT~=nil then error(
[[Flux(value) takes a single argument; only an Instance takes a property name (or a signal an initial value)]]
,3)end return az(bS)end bP.call=(function(bS,bT,bU)return bP.node(bT,bU)end)
local function bS(bT,bU,bV)local bW,bX=bT,bU local bY,bZ=type(bW)=='table'and
not as(bW)and getmetatable(bW)==nil,0 if bY then for b_ in bW do if type(b_)==
'number'and b_>=1 and b_<=0x1000000 and b_==math.floor(b_)then bZ=if b_>bZ then
b_ else bZ else bY=false break end end end local b_,b0,b1=nil,nil,nil local 
function b2()local b3,b4=b0,b1 b0,b1=nil,nil return bX(b3,b_,b4)end return
function(b3)local b4 if bY then b4=table.create(bZ)for b5=1,bZ do b4[b5]=aq(bW[
b5])end else b4=aq(bW)end if bV then bV,b_=false,b4 return b3 end b0,b1=b4,b3
local b5=ar(b2)b_=b4 return b5 end end bP.on=bS local function bT(bU,bV,bW,bX,bY
,bZ,b_)if not b_ then bo(bV,bW,bX)end local b0,b1,b2=ap(bU),aI(bU),aT[bV]or{}aT[
bV],b2[bY]=b2,bZ bm(bV,bW,bX,b0,false)return b1 end function bP.to(bU,bV,bW,bX,
bY)a0+=1 local bZ,b_,b0=bO(bU),bX==true,a0 local b1=bf(bW,b_)bZ.eff,bZ.pin=bZ.
eff or bM(bU,bZ),(bZ.pin or 0)+1 local b2,b3=pcall(bT,bU,bV,bW,b_,b1,b0,bY)local
b4=(bZ.pin or 1)-1 bZ.pin=if b4>0 then b4 else nil local b5=aT[bV]if not b2 or
a3(bU)~=bZ or b5==nil or b5[b1]~=b0 then bg(bV,b1,b0)bK(bU,bZ)if not b2 then
error(b3,0)end return aN end local b6=bZ.binds or{}local b7=(setmetatable({inst=
bV,prop=bW,attr=b_,skip=b3},aP))bZ.binds,b6[#b6+1]=b6,b7 return bn(b5,bV,b1,
function()if b7.inst~=nil then b7.inst=nil a9(b6,b7)bK(bU,bZ)end end)end
function bP.toFn(bU,bV,bW,bX,bY)a0+=1 local bZ,b_=bX==true,a0 local b0=bf(bW,bZ)
if not bY then bo(bV,bW,bZ)end local b1=aT[bV]or{}aT[bV],b1[b0]=b1,b_ local b2=(
setmetatable({bV},aP))local b3,b4=false,nil@native local function b5()local b6=
b2[1]if b6==nil then return end local b7=bU(b4)if b3 and(b7==b4 or(b7~=b7 and b4
~=b4))then return end b4=b7 bm(b6,bW,bZ,b7,b3)b3=true end local b6,b7=aF(b5)
local b8=aT[bV]if not b6 or b7==nil then bg(bV,b0,b_)if not b6 then error(b7,0)
end return aN elseif b8==nil or b8[b0]~=b_ then aG(b7)return aN end return bn(b8
,bV,b0,function()aG(b7)end)end function bP.attach(bU,bV,bW,bX)local bY,bZ=aT[bU]
,bf(bV,bW)local b_=bY and bY[bZ]if type(b_)=='function'then bY[bZ]={b_,bX}elseif
b_ then table.insert(b_,bX)end end function bP.portal(bU,bV)if bU~=nil and not
b(bU)and not ai.isDynamic(bU)then error(`Flux.portal expects an Instance, reactive target, or nil, got {
ag(bU)}`,2)end return(table.freeze({aK,bU,bV,(aj(bk))}))end local function bU(bV
)bV.targetConn=a6(bV.targetConn)for bW,bX in bV.subCleanups do bX()end table.
clear(bV.subCleanups)local bW=bV.currentTarget bV.currentTarget=nil if bW~=nil
then for bX,bY in bV.mountedInstances do if bY.Parent==bW then bh(bY,nil)end end
bu(bW)end table.clear(bV.mountedInstances)end local function bV(bW,bX,bY,bZ)if
b(bY)then bq(bX)bx(bX,bY)if bh(bY,bX)then bW.mountedInstances[#bW.
mountedInstances+1]=bY end elseif as(bY)then bW.subCleanups[#bW.subCleanups+1]=
bP.children(bY,bX)elseif type(bY)=='function'then local b_=ad.computed(bY)local
b0,b1=pcall(bP.children,b_,bX)if not b0 then b_:Destroy()error(b1,0)end bW.
subCleanups[#bW.subCleanups+1]=function()b1()b_:Destroy()end elseif ba(bY)then
bW.subCleanups[#bW.subCleanups+1]=a2(bY)elseif type(bY)=='table'and not(bZ and
bZ[bY])then local b_=bZ or{}b_[bY]=true for b0,b1 in bY do bV(bW,bX,b1,b_)end b_
[bY]=nil end end local function bW(bX,bY)bU(bX)if bX.stopped or bY==nil then
return elseif not b(bY)then error(`Flux.portal target must resolve to an Instance or nil, got {
ag(bY)}`,2)end bX.currentTarget,bX.targetConn=bY,(bY).Destroying:Once(bX.clearFn
)local bZ,b_=pcall(bV,bX,bY,bX.content)if not bZ then bU(bX)error(b_,0)end end
function a2(bX)local bY,bZ=bX[2],bX[4]local b_={content=bX[3],mountedInstances={
},subCleanups={},stopped=false}b_.clearFn=function()bU(b_)end local b0=nil local 
function b1()if not b_.stopped then b_.stopped,b0=true,a7(b0)av(bU,b_)end end
local function b2(b3,...)return if bZ~=nil then av(bZ,b3,...)else av(b3,...)end
if ai.isDynamic(bY)then local b3=aL b0=b2(am,function()local b4=aq(bY)if b4~=b3
then b3=b4 av(bW,b_,b4)end end)local b4,b5=pcall(au,b0)if not b4 then ah(`[Flux] {
b5}`)end else b2(bW,b_,bY)end a8(b1)return b1 end bP.mountPortal=a2 return table
.freeze(bP)end function a.g()local ab=a.cache.g if not ab then ab={c=aa()}a.
cache.g=ab end return ab.c end end do local function aa()local ab={defaults=true
,reducedMotion=true}return ab end function a.h()local ab=a.cache.h if not ab
then ab={c=aa()}a.cache.h=ab end return ab.c end end do local function aa()local
ab=a.g()local ac=a.b()local ad=a.h()local ae=a.f()local af,ag,ah,ai=ac.isRoblox,
ac.Color3,ac.Enum,ac.Vector3 local aj,ak,al=ac.typeof,ac.task,ac.warn local am,
an,ao=ae.dispose,ae.effect,ae.getOwner local ap,aq,ar,as=ae.cleanup,ae.
bindContext,ae.isNode,ae.untrack local at=ae._internal local au,av,aw,ax,ay,az=
at.Node.get,at.isolate,at.suspend,at.snapshot,at.restore,at.kindOf local aA=at.
new local aB,aC,aD,aE=ab.from,ab.to,ab.toFn,ab.release local aF,aG,aH,aI=ab.
attach,ab.isModel,ab.onChanged,ab.onTagChanged local aJ,aK=ab.setAttribute,ab.
setProperty local function aL()if ag==nil or ah==nil or ai==nil then return{}end
local aM,aN=ag.new(1,1,1),ag.new(0,0,0)local aO={BackgroundColor3=aM,
BorderColor3=aN,BorderSizePixel=0}local aP=table.clone(aO)aP.Font,aP.Text,aP.
TextColor3=ah.Font.SourceSans,'',aN local aQ={Part={Material=ah.Material.
SmoothPlastic,Size=ai.new(1,1,1),Anchored=true}}local aR={{{'BillboardGui',
'ScreenGui','SurfaceGui'},{ResetOnSpawn=false,ZIndexBehavior=ah.ZIndexBehavior.
Sibling}},{{'Frame','ImageButton','ImageLabel','VideoFrame','ViewportFrame',
'ScrollingFrame'},aO},{{'TextBox','TextButton','TextLabel'},aP},{{'UIListLayout'
,'UIGridLayout','UITableLayout','UIPageLayout'},{SortOrder=ah.SortOrder.
LayoutOrder}}}for aS,aT in aR do for aU,aV in aT[1]do aQ[aV]=table.clone(aT[2])
end end aQ.SurfaceGui.PixelsPerStud,aQ.SurfaceGui.SizingMode=50,ah.
SurfaceGuiSizingMode.PixelsPerStud aQ.ImageButton.AutoButtonColor,aQ.
ScrollingFrame.ScrollBarImageColor3=false,aN aQ.TextBox.ClearTextOnFocus,aQ.
TextButton.AutoButtonColor=false,false return aQ end local aM=aL()local aN,aO=
table.freeze({type='Symbol'}),game local aP=table.freeze({type='PropDefault'})
local function aQ(aR)local aS=if type(aR)~='string'then aR elseif af then aO[aR]
else function(aS,aT)return aS[aR](aS,aT)end return function(aT)return function(
aU)return{aN,aS,aU,aT}end end end local function aR(aS,aT)local aU=aS or{}aU[#aU
+1]=aT return aU end local function aS(aT)return type(aT)=='table'and rawget(aT,
1)==aP end local function aT(aU)return aU[1]~=nil and aU[1]~=true and not aS(aU[
1])end local function aU(aV)return type(aV)=='number'and aV==math.floor(aV)and
math.abs(aV)~=math.huge end local function aV(aW,aX)aW:AddTag(aX)end local 
function aW(aX,aY)aX:RemoveTag(aY)end local function aX(aY)return type(aY)==
'table'and getmetatable(aY)==nil and not table.isfrozen(aY)end local function aY
(aZ,a_,a0)local a1,a2,a3=aZ[4],aZ[2](a_,aZ[4]),aZ[3]local a4,a5=az(a2),if a1==
nil then'a Find selector'else`query "{a1}"`if a4=='Instance'then a0(a2,a3)elseif
a4=='table'then for a6,a7 in a2 do if az(a7)=='Instance'then a0(a7,a3)else al(`[Flux] Instance expected for {
a5}, got {aj(a7)}`)end end else al(`[Flux] Instance expected for {a5}, got {aj(
a2)}`)end end local aZ=table.freeze({Ancestor=(aQ('FindFirstAncestor')),
AncestorClass=(aQ('FindFirstAncestorOfClass')),AncestorIsA=(aQ(
'FindFirstAncestorWhichIsA')),Child=(aQ('FindFirstChild')),ChildClass=(aQ(
'FindFirstChildOfClass')),ChildIsA=(aQ('FindFirstChildWhichIsA')),Descendant=(
aQ(function(aZ,a_)return aZ:FindFirstChild(a_,true)end)),Parent=(aQ(function(aZ)
return aZ.Parent end)),Path=(aQ(function(aZ,a_)local a0=aZ for a1,a2 in string.
split(a_,'.')do if a2~=''and a0~=nil then a0=if a2=='Parent'or a2=='^'then a0.
Parent else a0:FindFirstChild(a2)end end return a0 end)),Query=(aQ(
'QueryDescendants')),QueryFirst=(aQ(function(aZ,a_)return aZ:QueryDescendants(a_
)[1]end))})local a_=setmetatable({},{__mode='k'})local a0=setmetatable({},{
__mode='k'})local function a1(...)local a2={}for a3=1,select('#',...)do local a4
=select(a3,...)if a4~=nil then if type(a4)~='table'then error(`Flux.merge expects tables or nil, got {
aj(a4)}`,2)end for a5,a6 in a4 do a2[a5]=a6 end end end return table.freeze(a2)
end local function a2(...)local a3=if select('#',...)>0 then select(1,...)else
nil return if a3==nil then true else table.freeze({aP,a3})end local function a3(
...)local a4={}local a5=false for a6=1,select('#',...)do local a7=select(a6,...)
if a7~=nil then if type(a7)~='table'then error(`Flux.own expected table at argument #{
a6}, got {aj(a7)}`,2)end for a8,a9 in a7 do a4[a8],a5=a9,a5 or aS(a9)end end end
a_[a4]=a5 return table.freeze(a4)end local function a4(a5,a6)if not aX(a5)then
return a5 elseif a6 and a6[a5]~=nil then return a6[a5]end local a7=table.clone(
a5)local a8=a6 if a8 then a8[a5]=a7 end for a9,b in a7 do if aX(b)then a8=a8 or{
[a5]=a7}a7[a9]=a4(b,a8)end end return a7 end local function a5(a6,a7,a8,a9)local
b=a_[a7]if b==nil then b=false for ba,bb in a7 do if aS(bb)then b=true break end
end if table.isfrozen(a7)then a_[a7]=b end end if b then for ba,bb in a7 do if
a6[ba]==nil and(a8==nil or a8[ba]==a9)and aS(bb)then a6[ba]=a4(rawget(bb,2))end
end end end local function a6(a7,a8,...)local a9,b=select('#',...),type(a7)==
'table'if a9==0 and a8==nil then if not b then return{}elseif getmetatable(a7)==
nil then return table.clone(a7)end local ba={}for bb,bc in a7 do ba[bb]=bc end
return ba elseif a9==0 and type(a8)=='table'and not aT(a8)then local ba,bb={},{}
if b then for bc,bd in a7 do local be=if a8[bc]~=nil then ba else bb be[bc]=bd
end end a5(ba,a8,nil,nil)return ba,bb end local ba=table.pack(a8,...)local bb,bc
,bd,be=ba.n,{},{},{}for bf=1,bb do local bg=ba[bf]local bh=type(bg)~='table'or
aT(bg)be[bf],bd[bf]={},not bh if type(bg)=='table'then for bi,bj in bg do local
bk=if bh then bj else bi if bc[bk]==nil then bc[bk]=bf end end end end local bf=
{}be[bb+1]=bf if b then for bg,bh in a7 do local bi=bc[bg]local bj=if bi~=nil
then be[bi]else bf bj[bg]=bh end end for bg=1,bb do if bd[bg]then a5(be[bg],ba[
bg],bc,bg)end end return table.unpack(be,1,bb+1)end local function a7(a8,a9)if
az(a8)=='Instance'then return(a8):IsA('GuiObject')elseif ar(a8)or ab.isPortal(a8
)then return true elseif type(a8)~='table'or aG(a8)or rawget(a8,1)==aN or(a9 and
a9[a8])then return false end local b=a9 or{}b[a8]=true local ba=false for bb,bc
in a8 do if not aU(bb)or not a7(bc,b)then b[a8]=nil return false end ba=true end
b[a8]=nil return ba end local function a8(a9,b,ba)local bb={}local bc,bd,be=0,-
math.huge,true for bf,bg in a9 do if not b or(aU(bf)and a7(bg,nil))then bc+=1 bb
[bc],be,bd=bf,be and bf>=bd,bf elseif ba then ba[bf]=bg end end if bc>1 and not
be then table.sort(bb)end return bb end local function a9(b,ba,bb,bc)if az(ba)==
'Instance'then local bd=#b+1 ab.setAutoOrder(ba,bb+bd)b[bd]=ba elseif ar(ba)or
ab.isPortal(ba)then b[#b+1]=ba elseif not(bc and bc[ba])then local bd=bc or{}bd[
ba]=true for be,bf in a8(ba,false,nil)do a9(b,ba[bf],bb,bd)end bd[ba]=nil end
end local function b(ba,bb)if ba==nil then return{},{}elseif type(ba)~='table'
then error(`Flux.takeChildren expects a table or nil, got {aj(ba)}`,2)end local
bc={}local bd=a8(ba,true,bc)local be=table.create(#bd)for bf,bg in bd do if bb~=
nil then a9(be,ba[bg],bb,nil)else be[bf]=ba[bg]end end if bb~=nil and#be>0 then
a0[be]=bb end return be,bc end local ba=table.freeze({__mode='v'})local bb=
setmetatable({},{__mode='k'})local bc=setmetatable({},{__mode='k'})local 
function bd(be,bf,bg,bh)local bi=bb[be]local bj=bi and bi[bf]if bg then local bk
=bi or{}bb[be],bk[bf]=bk,(bj or 0)+1 if bh and not bj then av(aV,be,bf)end
elseif bj and bj>1 then(bi)[bf]=bj-1 else if bi then bi[bf]=nil if next(bi)==nil
then bb[be]=nil end end if bh then av(aW,be,bf)end end end local function be(bf,
bg)local bh=bb[bf]if(not bh or not bh[bg])and bf:HasTag(bg)then av(aW,bf,bg)end
end local function bf(bg,bh,bi,bj)local bk=bc[bg]local bl=bk and bk[bh]if bl and
(bi==nil or bl==bi)then bk[bh]=nil if next(bk)==nil then bc[bg]=nil end bl(bg,bj
)end end local function bg(bh,bi,bj,bk)local bl=bc[bh]or{}bc[bh],bl[bi]=bl,bj bk
[#bk+1]=function()bf(bh,bi,bj,false)end end local function bh(bi,bj,bk,bl)bd(bi,
bj,true,true)local bm=false local function bn(bo,bp)if not bm then bm=true bd(bo
,bj,false,bp)end end if bl then bg(bi,bj,bn,bk)else bk[#bk+1]=function()bn(bi,
false)end end end local function bi(bj,bk,bl,bm,bn)if bn then if bn[bk]then
return end bn[bk]=true end bf(bj,bk,nil,true)local bo=if aG(bl)then bl[2]else
nil local bp=if bo==nil and type(bl)=='function'then av(aA,bl)else nil if bo~=
nil then bl=bo elseif bp~=nil then bl,bm[#bm+1]=bp,bp end if ar(bl)then local bq
=bl local br=(setmetatable({bj},ba))local bs,bt,bu=false,false,nil local 
function bv(bw,bx)local by=br[1]if by==nil then return end if not bt and bw~=bs
then bs=bw bd(by,bk,bw,bx)elseif not bt and bx and not bw then be(by,bk)end end
bv(not not bq:peek(),true)local bw=av(an,function()bv(not not au(bq),true)end)bm
[#bm+1]=bw if bo~=nil then local bx=bj:HasTag(bk)if bx then bv(true,false)end bo
:set(bx)bu=ab.bindDestroy(bo,aI(bj,bk,function(by)bv(by,false)bo:set(by)end))bm[
#bm+1]=bu end bg(bj,bk,function(bx,by)if not bt then bt=true if bu then bu()end
bw:Destroy()if bp then bp:Destroy()end if bs then bs=false bd(bx,bk,false,by)end
end end,bm)elseif bl then bh(bj,bk,bm,true)else be(bj,bk)end end local function 
bj(bk,bl,bm,bn)if type(bl)=='string'then bh(bk,bl,bm,false)return elseif aG(bl)
then error(
[[__TAG does not accept Flux.model; wrap named tags as __TAG = { TagName = Flux.model(node) }]]
,0)elseif type(bl)=='function'then bl=av(aA,bl)bm[#bm+1]=bl end if ar(bl)then
local bo=bl local bp=(setmetatable({bk},ba))local bq,br={},false local function 
bs(bt,bu)local bv=bp[1]if bv==nil then bq=bt return end for bw in bt do if not
bq[bw]then bd(bv,bw,true,bu)end end for bw in bq do if not bt[bw]then bd(bv,bw,
false,bu)end end bq=bt end local function bt(bu)if br then return end local bv={
}if type(bu)=='table'then for bw,bx in bu do if type(bx)=='string'then bv[bx]=
true end end elseif type(bu)=='string'then bv[bu]=true end bs(bv,true)end bt(bo:
peek())bm[#bm+1]=av(an,function()bt(au(bo))end)bm[#bm+1]=function()if not br
then br=true bs({},false)end end elseif type(bl)=='table'then for bo,bp in bl do
if type(bo)=='number'then bj(bk,bp,bm,bn)elseif type(bo)=='string'then bi(bk,bo,
bp,bm,bn)end end end end local bk={parent=nil,clean={}}local bl,bm=false,{}local
bn={}local bo={__TAG=true,__ATTR=true,__CLEAN=true,__EVENT=true,__REF=true}local 
function bp(bq,br,bs,bt,bu,bv,bw)if bu then if bu[br]then return end bu[br]=true
end if type(bs)=='function'then bv[#bv+1]=aD(bs,bq,br,bt,bw)elseif aG(bs)then
local bx=bs[2]bv[#bv+1]=aC(bx,bq,br,bt)local by,bz=aB(bx,bq,br,bt)bv[#bv+1]=bz
aF(bq,br,bt,bz)elseif ar(bs)then bv[#bv+1]=aC(bs,bq,br,bt,bw)else if not bw then
aE(bq,br,bt)end local bx,by,bz,bA,bB,bC,bD=aw()if bt then aJ(bq,br,bs)else(bq)[
br]=bs end ay(bx,by,bz,bA,bB,bC,bD)end if not bt and br=='LayoutOrder'then ab.
pinOrder(bq)end end local function bq(br,bs,bt,bu,bv,bw,bx)if ar(bv)then error(`{
bw} is a node: use Flux.model(node) for two-way binding or Flux.property(instance, prop) to follow a property`
,0)elseif type(bv)~='function'then error(`{bw} expects a function called with the new value, got {
aj(bv)}`,0)elseif not bt and not bu and az((br)[bs])=='RBXScriptSignal'then
error(`{bw} is an event, not a property: connect \`{bs}\` as a top-level key`,0)
end local by=aq(bv)bx[#bx+1]=if bu then aI(br,bs,by)else aH(br,bs,bt,by)end
local function br(bs,bt,bu,bv)if af then local bw=bv.className or bs.ClassName
bv.className=bw local bx=bn[bw]or{}bn[bw]=bx local by=bx[bu]if by==nil then by=
az(bt[bu])=='RBXScriptSignal'bx[bu]=by end return by end local bw=bt[bu]return
bw~=nil and(type(bw)=='table'or type(bw)=='userdata')and az(bw)==
'RBXScriptSignal'end local function bs(bt,bu,bv)local bw=string.sub(bt,#bu+1)if
bw==''then error(`{bv} name after "{bu}" cannot be empty`,0)end return bw end
local function bt(bu)for bv=1,#bu do am(bu[bv])end table.clear(bu)end local 
function bu(bv,bw,bx,by)local bz=bx==95 and string.sub(bw,1,7)=='__attr_'local
bA=not bz and bx==95 and string.sub(bw,1,6)=='__tag_'local bB=if bz then bs(bw,
'__attr_','attribute')elseif bA then bs(bw,'__tag_','tag')else string.sub(bw,2)
local bC=bv or{}local bD=#bC bC[bD+1],bC[bD+2],bC[bD+3],bC[bD+4],bC[bD+5]=bB,bz,
bA,by,`"{bw}"`return bC end local function bv(bw,bx,by,bz,bA,bB)if by.seenProps
==nil then local bC={}for bD in bx do if type(bD)~='number'then bC[bD]=true end
end by.seenProps=bC end table.sort(bz)local bC,bD={},bA or{}bD[bx]=true for bE=#
bz,1,-1 do local bF=bz[bE]bC[bF]=(bB(bw,bx[bF],by,bD))end bD[bx]=nil return bC
end local function bw(bx,by,bz,bA)if bA and bA[by]then return nil end local bB,
bC,bD,bE=bz.clean,bz.seenProps,bx,bz.isNew if by.__CLEAN~=nil then bB[#bB+1]=by.
__CLEAN end if by.Parent~=nil and(bC==nil or not bC.Parent)then if bC then bC.
Parent=true end bz.parent=by.Parent end local bF,bG,bH,bI=nil,nil,nil,nil local
bJ,bK,bL,bM,bN,bO,bP,bQ=false,false,false,nil,nil,nil,nil,nil local function bR(
)if bJ then bJ=false ay(bK,bM,bN,bL,bO,bP,bQ)end end for bS,bT in by do local bU
=type(bS)if bU=='number'and aU(bS)then local bV=az(bT)=='Instance'local bW=not
bV and type(bT)=='table'and not aG(bT)if bV or bW or type(bT)=='function'then bH
=aR(bH,bS)if bW and rawget(bT,1)~=aN and not ab.isPortal(bT)and not ar(bT)then
bI=aR(bI,bS)end end continue elseif bU=='string'then local bV=string.byte(bS,1)
if bV==95 then local bW=string.byte(bS,2)if bW==95 and bo[bS]then continue
elseif bW==97 and string.sub(bS,1,6)=='_attr_'then bR()bz.seenAttrs=bz.seenAttrs
or{}bp(bx,bs(bS,'_attr_','attribute'),bT,true,bz.seenAttrs,bB,bE)elseif bW==116
and string.sub(bS,1,5)=='_tag_'then bR()bz.seenTags=bz.seenTags or{}bi(bx,bs(bS,
'_tag_','tag'),bT,bB,bz.seenTags)elseif bW==nil then error(
'property name after "_" cannot be empty',0)else bG=bu(bG,bS,bW,bT)end continue
elseif bV==80 and bS=='Parent'then continue end end local bV=type(bT)if bV~=
'function'and(bV~='table'or(not ar(bT)and not aG(bT)))then if bC==nil or not bC[
bS]then if bC then bC[bS]=true end if not bE then aE(bx,bS,false)end if not bJ
then bK,bM,bN,bL,bO,bP,bQ=aw()bJ=true end bD[bS]=bT if bS=='LayoutOrder'then ab.
pinOrder(bx)end end continue end bR()if bV=='function'and br(bx,bD,bS,bz)then
local bW=bF or{}bF=bW bW[#bW+1],bW[#bW+2]=bD[bS],bT continue end bp(bx,bS,bT,
false,bC,bB,bE)end bR()if by.__ATTR then bz.seenAttrs=bz.seenAttrs or{}for bS,bT
in by.__ATTR do bp(bx,bS,bT,true,bz.seenAttrs,bB,bE)end end if by.__TAG then bz.
seenTags=bz.seenTags or{}bj(bx,by.__TAG,bB,bz.seenTags)end local bS=nil if bH
then table.sort(bH)if bI then bS=bv(bx,by,bz,bI,bA,bw)end elseif bF==nil and bG
==nil and by.__EVENT==nil and by.__REF==nil then return nil end return{props=by,
keys=bH,signals=bF,prefixEvents=bG,nested=bS}end local bx local function by(bz,
bA,bB)if bA==nil then return end local bC,bD=bA.props,bB.clean if bA.keys then
local bE,bF=bA.nested,a0[bC]for bG,bH in bA.keys do local bI=bC[bH]if az(bI)==
'Instance'then ab.placeChildOrder(bz,bI)bI.Parent=bz elseif type(bI)=='function'
then bB.actions=aR(bB.actions,bI)elseif ar(bI)then bD[#bD+1]=ab.children(bI,bz,
if bF~=nil then bF+bH else nil)elseif ab.isPortal(bI)then bD[#bD+1]=ab.
mountPortal(bI)elseif rawget(bI,1)==aN then aY(bI,bz,bx)elseif bE then by(bz,bE[
bH],bB)end end end if bA.signals then for bE=1,#bA.signals,2 do bD[#bD+1]=bA.
signals[bE]:Connect(aq(bA.signals[bE+1]))end end if bA.prefixEvents then local
bE=bA.prefixEvents for bF=1,#bE,5 do bq(bz,bE[bF],bE[bF+1],bE[bF+2],bE[bF+3],bE[
bF+4],bD)end end if bC.__EVENT then for bE,bF in bC.__EVENT do if bE=='__ATTR'or
bE=='__TAG'then for bG,bH in bF do bq(bz,bG,bE=='__ATTR',bE=='__TAG',bH,`__EVENT.{
bE}.{bG}`,bD)end else bq(bz,bE,false,false,bF,`__EVENT.{bE}`,bD)end end end if
bC.__REF then bB.refs=aR(bB.refs,bC.__REF)end end local function bz(bA,bB,bC,bD,
bE,bF)local bG=not bl local bH=if bG then bk else{parent=nil,clean=bC,isNew=bE,
className=bF}if bG then bl=true bH.parent,bH.seenProps,bH.seenAttrs,bH.seenTags,
bH.clean,bH.actions,bH.refs,bH.isNew,bH.className=nil,nil,nil,nil,bC,nil,nil,bE,
bF end local bI=bw(bA,bB,bH)if bD~=nil and type(bB)=='table'then local bJ=bH.
seenProps or bB local bK,bL,bM=bA,bJ.FontFace~=nil,bJ.Font~=nil local bN,bO,bP,
bQ,bR,bS,bT=aw()for bU,bV in bD do if bJ[bU]==nil and not(bU=='Font'and bL)and
not(bU=='FontFace'and bM)then bK[bU]=bV end end ay(bN,bO,bP,bQ,bR,bS,bT)end by(
bA,bI,bH)local bJ,bK,bL=bH.refs,bH.parent,bH.actions if bG then table.clear(bH)
bl=false end if bJ then for bM,bN in bJ do if type(bN)=='function'then local bO=
as(bN,bA)if bO~=nil then bC[#bC+1]=bO end elseif ar(bN)then bN:set(bA)end end
end local bM,bN=type(bK)=='function',bL~=nil and#bL>0 local bO=bM or ar(bK)local
bP=false if bO or bC[1]~=nil or bN then local function bQ()if not bP then bP=
true bt(bC)end end bC[#bC+1]=bA.Destroying:Once(bQ)if ao()then ap(bQ)end end if
bK~=nil then if bO then local bQ=if bM then aD(bK,bA,'Parent',false,bE)else aC(
bK,bA,'Parent',false,bE)if bP then bQ()else bC[#bC+1]=bQ end else if not bE then
aE(bA,'Parent',false)end av(aK,bA,'Parent',bK)end end if bN and bL~=nil and not
bP then for bQ,bR in bL do bC[#bC+1]=ak.defer(aq(bR),bA)end end end local 
function bA(bB,bC,bD,bE,bF)local bG,bH=bm or{},bl bm=nil local bI,bJ,bK,bL,bM,bN
=ax()local bO,bP=(pcall)(bz,bB,bC,bG,bD,bE,bF)if not bO then if not bH then
table.clear(bk)end bl=bH ay(true,bI,bJ,bK,bL,bM,bN)bt(bG)if bE then bB:Destroy()
end error(bP,0)end if bG[1]==nil then bm=bG end return bB end function bx(bB,bC,
bD)ac.requireRoblox('Flux.edit')return bA(bB,bC,bD,false,nil)end local function 
bB(bC,bD)ac.requireRoblox('Flux.new')local bE=bA(ac.Instance.new(bC),bD,if ad.
defaults then aM[bC]else nil,true,bC)if ao()then ap(bE)end return bE end local
bC=setmetatable({},{__index=function(bC,bD)if type(bD)~='string'then error(`String expected, got {
typeof(bD)}`,3)end bC[bD]=function(bE)return bB(bD,bE)end return bC[bD]end})
local bD=table.freeze({})local function bE(bF,bG,bH)if bG~=nil then while ar(bF)
do bF=au(bF)end end if bF==nil then return elseif ab.isPortal(bF)then if bG~=nil
then bG[#bG+1]=bF else ab.mountPortal(bF)end elseif bG==nil and ar(bF)then local
bI={}local bJ=false ap(function()if not bJ then bJ=true ab.syncPortals(bI,bD,0)
end end)an(function()if not bJ then local bK={}bE(bF,bK,nil)ab.syncPortals(bI,bK
,#bK)end end):peek()elseif type(bF)=='table'and az(bF)~='Instance'and not(bH and
bH[bF])then local bI=bH or{}bI[bF]=true for bJ,bK in bF do bE(bK,bG,bI)end bI[bF
]=nil end end local function bF(bG,bH)if type(bG)~='function'then error(`Flux.mount expects a function, got {
aj(bG)}`,2)elseif bH~=nil and az(bH)~='Instance'and not at.isDynamic(bH)then
error(`Flux.mount expects an Instance target, reactive target, or nil, got {aj(
bH)}`,2)end local bI=ae.scope(function()local bI=bG()if bH~=nil then ab.
mountPortal(ab.portal(bH,bI))elseif bI~=nil then bE(bI,nil,nil)end end)local bJ,
bK=false,nil local function bL()if bK~=nil then bK:Disconnect()bK=nil end end
local function bM()if not bJ then bJ=true bL()bI:Destroy()end end bI:onDestroy(
bL)if bH~=nil and az(bH)=='Instance'then bK=(bH).Destroying:Once(bM)end return
bM end return table.freeze({edit=function(bG)return function(bH)return(bx(bG,bH)
)end end,new=function(bG)return bC[bG]end,_internal=table.freeze({construct=bB,
edit=bx}),mount=bF,portal=ab.portal,Flags=ad,Defaults=aM,Find=aZ,split=a6,
splitOwn=a6,takeChildren=b,prop=a2,own=a3,merge=a1})end function a.i()local ab=a
.cache.i if not ab then ab={c=aa()}a.cache.i=ab end return ab.c end end end
local aa=a.f()local ab=a.i()return{scope=aa.scope,createSignal=aa.createSignal,
createEffect=aa.createEffect,flush=aa.flush,new=ab.new,edit=ab.edit}