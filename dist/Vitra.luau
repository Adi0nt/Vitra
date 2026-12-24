--[[
MIT License

Copyright (c) 2020 Microsoft Corporation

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
--!nocheck
--!nolint
-- Generated Vitra with Flux 0.6.0. Edit the strict modules in src.
local __VITRA_FLUX_RUNTIME=(function()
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
end)()
type AccentRamp__DARKLUA_TYPE_a={AccentDark3:Color3,AccentDark2:Color3,
AccentDark1:Color3,Accent:Color3,AccentLight1:Color3,AccentLight2:Color3,
AccentLight3:Color3}type Accent__DARKLUA_TYPE_b=Color3|
AccentRamp__DARKLUA_TYPE_a type Palette__DARKLUA_TYPE_c={IsDark:boolean,
IsContrast:boolean,FocusStroke:Color3,LayerFillDefault:Color3,LayerFillAlt:
Color3,CardFillDefault:Color3,CardStroke:Color3,LayerStroke:Color3,
FlyoutFillDefault:Color3,FlyoutStrokeTransparency:number,DialogFill:Color3,
DialogStroke:Color3,DialogStrokeTransparency:number,ControlFillDefault:Color3,
ControlSolid:Color3,ControlAlt:Color3,ControlAltHover:Color3,ControlAltPressed:
Color3,ControlFillHover:Color3,ControlFillFocused:Color3,ControlFillPressed:
Color3,ControlFillDisabled:Color3,SubtleFillHover:Color3,
SubtleFillHoverTransparency:number,SubtleFillPressed:Color3,
SubtleFillPressedTransparency:number,StrokeDefault:Color3,StrokeStrong:Color3,
StrokeStrongDisabled:Color3,SliderTrack:Color3,Divider:Color3,TextPrimary:Color3
,TextSecondary:Color3,TextTertiary:Color3,TextDisabled:Color3,TextOnAccent:
Color3,TextOnAccentSecondary:Color3,TextOnAccentDisabled:Color3,AccentBase:
Color3,AccentFillDefault:Color3,AccentText:Color3,AccentTextHover:Color3,
AccentTextPressed:Color3,AccentFillHover:Color3,AccentFillPressed:Color3,
AccentFillDisabled:Color3,CloseHover:Color3,ClosePressed:Color3,StatusInfo:
Color3,StatusInfoFill:Color3,StatusSuccess:Color3,StatusSuccessFill:Color3,
StatusWarning:Color3,StatusWarningFill:Color3,StatusError:Color3,StatusErrorFill
:Color3,Scrim:Color3,ScrimTransparency:number,Shadow:Color3,ShadowTransparency:
number,Syntax:Syntax__DARKLUA_TYPE_d}type Syntax__DARKLUA_TYPE_d={read Key:
Color3,read String:Color3,read Number:Color3,read Keyword:Color3}type
Name__DARKLUA_TYPE_e='Dark'|'Light'|'Aquatic'|'Desert'|'Dusk'|'Night sky'|
'Dracula'|'Nord'|'Gruvbox Dark'|'Catppuccin Mocha'|'Tokyo Night'|'One Dark'|
'Monokai'|'GitHub Dark'|'Ros\u{e9} Pine'|'Solarized Dark'|'Solarized Light'|
'Halloween'|'Winter'|'Windows XP'|'Windows Vista'type
FrozenPalette__DARKLUA_TYPE_f=typeof(table.freeze({}::Palette__DARKLUA_TYPE_c))
type FrozenAccent__DARKLUA_TYPE_g=Color3|typeof(table.freeze({}::
AccentRamp__DARKLUA_TYPE_a))type SystemColors__DARKLUA_TYPE_h={Window:Color3,
WindowText:Color3,Hotlight:Color3,GrayText:Color3,Highlight:Color3,HighlightText
:Color3,ButtonText:Color3}type Seed__DARKLUA_TYPE_i={Name:Name__DARKLUA_TYPE_e,
Light:boolean?,Base:Color3,Layer:Color3,Card:Color3,Text:Color3,Accent:Color3,
Success:Color3,Warning:Color3,Error:Color3,Key:Color3,String:Color3,Number:
Color3,Keyword:Color3}type StorageAdapter__DARKLUA_TYPE_j={Read:(key:string)->
string?,Write:(key:string,data:string)->(),Delete:((key:string)->())?,List:(()->
{string})?}type ControlBinding__DARKLUA_TYPE_k={GetValue:(self:any)->any,
SetValue:(self:any,value:any,extra:any?)->()}type Options__DARKLUA_TYPE_l={
Prefix:string?,Storage:StorageAdapter__DARKLUA_TYPE_j?}type
Config__DARKLUA_TYPE_m={Register:(self:Config__DARKLUA_TYPE_m,id:string,control:
ControlBinding__DARKLUA_TYPE_k)->(),Unregister:(self:Config__DARKLUA_TYPE_m,id:
string)->(),Ignore:(self:Config__DARKLUA_TYPE_m,id:string,ignored:boolean?)->(),
IsIgnored:(self:Config__DARKLUA_TYPE_m,id:string)->boolean,Snapshot:(self:
Config__DARKLUA_TYPE_m)->{[string]:any},Apply:(self:Config__DARKLUA_TYPE_m,data:
{[string]:any})->(),Serialize:(self:Config__DARKLUA_TYPE_m)->string,Deserialize:
(self:Config__DARKLUA_TYPE_m,json:string)->(boolean,string?),Save:(self:
Config__DARKLUA_TYPE_m,name:string?)->(boolean,string?),Load:(self:
Config__DARKLUA_TYPE_m,name:string?)->(boolean,string?),Delete:(self:
Config__DARKLUA_TYPE_m,name:string?)->(boolean,string?),List:(self:
Config__DARKLUA_TYPE_m)->{string}}type Typeface__DARKLUA_TYPE_n={Family:string,
Scale:number?}type Face__DARKLUA_TYPE_o={Weight:Enum.FontWeight?,Style:Enum.
FontStyle?,File:string?,Url:string?}type Host__DARKLUA_TYPE_p={isfile:(path:
string)->boolean,isfolder:(path:string)->boolean,makefolder:(path:string)->(),
readfile:(path:string)->string,writefile:(path:string,data:string)->(),
getcustomasset:(path:string)->string,request:((options:{Url:string,Method:string
})->{StatusCode:number,Body:string})?}type Options__DARKLUA_TYPE_q={Name:string,
Faces:{Face__DARKLUA_TYPE_o},Folder:string?,Scale:number?,Host:
Host__DARKLUA_TYPE_p?}type Task__DARKLUA_TYPE_r=Instance|RBXScriptConnection|((
)->())type Maid__DARKLUA_TYPE_s={Fork:(self:Maid__DARKLUA_TYPE_s)->
Maid__DARKLUA_TYPE_s,Give:(self:Maid__DARKLUA_TYPE_s,task:Task__DARKLUA_TYPE_r
)->(),Destroy:(self:Maid__DARKLUA_TYPE_s)->(),IsDestroyed:(self:
Maid__DARKLUA_TYPE_s)->boolean}type Scope__DARKLUA_TYPE_t={Destroy:(
Scope__DARKLUA_TYPE_t)->()}type RuntimeApi__DARKLUA_TYPE_u={createSignal:<T>(T
)->(()->T,(T)->T),scope:<T>((Scope__DARKLUA_TYPE_t)->T)->(Scope__DARKLUA_TYPE_t,
T),createEffect:(()->())->(),flush:()->(),new:(string)->({[string]:any})->any}
type Palette__DARKLUA_TYPE_v=typeof(table.freeze((nil::any)::
Palette__DARKLUA_TYPE_c))type Painter__DARKLUA_TYPE_w=(Palette__DARKLUA_TYPE_v
)->()type MotionMode__DARKLUA_TYPE_x='Full'|'Reduced'|'Off'type
Accelerators__DARKLUA_TYPE_y={entries:{{chord:string,run:()->(),enabled:(()->
boolean)?}},listener:Maid__DARKLUA_TYPE_s}type Context__DARKLUA_TYPE_z={owner:
Maid__DARKLUA_TYPE_s?,preview:((Name__DARKLUA_TYPE_e)->(Palette__DARKLUA_TYPE_v,
boolean,number))?,acrylic:(boolean|(()->number))?,textRevision:(()->number)?,
motion:(()->MotionMode__DARKLUA_TYPE_x)?,continuousMotion:(()->boolean)?,view:
Frame,shell:Frame?,palette:()->Palette__DARKLUA_TYPE_v,scale:()->number,
canUseShortcuts:()->boolean,tabViews:{Frame},popup:Maid__DARKLUA_TYPE_s?,
popupAnchor:GuiObject?,pointerFocus:GuiObject?,capturedInput:InputObject?,
accelerators:Accelerators__DARKLUA_TYPE_y?,handledKey:InputObject?,capture:(()->
())?,stack:{frame:Frame,place:(any)->(),from:UDim2,order:number},sequence:number
}type DividerEntry__DARKLUA_TYPE_A={row:Frame,line:Frame}type
Page__DARKLUA_TYPE_B={view:GuiObject,list:UIListLayout,inset:()->number,wide:
boolean?,minimum:number?}type Tone__DARKLUA_TYPE_C='Accent'|'Secondary'|'Info'|
'Success'|'Warning'|'Error'type RowState__DARKLUA_TYPE_D={setVisible:(boolean)->
(),isVisible:()->boolean,setEnabled:(boolean)->(),isEnabled:()->boolean}type
Scope__DARKLUA_TYPE_E={owner:Maid__DARKLUA_TYPE_s,ctx:Context__DARKLUA_TYPE_z,
host:GuiObject,page:Page__DARKLUA_TYPE_B?,surface:('Dialog'|'Flyout')?,overlay:
Frame?,resizePopup:((number,number)->())?,initialSelection:GuiObject?,dividers:{
DividerEntry__DARKLUA_TYPE_A}?,cards:boolean?,bleed:(()->(number,number))?,
enabled:(()->boolean)?,lastRow:RowState__DARKLUA_TYPE_D?,lastControl:
Scope__DARKLUA_TYPE_E?,height:number?}type Handle__DARKLUA_TYPE_F={Destroy:(self
:unknown)->()}type FocusCache__DARKLUA_TYPE_G={owner:Maid__DARKLUA_TYPE_s,rings:
{[(number|'Pill')]:Frame}}type CommandButton__DARKLUA_TYPE_H={button:TextButton,
width:number,isEnabled:()->boolean,setEnabled:(boolean)->(),isChecked:()->
boolean,setChecked:(boolean)->()}type SharedTip__DARKLUA_TYPE_I={label:TextLabel
,stroke:UIStroke,timer:thread?,owner:any}type ToggleOptions__DARKLUA_TYPE_J={
Title:string,Label:string,Description:string?,Icon:string?,Default:boolean?,
Callback:((boolean)->())?}type LinkOptions__DARKLUA_TYPE_K={Title:string,
Callback:()->()}type Action__DARKLUA_TYPE_L={Title:string,Icon:string?,Swatch:
Color3?,Accelerator:string?,Callback:()->()}type MenuItem__DARKLUA_TYPE_M={Title
:string?,Icon:string?,Swatch:Color3?,Separator:boolean?,Checked:boolean?,Toggle:
boolean?,RadioGroup:string?,Accelerator:string?,Items:{MenuItem__DARKLUA_TYPE_M}
?,CheckedChanged:((boolean)->())?,Disabled:boolean?,Callback:(()->())?}type
MenuFlyoutOptions__DARKLUA_TYPE_N={Anchor:GuiObject?,Position:Vector2?,Width:
number?,AlignLeft:boolean?,Items:{MenuItem__DARKLUA_TYPE_M}}type
SplitOptions__DARKLUA_TYPE_O={Title:string,Label:string,Description:string?,Icon
:string?,Callback:()->(),Items:{Action__DARKLUA_TYPE_L},Style:('Standard'|
'Accent')?}type BarOptions__DARKLUA_TYPE_P={Menus:{{Title:string,Items:{
Action__DARKLUA_TYPE_L}}}}type MenuOptions__DARKLUA_TYPE_Q={Title:string,Label:
string,Description:string?,Icon:string?,Items:{Action__DARKLUA_TYPE_L},Style:(
'Standard'|'Accent')?}type ToggleSplitOptions__DARKLUA_TYPE_R=
ToggleOptions__DARKLUA_TYPE_J&{Items:{Action__DARKLUA_TYPE_L}}type
BadgeKind__DARKLUA_TYPE_S='Accent'|'Info'|'Success'|'Warning'|'Error'type
BadgeValue__DARKLUA_TYPE_T=number|'dot'|nil type BadgeOptions__DARKLUA_TYPE_U={
Title:string,Icon:string?,Value:BadgeValue__DARKLUA_TYPE_T,Kind:
BadgeKind__DARKLUA_TYPE_S?}type PersonOptions__DARKLUA_TYPE_V={Title:string,
Description:string?,Image:string?,Badge:BadgeValue__DARKLUA_TYPE_T,BadgeKind:
BadgeKind__DARKLUA_TYPE_S?}type Bind__DARKLUA_TYPE_W=(number)->()type
Drag__DARKLUA_TYPE_X={Move:(Vector2)->(),Finish:(boolean)->(),Scroll:
ScrollingFrame?,Horizontal:boolean?,Inset:number?}type Handle__DARKLUA_TYPE_Y={
press:(InputObject,GuiObject,(Vector2)->Drag__DARKLUA_TYPE_X?)->(),suppressed:(
InputObject?)->boolean,cancel:()->()}type Preview__DARKLUA_TYPE_Z={follow:(
Vector2)->(),mark:(Vector2,Vector2)->(),destroy:()->()}type Row__DARKLUA_TYPE__=
{[string]:unknown}type Key__DARKLUA_TYPE_0=string|number type
Source__DARKLUA_TYPE_1={Count:(Source__DARKLUA_TYPE_1)->number,Get:(
Source__DARKLUA_TYPE_1,number)->Row__DARKLUA_TYPE__,IndexOf:((
Source__DARKLUA_TYPE_1,Key__DARKLUA_TYPE_0)->number?)?}type
Direction__DARKLUA_TYPE_2='Ascending'|'Descending'|'None'type
Column__DARKLUA_TYPE_3={Id:string,Header:string,Width:(number|string)?,MinWidth:
number?,Align:Enum.TextXAlignment?,Sortable:boolean?,Resizable:boolean?,
Reorderable:boolean?,Hidden:boolean?,Icon:((unknown,Row__DARKLUA_TYPE__)->string
?)?,Tone:((unknown,Row__DARKLUA_TYPE__)->Tone__DARKLUA_TYPE_C?)?,Render:((
TextLabel,unknown,Row__DARKLUA_TYPE__)->())?,Format:((unknown)->string)?,
CommitEdit:((Row__DARKLUA_TYPE__,string,number)->())?}type
Options__DARKLUA_TYPE_4={Id:string?,Config:Config__DARKLUA_TYPE_m?,Columns:{
Column__DARKLUA_TYPE_3},Items:{Row__DARKLUA_TYPE__}?,DataSource:
Source__DARKLUA_TYPE_1?,Height:(number|'Fill')?,MinHeight:number?,Compact:
boolean?,AlternatingRows:boolean?,Dividers:boolean?,Loading:boolean?,EmptyText:
string?,EmptyTitle:string?,EmptyIcon:string?,Key:((Row__DARKLUA_TYPE__)->
Key__DARKLUA_TYPE_0?)?,Copy:((string)->())?,HeaderMenu:boolean?,ClientSort:
boolean?,FrozenColumns:number?,ReorderColumns:boolean?,ColumnsReordered:(({
string})->())?,GroupBy:((Row__DARKLUA_TYPE__)->string)?,AutoSizeSample:number?,
DragSelect:boolean?,SelectionMode:('Extended'|'Single')?,Disabled:((number,
Row__DARKLUA_TYPE__)->boolean)?,SortChanged:((string,Direction__DARKLUA_TYPE_2
)->())?,SelectionChanged:(({number})->())?,RowClicked:((number,
Row__DARKLUA_TYPE__)->())?,CellClicked:((number,Row__DARKLUA_TYPE__,string)->())
?,RowInvoked:((number,Row__DARKLUA_TYPE__)->())?,RowExpand:((number,
Row__DARKLUA_TYPE__,boolean)->())?,RowContextRequested:((number,Vector2)->())?,
RowMenu:((number,Row__DARKLUA_TYPE__)->{MenuItem__DARKLUA_TYPE_M})?,CellTooltip:
boolean?}type Handle__DARKLUA_TYPE_5={Destroy:(unknown)->(),Refresh:(unknown,
boolean?)->(),ScrollIntoView:(unknown,number)->(),GetSelected:(unknown)->{number
},SetSelected:(unknown,{number})->(),SetLoading:(unknown,boolean)->(),SetEmpty:(
unknown,string?,string?)->(),SetColumnWidth:(unknown,string,number)->(),
GetColumnWidth:(unknown,string)->number?,Sort:(unknown,string)->(),SetSort:(
unknown,string,Direction__DARKLUA_TYPE_2)->(),GetSort:(unknown)->(string?,
Direction__DARKLUA_TYPE_2),SetColumnVisible:(unknown,string,boolean)->(),
IsColumnVisible:(unknown,string)->boolean,FitColumn:(unknown,string)->(),
GetColumnOrder:(unknown)->{string},SetColumnOrder:(unknown,{string})->(),
CopySelection:(unknown)->string,GetRow:(unknown,number)->Row__DARKLUA_TYPE__,
BeginEdit:(unknown,number,string)->boolean,SetGroupExpanded:(unknown,string,
boolean)->()}type Decorator__DARKLUA_TYPE_6=(Scope__DARKLUA_TYPE_E,TextButton)->
(Row__DARKLUA_TYPE__)->()type Property__DARKLUA_TYPE_7={Id:string?,Name:string,
Value:unknown,Category:string?,Glyph:string?,Type:string?,Tone:
Tone__DARKLUA_TYPE_C?,Depth:number?,Expanded:boolean?,Invoked:(()->())?,Format:(
(unknown)->string)?}type Options__DARKLUA_TYPE_8={Properties:{
Property__DARKLUA_TYPE_7},Height:(number|'Fill')?,MinHeight:number?,TypeGlyphs:
boolean?,EmptyText:string?,EmptyTitle:string?,EmptyIcon:string?,Copy:((string)->
())?,Toggled:((Property__DARKLUA_TYPE_7,boolean)->())?,PropertyMenu:((
Property__DARKLUA_TYPE_7)->{MenuItem__DARKLUA_TYPE_M})?}type
Handle__DARKLUA_TYPE_9={SetProperties:(unknown,{Property__DARKLUA_TYPE_7},
boolean?)->(),SetExpanded:(unknown,string,boolean)->(),SetFilter:(unknown,string
)->(),CopyValue:(unknown,number)->(),Destroy:(unknown)->()}type
Options__DARKLUA_TYPE_aa={Id:string?,Config:Config__DARKLUA_TYPE_m?,Horizontal:
boolean?,Height:(number|'Fill')?,MinHeight:number?,Size:number?,SecondSize:
number?,Min:number?,Max:number?,SecondMin:number?,Resized:((number)->())?}type
Handle__DARKLUA_TYPE_ab={AddDataGrid:(unknown,Frame,Options__DARKLUA_TYPE_4)->
Handle__DARKLUA_TYPE_5,AddPropertyGrid:(unknown,Frame,Options__DARKLUA_TYPE_8)->
Handle__DARKLUA_TYPE_9,First:Frame,Second:Frame,SetSize:(unknown,number)->(),
GetSize:(unknown)->number,Reset:(unknown)->(),Destroy:(unknown)->()}type
Options__DARKLUA_TYPE_ac={Title:string,Icon:string?,Description:string?,
Placeholder:string?,Default:string?,Suggestions:{string},Callback:((string)->())
?,QuerySubmitted:((string)->())?}type Source__DARKLUA_TYPE_ad={Items:()->{string
},Default:string?,Callback:((string)->())?,QuerySubmitted:((string)->())?,
ShowEmpty:boolean?,OpenOnType:boolean?}type Options__DARKLUA_TYPE_ae={Title:
string,Icon:string?,Description:string?,Default:boolean?,Callback:((boolean)->()
)?}type SwitchOptions__DARKLUA_TYPE_af={Default:boolean?,Callback:((boolean)->()
)?}type Single__DARKLUA_TYPE_ag={Title:string,Icon:string?,Description:string?,
Values:{string},Default:string?,Multi:false?,Search:boolean?,Editable:boolean?,
Placeholder:string?,Callback:((string)->())?,Switch:
SwitchOptions__DARKLUA_TYPE_af?}type Multi__DARKLUA_TYPE_ah={Title:string,Icon:
string?,Description:string?,Values:{string},Default:{string}?,Multi:true,Search:
boolean?,Placeholder:string?,Callback:(({string})->())?,Switch:
SwitchOptions__DARKLUA_TYPE_af?}type Options__DARKLUA_TYPE_ai=
Multi__DARKLUA_TYPE_ah|Single__DARKLUA_TYPE_ag type Kind__DARKLUA_TYPE_aj=
'Search'|'Input'|'Dropdown'|'Button'|'Toggle'|'Separator'|'Spacer'type
Item__DARKLUA_TYPE_ak={Kind:Kind__DARKLUA_TYPE_aj,Id:string?,Title:string?,Icon:
string?,Tooltip:string?,Width:number?,MinWidth:number?,Fill:boolean?,Disabled:
boolean?,Placeholder:string?,Text:string?,Values:{string}?,Checked:boolean?,
IconOnly:boolean?,Style:('Standard'|'Accent'|'Subtle')?,Changed:((string)->())?,
Submitted:((string)->())?,Toggled:((boolean)->())?,Callback:((TextButton)->())?}
type Options__DARKLUA_TYPE_al={Items:{Item__DARKLUA_TYPE_ak}}type
Handle__DARKLUA_TYPE_am={GetText:(unknown,string)->string,SetText:(unknown,
string,string)->(),SetValues:(unknown,string,{string})->(),IsChecked:(unknown,
string)->boolean,SetChecked:(unknown,string,boolean)->(),IsEnabled:(unknown,
string)->boolean,SetEnabled:(unknown,string,boolean)->(),SetItemVisible:(unknown
,string,boolean)->(),Focus:(unknown,string)->(),Destroy:(unknown)->()}type
Entry__DARKLUA_TYPE_an={item:Item__DARKLUA_TYPE_ak,frame:Frame,width:number,grow
:boolean,visible:boolean,getText:(()->string)?,setText:((string)->())?,setValues
:(({string})->())?,isChecked:(()->boolean)?,setChecked:((boolean)->())?,
isEnabled:(()->boolean)?,setEnabled:((boolean)->())?,focus:(()->())?}type
Options__DARKLUA_TYPE_ao={Text:string,Height:number?,Monospace:boolean?,
Selectable:boolean?,Copy:((string)->())?}type Handle__DARKLUA_TYPE_ap={SetText:(
unknown,string)->(),GetText:(unknown)->string,Copy:(unknown)->(),Destroy:(
unknown)->()}type RepeatOptions__DARKLUA_TYPE_aq={Title:string,Callback:()->(),
Delay:number?,Interval:number?,Accent:boolean?}type SwipeAction__DARKLUA_TYPE_ar
={Title:string,Callback:()->()}type SwipeOptions__DARKLUA_TYPE_as={Title:string,
Left:SwipeAction__DARKLUA_TYPE_ar?,Right:SwipeAction__DARKLUA_TYPE_ar?,Height:
number?}type SwipeHandle__DARKLUA_TYPE_at={Open:(unknown,'Left'|'Right')->(),
Close:(unknown)->(),Destroy:(unknown)->()}type ZoomOptions__DARKLUA_TYPE_au={
Height:number?,ZoomedOut:boolean?,Changed:((boolean)->())?}type
ZoomHandle__DARKLUA_TYPE_av={Detail:Frame,Overview:Frame,SetZoomedOut:(unknown,
boolean)->(),IsZoomedOut:(unknown)->boolean,Destroy:(unknown)->()}type
Annotation__DARKLUA_TYPE_aw={Offset:number,Label:string}type
Options__DARKLUA_TYPE_ax={Height:number?,Direction:Enum.ScrollingDirection?,
CanvasSize:UDim2?,Annotations:{Annotation__DARKLUA_TYPE_aw}?,RefreshRequested:((
()->())->())?,PullThreshold:number?}type Handle__DARKLUA_TYPE_ay={View:
ScrollingFrame,Content:Frame,ScrollTo:(unknown,Vector2)->(),Refresh:(unknown)->(
),IsRefreshing:(unknown)->boolean,SetAnnotations:(unknown,{
Annotation__DARKLUA_TYPE_aw})->(),Destroy:(unknown)->()}type
Item__DARKLUA_TYPE_az={Id:string,Title:string,Icon:string?,Description:string?}
type Options__DARKLUA_TYPE_aA={Title:string,Items:{Item__DARKLUA_TYPE_az},
Default:string?,Callback:((string)->())?,CanReorder:boolean?,Reordered:(({string
},string)->())?}type Options__DARKLUA_TYPE_aB={Title:string,Values:{string},
Default:string?,Callback:((string)->())?}type Cell__DARKLUA_TYPE_aE={button:
TextButton,stroke:UIStroke,iso:string,inMonth:boolean}type
Options__DARKLUA_TYPE_aC={Title:string,Description:string?,Icon:string?,Default:
string?,Callback:((string)->())?}type Column__DARKLUA_TYPE_aD={name:string,x:
number,width:number,text:(offset:number)->string?,move:(delta:number)->()}type
Options__DARKLUA_TYPE_aF={Title:string?,Items:{string},Callback:((string,number
)->())?}type Command__DARKLUA_TYPE_aG={Title:string,Icon:string?,Callback:()->()
,Id:string?,IconOnly:boolean?,Disabled:boolean?,Toggle:boolean?,Checked:boolean?
,Accelerator:string?,Tooltip:string?}type Handle__DARKLUA_TYPE_aH={SetEnabled:(
unknown,string,boolean)->(),IsEnabled:(unknown,string)->boolean,SetChecked:(
unknown,string,boolean)->(),IsChecked:(unknown,string)->boolean,Destroy:(unknown
)->()}type Options__DARKLUA_TYPE_aI={Title:string?,Primary:{
Command__DARKLUA_TYPE_aG},Secondary:{Command__DARKLUA_TYPE_aG}?}type
FlyoutOptions__DARKLUA_TYPE_aJ={Anchor:GuiObject?,Primary:{
Command__DARKLUA_TYPE_aG},Secondary:{Command__DARKLUA_TYPE_aG}?}type
PipsOptions__DARKLUA_TYPE_aK={Title:string,Description:string?,Icon:string?,
Count:number,Default:number?,Wrap:boolean?,Callback:((number)->())?}type
SegmentedItem__DARKLUA_TYPE_aL=string|{Title:string,Icon:string?}type
SegmentedOptions__DARKLUA_TYPE_aM={Title:string,Description:string?,Icon:string?
,Values:{SegmentedItem__DARKLUA_TYPE_aL},Default:string?,Callback:((string)->())
?}type Options__DARKLUA_TYPE_aN={Title:string,Icon:string?,Description:string?,
Min:number,Max:number,DefaultLow:number?,DefaultHigh:number?,Rounding:number?,
Callback:((number,number)->())?}type Entry__DARKLUA_TYPE_aO={Title:string,Icon:
string?,Id:string?,Detail:string?,Description:string?}type
Hooks__DARKLUA_TYPE_aP={press:(InputObject,TextButton,string)->(),suppressed:(
InputObject?)->boolean,bound:(TextButton,string?)->()}type Node__DARKLUA_TYPE_aQ
={Id:string?,Title:string,Icon:string?,Expanded:boolean?,Children:{
Node__DARKLUA_TYPE_aQ}?,HasChildren:boolean?,LoadChildren:((
Node__DARKLUA_TYPE_aQ)->{Node__DARKLUA_TYPE_aQ})?}type Options__DARKLUA_TYPE_aR=
{Title:string?,Nodes:{Node__DARKLUA_TYPE_aQ},Default:string?,Callback:((string,
Node__DARKLUA_TYPE_aQ)->())?,Multi:boolean?,SelectionChanged:(({string})->())?,
Height:number?,LoadChildren:((Node__DARKLUA_TYPE_aQ)->{Node__DARKLUA_TYPE_aQ})?}
type Handle__DARKLUA_TYPE_aS={GetSelected:(unknown)->string?,GetSelectedIds:(
unknown)->{string},SetSelected:(unknown,string?)->(),SetExpanded:(unknown,string
,boolean)->(),SetNodes:(unknown,{Node__DARKLUA_TYPE_aQ})->(),Destroy:(unknown)->
()}type Options__DARKLUA_TYPE_aT={Title:string,Icon:string?,Description:string?,
Placeholder:string?,Default:{string}?,MaxTags:number?,Callback:(({string})->())?
}type Item__DARKLUA_TYPE_aU={Id:string?,Title:string,Description:string?,Detail:
string?,Icon:string?}type Options__DARKLUA_TYPE_aV={Title:string?,Items:{
Item__DARKLUA_TYPE_aU},Multi:boolean?,Default:(string|{string})?,Height:number?,
EmptyText:string?,Callback:((any)->())?,CanReorder:boolean?,Reordered:(({string}
,string)->())?}type Filter__DARKLUA_TYPE_a_={button:TextButton,label:TextLabel,
select:(boolean,boolean?)->(),dim:(boolean)->()}type Level__DARKLUA_TYPE_aW=
'Info'|'Warning'|'Error'type Entry__DARKLUA_TYPE_aX={Level:
Level__DARKLUA_TYPE_aW,Text:string,Time:string?,Count:number?}type
Options__DARKLUA_TYPE_aY={Title:string?,Items:{Entry__DARKLUA_TYPE_aX}?,Height:
number?,EmptyText:string?,Copy:(({Entry__DARKLUA_TYPE_aX})->())?,Cleared:(()->()
)?}type Handle__DARKLUA_TYPE_aZ={SetItems:(unknown,{Entry__DARKLUA_TYPE_aX})->()
,GetShown:(unknown)->{Entry__DARKLUA_TYPE_aX},SetLevelShown:(unknown,
Level__DARKLUA_TYPE_aW,boolean)->(),IsLevelShown:(unknown,Level__DARKLUA_TYPE_aW
)->boolean,SetPaused:(unknown,boolean)->(),IsPaused:(unknown)->boolean,Destroy:(
unknown)->()}type Entry__DARKLUA_TYPE_a3={id:string,button:TextButton,content:
Frame,closable:boolean,owner:any,handle:TabItemHandle__DARKLUA_TYPE_a1,separator
:Frame,hover:()->boolean}type TabItemOptions__DARKLUA_TYPE_a0={Id:string?,Title:
string,Icon:string?,Body:string?,Closable:boolean?}type
TabItemHandle__DARKLUA_TYPE_a1={Id:string,Content:Frame,Select:(self:
TabItemHandle__DARKLUA_TYPE_a1)->(),Destroy:(self:TabItemHandle__DARKLUA_TYPE_a1
)->()}type Options__DARKLUA_TYPE_a2={Title:string?,Tabs:{
TabItemOptions__DARKLUA_TYPE_a0},Default:string?,Height:number?,OnAdd:((self:any
)->())?,Callback:((string)->())?}type DisplayMode__DARKLUA_TYPE_a4='Inline'|
'Overlay'type Options__DARKLUA_TYPE_a5={Title:string?,PaneTitle:string?,
PaneWidth:number?,Resizable:boolean?,MinWidth:number?,MaxWidth:number?,Resized:(
(number)->())?,Height:number?,DefaultOpen:boolean?,DisplayMode:
DisplayMode__DARKLUA_TYPE_a4?,Callback:((boolean)->())?}type
LayoutMode__DARKLUA_TYPE_a6='Stack'|'Wrap'type Options__DARKLUA_TYPE_a7<T=any> =
{Title:string?,Items:{T},Layout:LayoutMode__DARKLUA_TYPE_a6?,Gap:number?,Height:
number?,ItemHeight:number?,ItemWidth:number?,MeasureItem:((T,number,number)->
number)?,EmptyText:string?,ItemBuilder:(scope:Scope__DARKLUA_TYPE_E,item:T,index
:number)->GuiObject?}type Options__DARKLUA_TYPE_a8={Title:string,Content:string,
SubContent:string?,Tinted:boolean?,Duration:number?,Type:('Info'|'Success'|
'Warning'|'Error')?}type Position__DARKLUA_TYPE_a9='BottomRight'|'BottomLeft'|
'Bottom'|'TopRight'|'TopLeft'|'Top'type Stack__DARKLUA_TYPE_ba={frame:Frame,
place:(Position__DARKLUA_TYPE_a9)->(),from:UDim2,order:number}type
Severity__DARKLUA_TYPE_bb='Info'|'Success'|'Warning'|'Error'type
Options__DARKLUA_TYPE_bc={Title:string,Content:string,Type:
Severity__DARKLUA_TYPE_bb?,Closable:boolean?,Closed:(()->())?}type
Handle__DARKLUA_TYPE_bd={SetTitle:(unknown,string)->(),SetContent:(unknown,
string)->(),SetType:(unknown,Severity__DARKLUA_TYPE_bb)->(),Close:(unknown)->(),
Destroy:(unknown)->()}type CheckOptions__DARKLUA_TYPE_be={Title:string,Default:
boolean?,Callback:((boolean)->())?}type RadioOptions__DARKLUA_TYPE_bf={Title:
string,Values:{string},Default:string?,Callback:((string)->())?}type
ProgressState__DARKLUA_TYPE_bg='Normal'|'Error'|'Paused'type
ProgressOptions__DARKLUA_TYPE_bh={State:ProgressState__DARKLUA_TYPE_bg?,Title:
string,Icon:string?,Description:string?,Default:number?,Indeterminate:boolean?}
type RingOptions__DARKLUA_TYPE_bi={Title:string,Icon:string?,Description:string?
,Default:number?,Indeterminate:boolean?}type RatingOptions__DARKLUA_TYPE_bj={
Title:string,Icon:string?,Description:string?,Default:number?,Callback:((number
)->())?}type Options__DARKLUA_TYPE_bk={Title:string,Description:string?,Icon:
string?,Min:number,Max:number,Step:number?,Integer:boolean?,Default:number?,
Callback:((number)->())?}type Alignment__DARKLUA_TYPE_bl='Left'|'Center'|'Right'
type Options__DARKLUA_TYPE_bm={Title:string,Icon:string?,Description:string?,
RichText:boolean?,Alignment:Alignment__DARKLUA_TYPE_bl?}type
DividerOptions__DARKLUA_TYPE_bn={Title:string?,RichText:boolean?,Alignment:
Alignment__DARKLUA_TYPE_bl?}type Options__DARKLUA_TYPE_bo={Title:string,Label:
string?,Icon:string?,Description:string?,Style:('Standard'|'Accent')?,Callback:(
(anchor:TextButton)->())?}type Options__DARKLUA_TYPE_bp={Title:string,Icon:
string?,Description:string?,Min:number,Max:number,Default:number?,Rounding:
number?,Callback:((number)->())?,Switch:SwitchOptions__DARKLUA_TYPE_af?}type
TrackExtra__DARKLUA_TYPE_bq={inline:boolean?,trackHeight:number?,hideFill:
boolean?,gradient:((ColorSequence)->())?,active:(()->boolean)?}type
Options__DARKLUA_TYPE_br={Title:string,Icon:string?,Description:string?,Default:
string?,Placeholder:string?,Numeric:boolean?,Finished:boolean?,Callback:((string
)->())?}type PasswordOptions__DARKLUA_TYPE_bs={Title:string,Icon:string?,
Description:string?,Default:string?,Placeholder:string?,Finished:boolean?,
Callback:((string)->())?}type TextAreaOptions__DARKLUA_TYPE_bt={Title:string,
Description:string?,Default:string?,Placeholder:string?,MaxLength:number?,Height
:number?,Finished:boolean?,Callback:((string)->())?}type Kind__DARKLUA_TYPE_bu=
'Key'|'String'|'Number'|'Keyword'type Token__DARKLUA_TYPE_bv={first:number,last:
number,kind:Kind__DARKLUA_TYPE_bu}type Options__DARKLUA_TYPE_bw={Title:string,
Description:string?,Default:string?,Height:number?,Callback:((string)->())?}type
Key__DARKLUA_TYPE_bx=Enum.KeyCode|Enum.UserInputType type
Options__DARKLUA_TYPE_by={Title:string,Icon:string?,Description:string?,Default:
Key__DARKLUA_TYPE_bx?,Mode:('Toggle'|'Hold')?,Callback:((boolean)->())?,Changed:
((Key__DARKLUA_TYPE_bx?)->())?}type Options__DARKLUA_TYPE_bz={Title:string,Icon:
string?,Description:string?,Default:Color3?,ButtonText:string?,Confirm:boolean?,
Transparency:number?,Callback:((Color3,number)->())?}type
Handle__DARKLUA_TYPE_bA={GetValue:(self:Handle__DARKLUA_TYPE_bA)->(Color3,number
),SetValue:(self:Handle__DARKLUA_TYPE_bA,color:Color3,transparency:number?,
silent:boolean?)->(),Destroy:(self:Handle__DARKLUA_TYPE_bA)->()}type
PaletteOptions__DARKLUA_TYPE_bB={Title:string,Colors:{{Name:string,Color:Color3}
},ShowAccent:boolean?,ShowRecent:boolean?,Default:Color3?,Callback:((Color3)->()
)?}type PaletteHandle__DARKLUA_TYPE_bC={GetValue:(self:
PaletteHandle__DARKLUA_TYPE_bC)->Color3?,SetValue:(self:
PaletteHandle__DARKLUA_TYPE_bC,value:Color3?,silent:boolean?)->(),
SetRecentColors:(self:PaletteHandle__DARKLUA_TYPE_bC,colors:{Color3})->(),
Destroy:(self:PaletteHandle__DARKLUA_TYPE_bC)->()}type Options__DARKLUA_TYPE_bD=
{Title:string,Themes:{Name__DARKLUA_TYPE_e}?,Default:Name__DARKLUA_TYPE_e?,
Callback:((Name__DARKLUA_TYPE_e)->())?}type Handle__DARKLUA_TYPE_bE={GetValue:(
self:Handle__DARKLUA_TYPE_bE)->Name__DARKLUA_TYPE_e,SetValue:(self:
Handle__DARKLUA_TYPE_bE,name:Name__DARKLUA_TYPE_e,silent:boolean?)->(),Destroy:(
self:Handle__DARKLUA_TYPE_bE)->()}type TrailingBuilder__DARKLUA_TYPE_bF=(Frame,
Maid__DARKLUA_TYPE_s,((typeof(Theme.Dark))->())->())->()type
SettingsCardOptions__DARKLUA_TYPE_bG={Title:string,Icon:string?,Description:
string?,Trailing:TrailingBuilder__DARKLUA_TYPE_bF?,Action:string?,Clickable:
boolean?,ActionIcon:string?,Callback:(()->())?}type
SettingsCardHandle__DARKLUA_TYPE_bH={Content:Frame,Destroy:(self:
SettingsCardHandle__DARKLUA_TYPE_bH)->()}type Layout__DARKLUA_TYPE_bI='Cards'|
'Group'type Options__DARKLUA_TYPE_bJ={Title:string?,Description:string?,Layout:
Layout__DARKLUA_TYPE_bI?}type ExpanderOptions__DARKLUA_TYPE_bK={HeaderBuilder:((
Frame)->())?,Trailing:TrailingBuilder__DARKLUA_TYPE_bF?,Description:string?,
Title:string,Icon:string?,Default:boolean?,Callback:((boolean)->())?}type
HintOptions__DARKLUA_TYPE_bL={Tooltip:(string|(()->string))?,TooltipPlacement:(
'Top'|'Bottom'|'Left'|'Right')?,ContextFlyout:{MenuItem__DARKLUA_TYPE_M}?}type
ControlOptions__DARKLUA_TYPE_bM=HintOptions__DARKLUA_TYPE_bL&{Disabled:boolean?}
type VisibleHandle__DARKLUA_TYPE_bN={SetVisible:(self:any,visible:boolean)->(),
IsVisible:(self:any)->boolean}type RowHandle__DARKLUA_TYPE_bO=
VisibleHandle__DARKLUA_TYPE_bN&{SetEnabled:(self:any,enabled:boolean)->(),
IsEnabled:(self:any)->boolean}type SplitterHandle__DARKLUA_TYPE_bP=typeof(
splitter(nil::any,nil::any))type SettingsExpanderOptions__DARKLUA_TYPE_bQ=
ExpanderOptions__DARKLUA_TYPE_bK local __DARKLUA_BUNDLE_MODULES={cache={}::any}
do do local function __modImpl()local rgb=Color3.fromRGB local white,black=rgb(
255,255,255),rgb(0,0,0)local function over(bg:Color3,fg:Color3,alpha:number):
Color3 return bg:Lerp(fg,alpha/255)end local function pressedInk(fill:Color3,ink
:Color3):Color3 return over(fill,ink,if ink==black then 0x80 else 0xb3)end local
darkBase,lightBase=rgb(32,32,32),rgb(243,243,243)local darkLayer=over(darkBase,
rgb(58,58,58),0x4c)local lightLayer=over(lightBase,white,0x80)local darkCard=
over(darkLayer,white,0xd)local lightCard=over(lightLayer,white,0xb3)local
darkEdge,lightEdge=0x19,0xf local darkSyntax:Syntax__DARKLUA_TYPE_d=table.
freeze({Key=rgb(156,220,254),String=rgb(246,196,173),Number=rgb(181,206,168),
Keyword=rgb(150,208,255)})local lightSyntax:Syntax__DARKLUA_TYPE_d=table.freeze(
{Key=rgb(4,81,165),String=rgb(163,21,21),Number=rgb(8,110,72),Keyword=rgb(0,0,
255)})local dark:Palette__DARKLUA_TYPE_c={IsDark=true,IsContrast=false,
FocusStroke=white,LayerFillDefault=darkLayer,LayerFillAlt=darkBase,
CardFillDefault=darkCard,CardStroke=over(darkLayer,black,darkEdge),LayerStroke=
over(darkBase,black,darkEdge),FlyoutFillDefault=rgb(44,44,44),
FlyoutStrokeTransparency=1-0x33/255,DialogFill=over(darkBase,white,0xd),
DialogStroke=rgb(117,117,117),DialogStrokeTransparency=1-0x66/255,ControlSolid=
rgb(69,69,69),ControlAlt=over(darkCard,black,0x19),ControlAltHover=over(darkCard
,white,0xb),ControlAltPressed=over(darkCard,white,0x12),AccentTextHover=rgb(153,
235,255),ControlFillDefault=over(darkCard,white,0xf),ControlFillHover=over(
darkCard,white,0x15),ControlFillFocused=rgb(30,30,30),ControlFillPressed=over(
darkCard,white,0x8),ControlFillDisabled=over(darkCard,white,0xb),SubtleFillHover
=rgb(255,255,255),SubtleFillHoverTransparency=1-0xf/255,SubtleFillPressed=rgb(
255,255,255),SubtleFillPressedTransparency=1-0xa/255,StrokeDefault=over(darkCard
,white,0x12),StrokeStrong=over(darkCard,white,0x8b),StrokeStrongDisabled=over(
darkCard,white,0x28),SliderTrack=over(darkCard,white,0x8b),Divider=over(darkCard
,white,0x15),TextPrimary=rgb(255,255,255),TextSecondary=over(darkCard,white,0xc5
),TextTertiary=over(darkCard,white,0x87),TextDisabled=over(darkCard,white,0x5d),
AccentBase=rgb(0,120,212),TextOnAccent=rgb(0,0,0),TextOnAccentSecondary=
pressedInk(rgb(96,205,255):Lerp(darkCard,0.2),black),TextOnAccentDisabled=over(
darkCard,white,0x87),AccentFillDefault=rgb(96,205,255),AccentText=rgb(153,235,
255),AccentTextPressed=rgb(96,205,255),AccentFillHover=rgb(96,205,255):Lerp(
darkCard,0.1),AccentFillPressed=rgb(96,205,255):Lerp(darkCard,0.2),
AccentFillDisabled=over(darkCard,white,0x28),CloseHover=rgb(196,43,28),
ClosePressed=rgb(176,39,26),StatusInfoFill=rgb(46,46,46),StatusInfo=rgb(96,205,
255),StatusSuccessFill=rgb(57,61,27),StatusSuccess=rgb(108,203,95),
StatusWarningFill=rgb(67,53,25),StatusWarning=rgb(252,225,0),StatusErrorFill=
rgb(68,39,38),StatusError=rgb(255,153,164),Scrim=rgb(0,0,0),ScrimTransparency=1-
0x4d/255,Shadow=rgb(0,0,0),ShadowTransparency=0.8,Syntax=darkSyntax}local light:
Palette__DARKLUA_TYPE_c={IsDark=false,IsContrast=false,FocusStroke=rgb(27,27,27)
,LayerFillDefault=lightLayer,LayerFillAlt=lightBase,CardFillDefault=lightCard,
CardStroke=over(lightLayer,black,lightEdge),LayerStroke=over(lightBase,black,
lightEdge),FlyoutFillDefault=rgb(252,252,252),FlyoutStrokeTransparency=1-0xf/255
,DialogFill=white,DialogStroke=rgb(117,117,117),DialogStrokeTransparency=1-0x66/
255,ControlSolid=white,ControlAlt=over(lightCard,black,0x6),ControlAltHover=
over(lightCard,black,0xf),ControlAltPressed=over(lightCard,black,0x18),
AccentTextHover=rgb(0,39,103),ControlFillDefault=over(lightCard,white,0xb3),
ControlFillHover=over(lightCard,rgb(249,249,249),0x80),ControlFillFocused=rgb(
255,255,255),ControlFillPressed=over(lightCard,rgb(249,249,249),0x4d),
ControlFillDisabled=over(lightCard,rgb(249,249,249),0x4d),SubtleFillHover=rgb(0,
0,0),SubtleFillHoverTransparency=1-0x9/255,SubtleFillPressed=rgb(0,0,0),
SubtleFillPressedTransparency=1-0x6/255,StrokeDefault=over(lightCard,black,0xf),
StrokeStrong=over(lightCard,black,0x72),StrokeStrongDisabled=over(lightCard,
black,0x37),SliderTrack=over(lightCard,black,0x72),Divider=over(lightCard,black,
0xf),TextPrimary=rgb(27,27,27),TextSecondary=over(lightCard,black,0x9e),
TextTertiary=over(lightCard,black,0x72),TextDisabled=over(lightCard,black,0x5c),
AccentBase=rgb(0,120,212),TextOnAccent=rgb(255,255,255),TextOnAccentSecondary=
pressedInk(rgb(42,119,193),white),TextOnAccentDisabled=white,AccentFillDefault=
rgb(0,95,184),AccentText=rgb(0,62,146),AccentTextPressed=rgb(0,95,184),
AccentFillHover=rgb(25,110,191),AccentFillPressed=rgb(42,119,193),
AccentFillDisabled=over(lightCard,black,0x37),CloseHover=rgb(196,43,28),
ClosePressed=rgb(176,39,26),StatusInfoFill=rgb(247,247,247),StatusInfo=rgb(0,95,
184),StatusSuccessFill=rgb(223,246,221),StatusSuccess=rgb(15,123,15),
StatusWarningFill=rgb(255,244,206),StatusWarning=rgb(157,93,0),StatusErrorFill=
rgb(253,231,233),StatusError=rgb(196,43,28),Scrim=rgb(0,0,0),ScrimTransparency=1
-0x4d/255,Shadow=rgb(0,0,0),ShadowTransparency=0.91,Syntax=lightSyntax}local
builderSans='rbxasset://fonts/families/BuilderSans.json'local function face(
family:string,weight:Enum.FontWeight):Font return Font.new(family,weight,Enum.
FontStyle.Normal)end local function typography(family:string,scale:number)return
{Body=Enum.Font.BuilderSans,Heading=Enum.Font.BuilderSansBold,BodyFace=face(
family,Enum.FontWeight.Regular),MediumFace=face(family,Enum.FontWeight.Medium),
SemiBoldFace=face(family,Enum.FontWeight.SemiBold),CaptionSize=math.round(14*
scale),BodySize=math.round(16*scale),SectionSize=math.round(16*scale),
HeadingSize=math.round(23*scale),TitleSize=math.round(32*scale),Custom=family~=
builderSans}end local current={__index=typography(builderSans,1)}local typeRamp:
typeof(typography('',1))=table.freeze(setmetatable({},current))::any local
function linearize(c:number):number return if c<=0.04045 then c/12.92 else((c+
0.055)/1.055)^2.4 end local function luminance(c:Color3):number return 0.2126*
linearize(c.R)+0.7152*linearize(c.G)+0.0722*linearize(c.B)end local function
shade(source:Color3,target:number):Color3 local lo=math.min(source.R,source.G,
source.B)local hi=math.max(source.R,source.G,source.B)local mid=(lo+hi)*0.5
local range=2*math.min(mid,1-mid)local function channel(v:number)return if range
>0 then 0.5+(v-mid)/range else 0.5 end local pivot=Color3.new(channel(source.R),
channel(source.G),channel(source.B))local low,high=Color3.new(),Color3.new(1,1,1
)if luminance(pivot)<target then low=pivot else high=pivot end for _=1,12 do
local candidate=low:Lerp(high,0.5)if luminance(candidate)<target then low=
candidate else high=candidate end end return low:Lerp(high,0.5)end local
function toHSL(c:Color3):(number,number,number)local mx,mn=math.max(c.R,c.G,c.B)
,math.min(c.R,c.G,c.B)local l=(mx+mn)*0.5 local d=mx-mn if d==0 then return 0,0,
l end local s=if l>0.5 then d/(2-mx-mn)else d/(mx+mn)local h=if mx==c.R then((c.
G-c.B)/d)%6 elseif mx==c.G then(c.B-c.R)/d+2 else(c.R-c.G)/d+4 return h/6,s,l
end local function fromHSL(h:number,s:number,l:number):Color3 if s==0 then
return Color3.new(l,l,l)end local q=if l<0.5 then l*(1+s)else l+s-l*s local p=2*
l-q local function channel(t:number):number t%=1 if t<1/6 then return p+(q-p)*6*
t elseif t<1/2 then return q elseif t<2/3 then return p+(q-p)*(2/3-t)*6 end
return p end return Color3.new(channel(h+1/3),channel(h),channel(h-1/3))end
local function contrastRatio(a:Color3,b:Color3):number local x,y=luminance(a),
luminance(b)return(math.max(x,y)+0.05)/(math.min(x,y)+0.05)end local function
accentState(fill:Color3,surface:Color3,amount:number,ink:Color3)local result=
fill:Lerp(surface,amount)local function readable(color:Color3)return if ink==
black then luminance(color)>=0.175 else luminance(color)<=0.183 end if readable(
result)then return result end local low,high=0,amount for _=1,10 do local mid=(
low+high)/2 if readable(fill:Lerp(surface,mid))then low=mid else high=mid end
end return fill:Lerp(surface,low)end local function buttonFill(p:
FrozenPalette__DARKLUA_TYPE_f,surface:Color3,highlighted:boolean,hover:boolean,
down:boolean):Color3 if p.IsContrast then if highlighted then return if down
then p.AccentFillPressed elseif hover then p.AccentFillHover else p.
AccentFillDefault end return if down then p.ControlFillPressed elseif hover then
p.ControlFillHover else p.ControlFillDefault end if highlighted then if not down
and not hover then return p.AccentFillDefault end return accentState(p.
AccentFillDefault,surface,if down then 0.2 else 0.1,p.TextOnAccent)end if p.
IsDark then return over(surface,white,if down then 0x8 elseif hover then 0x15
else 0xf)end if not hover and not down then return over(surface,white,0xb3)end
return over(surface,rgb(249,249,249),if down then 0x4d else 0x80)end local
function snapshotAccent(value:Accent__DARKLUA_TYPE_b?):
FrozenAccent__DARKLUA_TYPE_g?if type(value)~='table'then return value end local
ramp=table.clone(value)for _,key in{'AccentDark3','AccentDark2','AccentDark1',
'Accent','AccentLight1','AccentLight2','AccentLight3'}do assert(typeof((ramp::
any)[key])=='Color3','Expected Color3 for '..key)end return table.freeze(ramp)
end local disabledPalettes:{[FrozenPalette__DARKLUA_TYPE_f]:
FrozenPalette__DARKLUA_TYPE_f}=setmetatable({},{__mode='k'})::any local function
disabled(p:FrozenPalette__DARKLUA_TYPE_f):FrozenPalette__DARKLUA_TYPE_f local
existing=disabledPalettes[p]if existing then return existing end local copy=
table.clone(p)::any local brushes:{[string]:string}={TextPrimary='TextDisabled',
TextSecondary='TextDisabled',TextTertiary='TextDisabled',AccentText=
'TextDisabled',AccentTextHover='TextDisabled',AccentTextPressed='TextDisabled',
TextOnAccent='TextOnAccentDisabled',TextOnAccentSecondary='TextOnAccentDisabled'
,AccentFillDefault='AccentFillDisabled',AccentFillHover='AccentFillDisabled',
AccentFillPressed='AccentFillDisabled',ControlFillDefault='ControlFillDisabled',
ControlFillHover='ControlFillDisabled',ControlFillFocused='ControlFillDisabled',
ControlFillPressed='ControlFillDisabled',ControlAlt='CardFillDefault',
ControlAltHover='CardFillDefault',ControlAltPressed='CardFillDefault',
StrokeStrong='StrokeStrongDisabled',SliderTrack='StrokeStrongDisabled'}for
target,source in brushes do copy[target]=(p::any)[source]end local result=table.
freeze(copy)::FrozenPalette__DARKLUA_TYPE_f disabledPalettes[p]=result return
result end local function accentInk(fill:Color3):Color3 return if contrastRatio(
fill,white)>=4.5 then white else black end local function ensureInkContrast(
color:Color3):Color3 local ink=accentInk(color)if contrastRatio(color,ink)>=4.5
then return color end return shade(color,if ink==black then 0.19 else 0.17)end
local function legible(color:Color3,over:{Color3}):Color3 local minL,maxL=0,1
for _,bg in over do local bl=luminance(bg)if bl>0.5 then maxL=math.min(maxL,(bl+
0.05)/4.5-0.05)else minL=math.max(minL,4.5*(bl+0.05)-0.05)end end local cl=
luminance(color)if cl<minL then return shade(color,minL+0.002)elseif cl>maxL
then return shade(color,maxL-0.002)end return color end local function
ensureSurfaceContrast(color:Color3,base:FrozenPalette__DARKLUA_TYPE_f|
Palette__DARKLUA_TYPE_c):Color3 return legible(color,{base.CardFillDefault,base.
LayerFillDefault,base.FlyoutFillDefault,base.LayerFillAlt})end local function
backgrounds(p:any,tint:number):{Color3}local list={}for _,key in{'LayerFillAlt',
'LayerFillDefault','CardFillDefault','FlyoutFillDefault','DialogFill',
'ControlFillDefault','ControlFillHover','ControlFillFocused'}do local surface:
Color3=p[key]table.insert(list,surface:Lerp(p.AccentFillDefault,tint))end return
list end local function readable(p:any)local over=backgrounds(p,0)for _,key in{
'AccentText','AccentTextHover','AccentTextPressed','StatusSuccess',
'StatusWarning','StatusError'}do p[key]=legible(p[key],over)end local syntax={}
for key,color in p.Syntax do syntax[key]=legible(color,over)end p.Syntax=table.
freeze(syntax)end local function fillAccent(p:Palette__DARKLUA_TYPE_c,fill:
Color3)p.TextOnAccent=accentInk(fill)p.AccentFillDefault=fill p.AccentFillHover=
accentState(fill,p.CardFillDefault,0.1,p.TextOnAccent)p.AccentFillPressed=
accentState(fill,p.CardFillDefault,0.2,p.TextOnAccent)p.TextOnAccentSecondary=
pressedInk(p.AccentFillPressed,p.TextOnAccent)p.StatusInfo=fill end local
function withAccent(base:FrozenPalette__DARKLUA_TYPE_f,accent:
FrozenAccent__DARKLUA_TYPE_g):FrozenPalette__DARKLUA_TYPE_f if base.IsContrast
then return base end local copy=table.clone(base)::Palette__DARKLUA_TYPE_c local
darkMode=base.IsDark local fill:Color3 if type(accent)=='table'then fill=if
darkMode then accent.AccentLight2 else accent.AccentDark1 copy.AccentText=if
darkMode then accent.AccentLight3 else accent.AccentDark2 copy.AccentTextHover=
if darkMode then accent.AccentLight3 else accent.AccentDark3 copy.
AccentTextPressed=fill else local h,s,l=toHSL(accent)fill=ensureInkContrast(
fromHSL(h,s,math.clamp(if darkMode then l+(1-l)*0.4 else l*0.88,0,1)))copy.
AccentText=ensureSurfaceContrast(fromHSL(h,s,math.clamp(if darkMode then l+(1-l)
*0.65 else l*0.64,0,1)),base)copy.AccentTextHover=if darkMode then copy.
AccentText else ensureSurfaceContrast(fromHSL(h,s,math.clamp(l*0.39,0,1)),base)
copy.AccentTextPressed=ensureSurfaceContrast(fill,base)end copy.AccentBase=if
type(accent)=='table'then accent.Accent else accent fillAccent(copy,fill)return
table.freeze(copy)end local surfaces={'LayerFillDefault','LayerFillAlt',
'CardFillDefault','CardStroke','LayerStroke','FlyoutFillDefault','DialogFill',
'ControlFillDefault','ControlSolid','ControlAlt','ControlAltHover',
'ControlAltPressed','ControlFillHover','ControlFillFocused','ControlFillPressed'
,'ControlFillDisabled','AccentFillDisabled','StrokeDefault','Divider',
'StatusInfoFill'}local function withMaterial(base:FrozenPalette__DARKLUA_TYPE_f,
accent:FrozenAccent__DARKLUA_TYPE_g?,amount:number):
FrozenPalette__DARKLUA_TYPE_f local plain=if accent then withAccent(base,accent)
else base if amount<=0 or base.IsContrast then return plain end while
contrastRatio(base.TextSecondary,base.LayerFillAlt:Lerp(plain.AccentFillDefault,
amount))<4.5 do amount*=0.8 end local copy=table.clone(base)::any for _,key in
surfaces do copy[key]=(base::any)[key]:Lerp(plain.AccentFillDefault,amount)end
if base~=dark and base~=light then readable(copy)end local tinted=table.freeze(
copy)::FrozenPalette__DARKLUA_TYPE_f return if accent then withAccent(tinted,
accent)else tinted end local function contrast(c:SystemColors__DARKLUA_TYPE_h):
FrozenPalette__DARKLUA_TYPE_f local bg,ink,muted,selected=c.Window,c.WindowText,
c.GrayText,c.Highlight local hover,pressed=bg:Lerp(ink,0.035),bg:Lerp(ink,0.065)
local p:Palette__DARKLUA_TYPE_c={IsDark=luminance(bg)<0.5,IsContrast=true,
FocusStroke=ink,LayerFillDefault=bg,LayerFillAlt=bg,CardFillDefault=bg,
CardStroke=ink,LayerStroke=muted,FlyoutFillDefault=bg,FlyoutStrokeTransparency=0
,DialogFill=bg,DialogStroke=ink,DialogStrokeTransparency=0,ControlFillDefault=bg
,ControlSolid=bg,ControlAlt=bg,ControlAltHover=hover,ControlAltPressed=pressed,
ControlFillHover=hover,ControlFillFocused=bg,ControlFillPressed=pressed,
ControlFillDisabled=bg,SubtleFillHover=pressed,SubtleFillHoverTransparency=0.1,
SubtleFillPressed=hover,SubtleFillPressedTransparency=0.1,StrokeDefault=c.
ButtonText,StrokeStrong=c.ButtonText,StrokeStrongDisabled=muted,SliderTrack=
muted,Divider=ink,TextPrimary=ink,TextSecondary=ink,TextTertiary=ink,
TextDisabled=muted,TextOnAccent=c.HighlightText,TextOnAccentSecondary=c.
HighlightText,TextOnAccentDisabled=muted,AccentBase=selected,AccentFillDefault=
selected,AccentText=c.Hotlight,AccentTextHover=selected,AccentTextPressed=
selected,AccentFillHover=selected:Lerp(ink,0.18),AccentFillPressed=selected:
Lerp(ink,0.32),AccentFillDisabled=bg,CloseHover=selected,ClosePressed=selected:
Lerp(ink,0.32),StatusInfo=ink,StatusInfoFill=bg,StatusSuccess=ink,
StatusSuccessFill=bg,StatusWarning=ink,StatusWarningFill=bg,StatusError=ink,
StatusErrorFill=bg,Scrim=black,ScrimTransparency=0.45,Shadow=black,
ShadowTransparency=1,Syntax=table.freeze({Key=c.Hotlight,String=ink,Number=
selected,Keyword=selected})}return table.freeze(p)end local function colored(
seed:Seed__DARKLUA_TYPE_i):FrozenPalette__DARKLUA_TYPE_f local source=if seed.
Light then light else dark local ramp:{{at:number,color:Color3}}=if seed.Light
then{{at=0,color=seed.Text:Lerp(black,0.4)},{at=light.TextPrimary.R,color=seed.
Text},{at=lightBase.R,color=seed.Base},{at=lightLayer.R,color=seed.Layer},{at=
lightCard.R,color=seed.Card},{at=1,color=seed.Card:Lerp(white,0.5)}}else{{at=0,
color=black},{at=darkBase.R,color=seed.Base},{at=darkLayer.R,color=seed.Layer},{
at=darkCard.R,color=seed.Card},{at=1,color=seed.Text}}local function neutral(
level:number):Color3 for i=2,#ramp do local low,high=ramp[i-1],ramp[i]if level<=
high.at then return low.color:Lerp(high.color,(level-low.at)/(high.at-low.at))
end end return ramp[#ramp].color end local p=table.clone(source)::any for key,
value in source::any do if typeof(value)=='Color3'and value.R==value.G and value
.G==value.B then p[key]=neutral(value.R)end end p.AccentBase=seed.Accent
fillAccent(p,ensureInkContrast(seed.Accent))p.AccentText=seed.Accent p.
AccentTextHover=seed.Accent:Lerp(seed.Text,0.35)p.AccentTextPressed=p.
AccentFillDefault for _,key in{'Success','Warning','Error'}do local color=(seed
::any)[key]p['Status'..key]=color p['Status'..key..'Fill']=seed.Layer:Lerp(color
,if seed.Light then 0.14 else 0.18)end p.Syntax={Key=seed.Key,String=seed.String
,Number=seed.Number,Keyword=seed.Keyword}readable(p)p.TextSecondary=legible(
legible(p.TextSecondary,backgrounds(p,0)),backgrounds(p,0.12))return table.
freeze(p::Palette__DARKLUA_TYPE_c)end local hex=Color3.fromHex local seeds:{
Seed__DARKLUA_TYPE_i}={{Name='Dracula',Base=hex('21222C'),Layer=hex('282A36'),
Card=hex('343746'),Text=hex('F8F8F2'),Accent=hex('BD93F9'),Success=hex('50FA7B')
,Warning=hex('FFB86C'),Error=hex('FF5555'),Key=hex('8BE9FD'),String=hex('F1FA8C'
),Number=hex('BD93F9'),Keyword=hex('BD93F9')},{Name='Nord',Base=hex('2E3440'),
Layer=hex('353C4A'),Card=hex('3B4252'),Text=hex('ECEFF4'),Accent=hex('88C0D0'),
Success=hex('A3BE8C'),Warning=hex('EBCB8B'),Error=hex('BF616A'),Key=hex('8FBCBB'
),String=hex('A3BE8C'),Number=hex('B48EAD'),Keyword=hex('81A1C1')},{Name=
'Gruvbox Dark',Base=hex('1D2021'),Layer=hex('282828'),Card=hex('32302F'),Text=
hex('EBDBB2'),Accent=hex('FE8019'),Success=hex('B8BB26'),Warning=hex('FABD2F'),
Error=hex('FB4934'),Key=hex('B8BB26'),String=hex('EBDBB2'),Number=hex('D3869B'),
Keyword=hex('D3869B')},{Name='Catppuccin Mocha',Base=hex('181825'),Layer=hex(
'1E1E2E'),Card=hex('2A2B3C'),Text=hex('CDD6F4'),Accent=hex('CBA6F7'),Success=
hex('A6E3A1'),Warning=hex('F9E2AF'),Error=hex('F38BA8'),Key=hex('89B4FA'),String
=hex('A6E3A1'),Number=hex('FAB387'),Keyword=hex('FAB387')},{Name='Tokyo Night',
Base=hex('16161E'),Layer=hex('1A1B26'),Card=hex('24283B'),Text=hex('C0CAF5'),
Accent=hex('7AA2F7'),Success=hex('9ECE6A'),Warning=hex('E0AF68'),Error=hex(
'F7768E'),Key=hex('7AA2F7'),String=hex('9ECE6A'),Number=hex('FF9E64'),Keyword=
hex('FF9E64')},{Name='One Dark',Base=hex('21252B'),Layer=hex('282C34'),Card=hex(
'2F343E'),Text=hex('D7DAE0'),Accent=hex('61AFEF'),Success=hex('98C379'),Warning=
hex('E5C07B'),Error=hex('E06C75'),Key=hex('E06C75'),String=hex('98C379'),Number=
hex('D19A66'),Keyword=hex('56B6C2')},{Name='Monokai',Base=hex('1E1F1C'),Layer=
hex('272822'),Card=hex('34352D'),Text=hex('F8F8F2'),Accent=hex('A6E22E'),Success
=hex('A6E22E'),Warning=hex('E6DB74'),Error=hex('F92672'),Key=hex('CFCFC2'),
String=hex('E6DB74'),Number=hex('AE81FF'),Keyword=hex('AE81FF')},{Name=
'GitHub Dark',Base=hex('010409'),Layer=hex('0D1117'),Card=hex('151B23'),Text=
hex('F0F6FC'),Accent=hex('1F6FEB'),Success=hex('3FB950'),Warning=hex('D29922'),
Error=hex('F85149'),Key=hex('7EE787'),String=hex('A5D6FF'),Number=hex('79C0FF'),
Keyword=hex('79C0FF')},{Name='Ros\u{e9} Pine',Base=hex('191724'),Layer=hex(
'1F1D2E'),Card=hex('26233A'),Text=hex('E0DEF4'),Accent=hex('EBBCBA'),Success=
hex('9CCFD8'),Warning=hex('F6C177'),Error=hex('EB6F92'),Key=hex('9CCFD8'),String
=hex('F6C177'),Number=hex('EBBCBA'),Keyword=hex('EBBCBA')},{Name=
'Solarized Dark',Base=hex('00212B'),Layer=hex('002B36'),Card=hex('073642'),Text=
hex('EEE8D5'),Accent=hex('2AA198'),Success=hex('859900'),Warning=hex('B58900'),
Error=hex('DC322F'),Key=hex('268BD2'),String=hex('2AA198'),Number=hex('D33682'),
Keyword=hex('B58900')},{Name='Solarized Light',Light=true,Base=hex('EEE8D5'),
Layer=hex('F8F1DD'),Card=hex('FDF6E3'),Text=hex('073642'),Accent=hex('268BD2'),
Success=hex('859900'),Warning=hex('B58900'),Error=hex('DC322F'),Key=hex('268BD2'
),String=hex('2AA198'),Number=hex('D33682'),Keyword=hex('B58900')},{Name=
'Halloween',Base=hex('120D18'),Layer=hex('1A1322'),Card=hex('261B31'),Text=hex(
'F7EBDD'),Accent=hex('FF7518'),Success=hex('8BC34A'),Warning=hex('FFC107'),Error
=hex('FF4D4D'),Key=hex('FFA94D'),String=hex('B5E48C'),Number=hex('C77DFF'),
Keyword=hex('FF7518')},{Name='Winter',Light=true,Base=hex('DCE8F2'),Layer=hex(
'EDF4FA'),Card=hex('FAFDFF'),Text=hex('16324A'),Accent=hex('2B7BBB'),Success=
hex('2E7D5B'),Warning=hex('9A6700'),Error=hex('B3344A'),Key=hex('1F5F99'),String
=hex('2E7D5B'),Number=hex('7A4FB5'),Keyword=hex('B3344A')},{Name='Windows XP',
Light=true,Base=hex('ECE9D8'),Layer=hex('F5F3E9'),Card=hex('FFFFFF'),Text=hex(
'000000'),Accent=hex('0054E3'),Success=hex('3C8A2E'),Warning=hex('B36B00'),Error
=hex('C42B1C'),Key=hex('0054E3'),String=hex('A31515'),Number=hex('098658'),
Keyword=hex('0000FF')},{Name='Windows Vista',Base=hex('0B151C'),Layer=hex(
'10212B'),Card=hex('1A2F3B'),Text=hex('EAF6FB'),Accent=hex('4FC3E8'),Success=
hex('9AD945'),Warning=hex('FFD166'),Error=hex('FF7B72'),Key=hex('8FDCF5'),String
=hex('B9E67A'),Number=hex('F6C177'),Keyword=hex('4FC3E8')}}local palettes:{[
string]:FrozenPalette__DARKLUA_TYPE_f}={Dark=table.freeze(dark),Light=table.
freeze(light),Aquatic=contrast({Window=rgb(32,32,32),WindowText=white,Hotlight=
rgb(117,233,252),GrayText=rgb(166,166,166),Highlight=rgb(142,227,240),
HighlightText=rgb(38,59,80),ButtonText=white}),Desert=contrast({Window=rgb(255,
250,239),WindowText=rgb(61,61,61),Hotlight=rgb(28,94,117),GrayText=rgb(103,103,
103),Highlight=rgb(144,57,9),HighlightText=rgb(255,245,227),ButtonText=rgb(32,32
,32)}),Dusk=contrast({Window=rgb(45,50,54),WindowText=white,Hotlight=rgb(112,235
,222),GrayText=rgb(166,166,166),Highlight=rgb(161,191,222),HighlightText=rgb(33,
45,59),ButtonText=rgb(182,246,240)}),['Night sky']=contrast({Window=black,
WindowText=white,Hotlight=rgb(128,128,255),GrayText=rgb(166,166,166),Highlight=
rgb(214,180,253),HighlightText=rgb(43,43,43),ButtonText=rgb(255,238,50)})}local
names:{Name__DARKLUA_TYPE_e}={'Light','Dark','Aquatic','Desert','Dusk',
'Night sky'}for _,seed in seeds do palettes[seed.Name]=colored(seed)table.
insert(names,seed.Name)end return table.freeze({Dark=palettes.Dark,Light=
palettes.Light,Names=table.freeze(names),Palettes=table.freeze(palettes),
contrastRatio=contrastRatio,withAccent=withAccent,withMaterial=withMaterial,
snapshotAccent=snapshotAccent,luminance=luminance,accentInk=accentInk,buttonFill
=buttonFill,disabled=disabled,Radius=table.freeze({Control=4,Surface=8}),
StrokeWidth=1,ControlHeight=32,Space=table.freeze({Small=4,Related=8,Control=12,
Section=16,Page=24}),Row=table.freeze({Card=68,Item=52}),Typography=typeRamp,
setTypeface=function(family:string?,scale:number?)current.__index=typography(
family or builderSans,scale or 1)end,Motion=table.freeze({Enter=function(
progress:number):number local t=math.clamp(progress,0,1)^(1/3)return t*t*(3-2*t)
end,Press=0.083,Hover=0.083,Control=0.167,Slide=0.25,Style=Enum.EasingStyle.
Cubic,Direction=Enum.EasingDirection.Out})})end function
__DARKLUA_BUNDLE_MODULES.a():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.a if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a=v end
return v.c end end do local function __modImpl()local HttpService=game:
GetService('HttpService')local function encodeValue(primary:any,secondary:any):
any local kind=typeof(primary)if kind=='Color3'then return{__type='Color3',hex=
primary:ToHex(),transparency=if type(secondary)=='number'then secondary else nil
}elseif kind=='EnumItem'then local item:EnumItem=primary return{__type='Enum',
enum=(tostring(item.EnumType):gsub('^Enum%.','')),name=item.Name}elseif type(
primary)=='number'and type(secondary)=='number'then return{__type='Range',low=
primary,high=secondary}elseif type(primary)=='table'then return table.clone(
primary)end return primary end local function decodeValue(raw:any):(boolean,any,
any)if type(raw)=='table'then local tag=raw.__type if tag=='Color3'and type(raw.
hex)=='string'then local ok,color=pcall(Color3.fromHex,raw.hex)if ok then return
true,color,raw.transparency end return false,nil,nil elseif tag=='Enum'and type(
raw.enum)=='string'and type(raw.name)=='string'then local enumOk,enumType=pcall(
function()return(Enum::any)[raw.enum]end)if enumOk and enumType then local
itemOk,item=pcall(function()return enumType[raw.name]end)if itemOk and item~=nil
then return true,item,nil end end return false,nil,nil elseif tag=='Range'and
type(raw.low)=='number'and type(raw.high)=='number'then return true,raw.low,raw.
high end return true,table.clone(raw),nil end return true,raw,nil end local
function new(options:Options__DARKLUA_TYPE_l?):Config__DARKLUA_TYPE_m local cfg:
Options__DARKLUA_TYPE_l=options or{}local prefix=cfg.Prefix or'VitraConfig:'
local prefixLen=#prefix local storage=cfg.Storage local registry:{[string]:
ControlBinding__DARKLUA_TYPE_k}={}local ignored:{[string]:boolean}={}local
memory:{[string]:string}={}local function keyFor(name:string?):string return
prefix..(name or'default')end local self:Config__DARKLUA_TYPE_m self={Register=
function(_self:Config__DARKLUA_TYPE_m,id:string,control:
ControlBinding__DARKLUA_TYPE_k)assert(id:find('%S'),'Config id must be nonempty'
)registry[id]=control end,Unregister=function(_self:Config__DARKLUA_TYPE_m,id:
string)registry[id]=nil ignored[id]=nil end,Ignore=function(_self:
Config__DARKLUA_TYPE_m,id:string,state:boolean?)ignored[id]=state~=false end,
IsIgnored=function(_self:Config__DARKLUA_TYPE_m,id:string):boolean return
ignored[id]==true end,Snapshot=function(_self:Config__DARKLUA_TYPE_m):{[string]:
any}local out:{[string]:any}={}for id,control in registry do if not ignored[id]
then out[id]=encodeValue(control:GetValue())end end return out end,Apply=
function(_self:Config__DARKLUA_TYPE_m,data:{[string]:any})if type(data)~='table'
then return end for id,control in registry do local raw=data[id]if not ignored[
id]and raw~=nil then local ok,first,second=decodeValue(raw)if ok then if second
~=nil then pcall(control.SetValue,control,first,second)else pcall(control.
SetValue,control,first)end end end end end,Serialize=function(_self:
Config__DARKLUA_TYPE_m):string return HttpService:JSONEncode(self:Snapshot())end
,Deserialize=function(_self:Config__DARKLUA_TYPE_m,json:string):(boolean,string?
)local ok,decoded=pcall(HttpService.JSONDecode,HttpService,json)if not ok or
type(decoded)~='table'then return false,if ok then'Expected JSON object'else
tostring(decoded)end _self:Apply(decoded)return true,nil end,Save=function(_self
:Config__DARKLUA_TYPE_m,name:string?):(boolean,string?)local key=keyFor(name)
local json=self:Serialize()if storage then local ok,err=pcall(storage.Write,key,
json)return ok,if ok then nil else tostring(err)end memory[key]=json return true
,nil end,Load=function(_self:Config__DARKLUA_TYPE_m,name:string?):(boolean,
string?)local key=keyFor(name)local raw:string?=nil if storage then local ok,
value=pcall(storage.Read,key)if not ok then return false,tostring(value)end raw=
value else raw=memory[key]end if type(raw)~='string'then return false,
'Config not found'end return _self:Deserialize(raw)end,Delete=function(_self:
Config__DARKLUA_TYPE_m,name:string?):(boolean,string?)local key=keyFor(name)if
storage and storage.Delete then local ok,err=pcall(storage.Delete,key)return ok,
if ok then nil else tostring(err)end memory[key]=nil return true,nil end,List=
function(_self:Config__DARKLUA_TYPE_m):{string}if storage and storage.List then
local ok,list=pcall(storage.List)if ok and type(list)=='table'then return list
end return{}end local names:{string}={}for key in memory do if key:sub(1,
prefixLen)==prefix then table.insert(names,key:sub(prefixLen+1))end end table.
sort(names)return names end}return self end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.b():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.b if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.b=v end return v.c end end do local function
__modImpl()local HttpService=game:GetService('HttpService')local TextService=
game:GetService('TextService')local function findHost():any return{isfile=isfile
,isfolder=isfolder,makefolder=makefolder,readfile=readfile,writefile=writefile,
getcustomasset=getcustomasset,request=request}end local function isFont(data:
string):boolean local tag=data:sub(1,4)return tag=='\0\1\0\0'or tag=='OTTO'or
tag=='true'end local BUILDER_X_HEIGHT=0.524/1.26 local function naturalScale(
data:string):number local function int(format:string,at:number):number return(
string.unpack(format,data,at+1))end local tables={}for i=0,int('>I2',4)-1 do
local record=12+16*i tables[data:sub(record+1,record+4)]=int('>I4',record+8)end
local hhea,os2=tables['hhea'],tables['OS/2']if not hhea or not os2 or int('>I2',
os2)<2 then return 1 end local line=int('>i2',hhea+4)-int('>i2',hhea+6)+int(
'>i2',hhea+8)local xHeight=int('>i2',os2+86)if line<=0 or xHeight<=0 then return
1 end return math.clamp(BUILDER_X_HEIGHT*line/xHeight,0.8,1.2)end local function
build(options:Options__DARKLUA_TYPE_q):Typeface__DARKLUA_TYPE_n local host=
options.Host or findHost()for _,name in{'isfile','isfolder','makefolder',
'readfile','writefile','getcustomasset'}do if type(host[name])~='function'then
error(`Custom fonts need {name}, which this environment does not have`,0)end end
assert(#options.Faces>0,'A font needs at least one face')local name=options.Name
:gsub('[^%w _-]','')assert(name:find('%w'),'A font needs a name')local folder=
options.Folder or'Vitra/Fonts'local path=''for part in folder:gmatch('[^/\\]+')
do path..=(if path==''then''else'/')..part if not host.isfolder(path)then host.
makefolder(path)end end local faces={}local scale,nearest=1,math.huge for _,face
in options.Faces do local weight=(face.Weight or Enum.FontWeight.Regular).Value
local style=if face.Style==Enum.FontStyle.Italic then'italic'else'normal'local
file=face.File local data:string if file then if not host.isfile(file)then
error(`{file} is not in the workspace folder`,0)end data=host.readfile(file)else
local url=assert(face.Url,'A font face needs a File or a Url')local extension=if
url:lower():find('%.otf')then'otf'else'ttf'file=`{path}/{name}-{weight}{if style
=='italic'then'i'else''}.{extension}`data=if host.isfile(file)then host.
readfile(file)else''if not isFont(data)then if not host.request then error(
[[Downloading a font needs request, which this environment does not have]],0)end
local response=host.request({Url=url,Method='GET'})if response.StatusCode~=200
then error(`{url} answered with status {response.StatusCode}`,0)end data=
response.Body if isFont(data)then host.writefile(file,data)end end end if not
isFont(data)then error(`{file} is not a TrueType or OpenType font`,0)end if math
.abs(weight-400)<nearest then nearest=math.abs(weight-400)local ok,value=pcall(
naturalScale,data)scale=if ok then value else 1 end table.insert(faces,{name=`{
weight} {style}`,weight=weight,style=style,assetId=host.getcustomasset(file)})
end local family=`{path}/{name}.json`host.writefile(family,HttpService:
JSONEncode({name=name,faces=faces}))return{Family=host.getcustomasset(family),
Scale=options.Scale or scale}end local function preload(font:
Typeface__DARKLUA_TYPE_n):(boolean,string?)for _,weight in{Enum.FontWeight.
Regular,Enum.FontWeight.Medium,Enum.FontWeight.SemiBold}do local params=Instance
.new('GetTextBoundsParams')params.Text='Vitra'params.Size=16 params.Width=1000
local ok,problem=pcall(function()params.Font=Font.new(font.Family,weight)
TextService:GetTextBoundsAsync(params)end)params:Destroy()if not ok then return
false,`Roblox could not load {font.Family}: {problem}`end end return true,nil
end local source=
[[https://raw.githubusercontent.com/Adi0nt/Vitra/main/assets/fonts/]]local
selawik:Options__DARKLUA_TYPE_q={Name='Selawik',Faces={{Weight=Enum.FontWeight.
Regular,Url=source..'selawk.ttf'},{Weight=Enum.FontWeight.SemiBold,Url=source..
'selawksb.ttf'}}}return table.freeze({Selawik=selawik,preload=preload,load=
function(options:Options__DARKLUA_TYPE_q):(Typeface__DARKLUA_TYPE_n?,string?)
local ok,result=pcall(build,options)if ok then return result,nil end return nil,
tostring(result)end})end function __DARKLUA_BUNDLE_MODULES.c():typeof(__modImpl(
))local v=__DARKLUA_BUNDLE_MODULES.cache.c if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.c=v end return v.c end end do local function
__modImpl()local function clean(item:Task__DARKLUA_TYPE_r)if typeof(item)==
'RBXScriptConnection'then item:Disconnect()elseif typeof(item)=='Instance'then
item:Destroy()else item()end end local function dispose(item:
Task__DARKLUA_TYPE_r)local ok,err=pcall(clean,item)if not ok then warn(
'Vitra cleanup failed',err)end end local function new():Maid__DARKLUA_TYPE_s
local tasks:{Task__DARKLUA_TYPE_r}={}local destroyed=false local children:{[
Maid__DARKLUA_TYPE_s]:boolean}={}return{Fork=function(_self:Maid__DARKLUA_TYPE_s
):Maid__DARKLUA_TYPE_s assert(not destroyed,'Owner destroyed')local child=new()
children[child]=true child:Give(function()children[child]=nil end)return child
end,IsDestroyed=function(_self:Maid__DARKLUA_TYPE_s):boolean return destroyed
end,Give=function(_self:Maid__DARKLUA_TYPE_s,item:Task__DARKLUA_TYPE_r)if
destroyed then dispose(item)else table.insert(tasks,item)end end,Destroy=
function(_self:Maid__DARKLUA_TYPE_s)if destroyed then return end destroyed=true
for child in children do child:Destroy()end for i=#tasks,1,-1 do dispose(tasks[i
])end table.clear(tasks)end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.d():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.d if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.d=v end
return v.c end end do local function __modImpl()local masks:{[string]:string}={[
'calendar']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070050bff3f0b04e009ff7f08c0050f0e0702f01002081f04b00b0f07f050070f0bb01f01f050021fb01ff0701fb0ffbfb0ffbfb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01f30041d0410041d0410041d04301fb01f300d1f0d100d1f0d100d1f0d301fb01f300e1f0d100e1f0d100e1f0d301fb01f30041d0410041d0410041d04301fb01ff0701fb01ff0701fb01f30041d0410041d04901fb01f300d1f0d100d1f0d901fb01f300e1f0d100e1f0d901fb01f30041d0410041d04901fb01ff0701fb01f01f050021fb00b0f08f050080f0ab0051f0702f01002071f04c008ff7f08e0040bff3f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['clock']=
[[f0f0f0f0f0f0f0f0f0f0e005090b0c1f0c0b0905f0a002090e9f0e0901f060070e1f0c070403100304080c1f0e07f030010c1f09029002091f0c01f000030e0f0d04d0040d0f0e03e0010e0f0b01f0010c0f0e01c0010c0f0b700c0b900c0f0cc0080f0d01701f90010d0f08a0020e0f04801fa0040f0e0190090f09901fb00a0f09900e0f02901fb0020f0e80050f0ca01fc00c0f0570090f07a01fc0080f08700b0f04a01fc0040f0b700c0f03a01fc0030f0c701fb01fd01f701fb06f0c701f700c0f03a00b5f0c60030f0c700b0f04f090040f0b70090f07f090080f0870050f0cf0900c0f05800e0f02f070020f0e90090f09f0700a0f0990010e0f04f050040f0e01a0080f0d01f030010d0f08c00c0f0bf0300c0f0cd0010e0f0b01f0010c0f0e01e0030e0f0d04d0040d0f0e03f000010c1f090290020a1f0c01f030080e1f0c070403100304070c1f0e08f06001090e9f0e0901f0a005090b0c1f0c0b0805f0f0f0f0f0f0f0f0f0f0e0]]
,['settings']=
[[f0f0f0f0f0f0f0f06001090b0e2f0b0901f0d0067f07f0d0080f0830090f08f0d00b0f0430040f0bf0d00e0f0130011ff05006090530030f0d500e0f0330050907c0062f0e0904050c0f0850090f0c0504080e2f06a0020e0f080d4f0c0150010c4f0c090f0e02900b0f0a1003081b08017001081b0803100a0f0b80040f0e01f070010e0f04700a0f08f090080f0a60021f01f090021f0250020e0f0b0180050b1f0b0480010c0f0e0260030e0f0c0360095f0860030c0f0e0380010c0f0e0240050f0e0712081f0440020e0f0c02a0010b0f09400b0f0730070f0b40090f0c01c0030f0d401f0130021f400d0f03d0030f0d401f0130021f400e0f03c0010b0f09400b0f0830080f0a40090f0c01a0010c0f0e0240051f0712071f0440020e0f0c0280030e0f0c0360085f0860030c0f0e0360020e0f0b0180040b1f0b0480010b0f0e0250011f01f090021f02600a0f08f090080f0a70040f0e01f070010e0f04800b0f0a1003081b07017001071b0803100a0f0b90020e0f090c4f0c0150010c4f0d090f0e02a0062f0e0904050c0f0850090f0c0504080e2f06c006090530030f0d500e0f0330050907f0500e0f0130011ff0d00b0f0430040f0bf0d0080f09011001090f08f0d0067f06f0d001090b3f0b0901f0f0f0f0f0f0f0f060]]
,['person']=
[[f0f0f0f0f0f0f0f0f0f0f002080c1f0c0802f0e0087f08f0c00c1f08031003091f0cf0a0080f0e0350030e0f08f080021f0370031f02f070080f0890090f08f0700c0f0390030f0cf0701fb01ff0701fb01ff0700c0f0390030f0cf070080f0890090f08f070021f0370031f02f080080f0e0350030e0f08f0a00c1f09031003091f0cf0c0087f08f0e002080c1f0c0802f0f0f0f0f0f060020a0dff3f0d0a02c0020eff7f0e02b00a0f0b02f030020b0f0ab00e0f02f050020f0db01ff0701fb00b0f04f050040f0bb0090f08f050080f09b0040f0d01f030010d0f03c00c0f0af0300b0f0bd0020e0f0b01f0010c0f0e01e0030e0f0e0702b002070e0f0e03f000010b2f0b070401300104070c2f0b01f030040adf0a04f0700106080b0e3f0c0b080601f0f0f0f0f0f0f0f0f0f0c0]]
,['people']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f01004090e0f0e0904f0f0096f09f0d0091f08040004081f09f0b0041f0340031f0450050b1f0b04e0090f0860080f0940095f08d00e0f0360040f0e30050f0e0712081f04c01f801f300b0f0730070f0bc00e0f0360040f0e301f0130021fc0090f0860080f09301f0130021fc0041f0340031f04300b0f0830080f0ad0091f07040004071f0940051f0712071f04e0096f0960085f08f00004090e0f0e090480040b1f0b04f0f0f0f0f0b0020a0dcf0d0a0200010d7f0d0760020eff0f0e0200069f08500a0f0b02c0020b0f0a90030f0d500e0f02e0020f0d90010f0e500e0ff0021f90070f0a500b0f05e0050f0c80040e0f0450070f0be00b0f0700040502100305091f0960010e0f07c0060f0e01000b7f0880061f08018001081f0510070b0d1f0c0b0702a0061f0e080502200205080e1f06f070040baf0b03f0a003080b0d2f0d0b0803f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f040]]
,['edit']=
[[f0f0f0f0f0f0f0f0f0f0f0a0060c1f0c07f0f0010c5f0c01f0c0010c0f0e060201050d0f0c01f0a0010c0f0c0130010d0f07f090010c1f0250050f0cf080010c2f0c0140011ff070010c0f0c020c0f0c0130011ff060010c0f0c0100010c0f0c0120060f0cf050010c0f0c0120010c0f0c0100010e0f06f040010c0f0c0140010c0f0c020c0f0cf040010c0f0c0160010c2f0c01f030010c0f0c0180021f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f030010c0f0c0180010c0f0c01f040090f0c0180010c0f0c01f040011f0280010c0f0c01f050060f0a80010c0f0c01f060080f0770010c0f0c01f0700c0f0460010c0f0c01f0801f60010c0f0c01f080040f0c50020c0f0c01f090080f082004070a1f0c01f0a00a0f0a080c4f0901f0b00e4f0c080602f0d00c0e0a0804f0f0f0f0f0f0f0f0f0f0f0e0]]
,['music']=
[[f0f0f0f0f0f0f0f0f0f0f0b0051701f0f00105090e2f0bf0c001060a3f0c081ff09002070c3f0c0702101ff06003080d3f0a0601401ff050082f0e090501701ff0501f08059005081ff0501f700105090e3ff0501f4001060a3f0c081ff0501f1002070c3f0c0702101ff0501f080c3f0a0601401ff0503f0e090501701ff0501f0805b01ff0501fd01ff0501fd01ff0501fd01ff0501fd01ff0501fd01ff0501f70040a1e0a041ff0501f60087ff0501f50040f0e0712082ff0501f500a0f0730071ff0040a1e0a041f501f0130021fe0087f501f0130020f0ed0040f0e0712082f500a0f0830080f0ad00a0f0730071f50051f0712071f04d01f0130021f60085f07e01f0130020f0e70040a1f0a04f00a0f0830080f0af0d0051f0712071f04f0e0085f07f0f000040a1f0a04f0f0f0f0f0f0f0f0f0f0f090]]
,['volume']=
[[f0f0f0f0f0f0f0f0f0f0f030051e05f0f020062f0ef0f010071f061ff0f000091f06001ff0f0091f06101ff0e0090f0e04201f50080d02f030010c0f0e03301f50090f0bf020010c0f0e03401f50010d0f089001080d6f0c03501f60031f0180086f0e0901601f70090f08800e0f03e01f20030f0810020f0e801ff01f20030f0e200b0f05701ff01f300c0f0610080f08701ff01f30060f0a10040f0b701ff01f30040f0b10020f0c701ff01f400f0e201f701ff01f400f0e201f701ff01f30040f0b10020f0c701ff01f30060f0a10040f0b701ff01f300c0f0610080f08701ff01f20030f0e200c0f05700e0f03e01f20020e0710020f0e80086f0e0901601f70090f0890080d6f0c03501f60030f0e01f000010c0f0e03401f50010d0f08f020010c0f0e03301f50090f0bf050090f0e04201f50070d01f060091f06101ff0f000091f06001ff0f010071f061ff0f020062f0ef0f030050d0e05f0f0f0f0f0f0f0f0f0f0f0]]
,['globe']=
[[f0f0f0f0f0f0f0f0f0f0e005090b0c1f0c0b0905f0a002090e9f0e0901f060070e4f0812084f0e07f030010c1f09040e0f0630070f0e04091f0c01f000030e0f0d0400090f0a500b0f0900040d0f0e03e0010e0f0c0100011f0250021f0100010c0f0e01c0010c0f0c0110070f09700a0f0710010c0f0cc0080f0d01200c0f0570050f0c20010d0f08a0020e0f0420010f0e901f0120040f0e019009ffbf09900effbf0e80050f0c400a0f0590050f0b400c0f0570090f08400b0f0490040f0b40080f08700b0f04400b0f0190010f0b40040f0b700c0f02400d0fb00f0e40030f0c701f501fb01f501f701f501fb01f501f700c0f02400d0fb00f0e40030f0c700b0f04400b0f0190010f0b40040f0b70090f08400b0f0490040f0b40080f0870050f0c400a0f0590060f0b400c0f05800effbf0e9009ffbf0990010e0f0420011f900e0f0120040f0e01a0080f0d01200c0f0570050f0c20010d0f08c00c0f0c0110070f0970090f0710010c0f0cd0010e0f0c0100011f0250021f0100010c0f0e01e0030e0f0d0400090f0b500b0f0900040d0f0e03f000010c1f09040e0f0730060f0e04091f0c01f030080e1f0e1f0812084f0e08f06001090e9f0e0901f0a005090b0c1f0c0b0805f0f0f0f0f0f0f0f0f0f0e0]]
,['keyboard']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f03001080dff9f0d078008ffdf08700e0f03f090030f0d701ff0b01f701ff0b01f701f20021d0210021d0210021d0210021d02201f701f20081f0810081f0810081f0810081f08201f701f20021d0210021d0210021d0210021d02201f701ff0b01f701ff0b01f701f50021d0210021d0210021d02501f701f50081f0810081f0810081f08501f701f50021d0210021d0210021d02501f701ff0b01f701ff0b01f701ff0b01f701f300cff1f0c301f701f300cff1f0c301f701ff0b01f700e0f03f090030f0d7008ffdf0880080dff9f0d08f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f040]]
,['brush']=
[[f0f0f0f0f0f0f0f0f0f0900cff1f0cf030ff3ff0301f701f101f101ff0301f701f101f101ff0301f701f101f101ff0301f701c101f101ff0301fb01f101ff0301fb01c101ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff030ff3ff030ff3ff0301ff01ff0301ff01ff0300e0f01d0020f0df0300a0f0b02b0020b0f0af030020e4f0c300c4f0e02f040020a0d3f303f0d0a02f0a01f301ff0f01f301ff0f01f301ff0f01f301ff0f01f301ff0f01f301ff0f00e0f0110020f0df0f00a0f0b120b0f0af0f0020e3f0e02f0f000020a1d0a02f0f0f0f0f0f0f0f0f0f0f000]]
,['bell']=
[[f0f0f0f0f0f0f0f0f0f0e003070b0d1f0d0b0703f0b0030b9f0b03f080071f0e080501100205090e1f07f060091f08017001081f09f040071f05b0051f06f020031f06d0061f02f0100b0f08f0080f0bf000020f0e01f0010e0f02f0080f09f010090f08f00b0f04f010040f0bf00e0f01f010020f0ef01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301fe0050f0df0300d0f05d00a0f07f030070f0ac0021f01f030011f02b0080f09f050090f08b00e0f03f050030f0eb00eff9f0eb0060eff7f0e06f0401f0130011ff0d00d0f0730070f0df0d0080f0e0711071f08f0d0010c5f0c01f0e001093f0901f0f010011401f0f0f0f0f0f0f0f0f0f0f010]]
,['monitor']=
[[f0f0f0f0f0f0f0f0f0f040020a0dff7f0d0a0280020effbf0e02700a0f0b02f070020b0f0a700e0f02f090020f0d701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f700e0f01f090020f0d700a0f0b02f070020b0f0a70020effbf0e0280020a0dff7f0d0a02f0201f701ff0b01f701ff0b01f701ff0b01f701ff0700cff1f0cf0300cff1f0cf0f0f0f0f0f0f0f0f0f090]]
,['down']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f00e0c01f010010c0bf00c0f0c01f0010c0f0bf0010c0f0c01d0010c0f0c01f000010c0f0c01b0010c0f0c01f020010c0f0c0190010c0f0c01f040010c0f0c0170010c0f0c01f060010c0f0c0150010c0f0c01f080010c0f0c0130010c0f0c01f0a0010c0f0c0110010c0f0c01f0c0010c0f0c110c0f0c01f0e0010c0f1c0f0c01f0f000010c1f0c01f0f020011c01f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f010]]
,['search']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0d002070b0c1f0c0b0703f0b0040b9f0b04f080081f0e090502100205090e1f08f050010b1f08017001081f0b01f0300b0f0c03b0030d0f0af020080f0d01d0020e0f08f000040f0e03f0031f03f00b0f08f010080f0be0020f0e01f010010e0f02d0070f09f030080f07d00b0f05f030050f0bd00d0f02f030020f0cd01ff0501fd01ff0501fd00d0f02f030040f0ed00b0f05f030050f0ad0080f09f030090f08d0030f0e01f010010e0f02e00b0f08f010080f0bf0040f0e03f0031f04f000080f0d01d0030e0f08f0200c0f0e03b0030e1f01f020010b1f07017001073f0c01f030081f0e080501100205080e1f08010c0f0c01f030040b9f0b0410010c0f0c01f04002070b0c1f0d0b080340010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0bf0f040010c0bf0f0f0f0f0f0f0f0f0f030]]
,['check']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f000010b08f0f030010c0f0af0f020010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f010080b01c0010c0f0c01f0200a0f0cb0010c0f0c01f030010e0f0990010c0f0c01f050030e0f0970010c0f0c01f070031f0650010c0f0c01f090061f0630010c0f0c01f0b0061f0310010c0f0c01f0d0090f0e03010c0f0c01f0f0090f0e0c0f0c01f0f0100c1f0c01f0f020011c01f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0]]
,['close']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0700b0c01f010010c0bf00b0f0c01f0010c0f0bf0010c0f0c01d0010c0f0c01f000010c0f0c01b0010c0f0c01f020010c0f0c0190010c0f0c01f040010c0f0c0170010c0f0c01f060010c0f0c0150010c0f0c01f080010c0f0c0130010c0f0c01f0a0010c0f0c0110010c0f0c01f0c0010c0f0c110c0f0c01f0e0010c0f1c0f0c01f0f000010c1f0c01f0f010010c1f0c01f0f000010c0f1c0f0c01f0e0010c0f0c110c0f0c01f0c0010c0f0c0110010c0f0c01f0a0010c0f0c0130010c0f0c01f080010c0f0c0150010c0f0c01f060010c0f0c0170010c0f0c01f040010c0f0c0190010c0f0c01f020010c0f0c01b0010c0f0c01f000010c0f0c01d0010c0f0c01f00b0f0c01f0010c0f0bf00b0c01f010010c0bf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['minimize']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0d00cff9f0cb00cff9f0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0d0]]
,['menu']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0300cffdf0c700cffdf0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0700cffdf0c700cffdf0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0700cffdf0c700cffdf0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f030]]
,['warning']=
[[f0f0f0f0f0f0f0f0f0f0f000060b1f0b06f0f0010c5f0c01f0d00c0f0d0611060d0f0cf0c0080f0d0130010d0f08f0a0010e0f0450040f0e01f090080f0b700b0f08f080021f0270031f02f0700a0f0990090f09f060040f0e0290020e0f04f0500b0f08401c40080f0bf040050f0e01401f40010e0f05f0300d0f06501f50070f0df020070f0d601f600d0f06f000010e0f05601f60050f0e01f0080f0b701f700b0f08e0020e0f04701f70040f0e02d0090f09801f800a0f09c0031f02801f80021f02b00b0f08901c90080f0ba0040f0e01f050010e0f04900c0f08f070080f0c80060f0db016a0010d0f0660010d0f06a0061f06a0060f0d60060f0cb0061f06b00c0f06500b0f06c016c0060f0b501ff0d01f501ff0c0010f0e500b0f06f0b0060f0b50060f0d01f090010d0f06600c0f0d06f070060d0f0c70010cffbf0c0190060bff7f0b06f0f0f0f0f0f0f0f0f0f050]]
,['info']=
[[f0f0f0f0f0f0f0f0f0f0e005090b0c1f0c0b0905f0a002090e9f0e0901f060070e1f0c070403100304080c1f0e07f030010c1f09029002091f0c01f000030e0f0d04d0040d0f0e03e0010e0f0b01f0010c0f0e01c0010c0f0bf0300c0f0cc0080f0d01f030010d0f08a0020e0f0480010c0e0380040f0e0190090f0990061f08900a0f09900e0f0290010c0e0390020f0e80050f0cf0900c0f0570090f07f090080f08700b0f04b01cb0040f0b700c0f03b01fb0030f0c701fc01fc01f701fc01fc01f700c0f03b01fb0030f0c700b0f04b01fb0040f0b70090f07b01fb0080f0870050f0cb01fb00c0f05800e0f02a01fa0020f0e90090f09a01fa00a0f0990010e0f04901c90040f0e01a0080f0d01f030010d0f08c00c0f0bf0300c0f0cd0010e0f0b01f0010c0f0e01e0030e0f0d04d0040d0f0e03f000010c1f090290020a1f0c01f030080e1f0c070403100304070c1f0e08f06001090e9f0e0901f0a005090b0c1f0c0b0805f0f0f0f0f0f0f0f0f0f0e0]]
,['home']=
[[f0f0f0f0f0f0f0f0f0f0f010071d07f0f010010c3f0c01f0e0010c0f0e130e0f0c01f0c0030d0f0c0110020c0f0d03f0a0030e0f0c0130010c0f0e03f080050e0f09015001090f0e05f060061f0990091f06f040071f08b0081f07f020091f06d0061f09f001090f0e06f0060e0f0901c0010c0f0e03f010030e0f0c01b0080f0e03f030030e0f08b00e0f02f050020f0eb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01f6001080d3f0d07701fb01f60087f08601fb01f600e0f0330030f0d601fb01f601f501f601fb01f601f501f601fb01f601f501f601fb01f601f501f601fb01f601f501f601fb01f601f501f601fb01f601f501f601fb00e0f0340030f0d500e0f0340030f0db0088f0850088f08c0080d4f0d0870080d4f0d08f0f0f0f0f0f0f0f0f0f0f0f0f0f0f060]]
,['folder']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050050b5f0d0801f0b0099f0c01f090050f0e070240020c0f0c01f0800b0f0770010c0f0c01f0701f0180010cdf0b04901f90010cff08801f80010c0f0c01a002081f04701f70020c0f0c01d0080f0b70bf0c01e0021f709f0e0901f0001f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701ff0b01f701f01f090021f700b0f07f090080f0a70051f0702f05002071f048008ffbf08a0040bff7f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050]]
,['save']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f060020a0dff0f0d08f000020eff4f0c01e00a0f0b02101f901f00020c0f0c01d00e0f02201f901f10010c0f0c01c01f301f901f20010c0f0cc01f301f901f30010c0f08b01f301f901f40040f0cb01f300d0f0370030f0d501fb01f3008bf08501fb01f40080d7f0d08601fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01f1001080ddf0d07201fb01f1008ff1f08101fb01f100e0f03d0030f0d101fb01f101ff01f101fb01f101ff01f101fb01f101ff01f101fb01f101ff01f101fb01f101ff01f101fb01f101ff01f101fb01f101ff01f101fb00e0f01001ff01f00020f0db00a0f0b021ff01f020b0f0ab0020eff7f0e02c0020a0dff3f0d0a02f0f0f0f0f0f0f0f0f0f0f0f0f0f0f060]]
,['delete']=
[[f0f0f0f0f0f0f0f080050b1f0b04f0f000095f08f0e0050f0e0712081f04f0d00b0f0730070f0bf0d01f0130021ff0200cffdf0c700cffdf0ca00c0f04f030040f0cd00b0f04f030040f0bd0090f07f030070f08d0080f08f030080f08d0060f09f0300a0f06d0040f0b501c301c500b0f04d0030f0d501f301f500d0f03e01f501f301f501ff00e0f01401f301f40010f0ef00b0f04401f301f40040f0bf00b0f04401f301f40050f0bf0080f08401f301f40080f08f0080f08401f301f40080f08f0050f0b401f301f400b0f05f0040f0b401f301f400b0f04f0010f0e401f301f400e0f01f0001f401f301f401ff0100d0f02301f301f30030f0df0100b0f04301c301c30040f0bf0100a0f06f0060f09f010080f08f0080f08f010050f0cf00c0f05f010010e0f06d0070f0ef030061f08039003081f06f04007ff06f06004090e9f0e0904f0f0f0f0f0f0f0f0f0f0b0]]
,['lock']=
[[f0f0f0f0f0f002080c1f0c0802f0e0087f08f0c00c1f08031003091f0cf0a0080f0e0350030e0f08f080021f0370031f02f070080f0890090f08f0700c0f0390030f0cf0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff050040aff0a04f02007ff3f07f000040f0e0702d002081f04f00a0f07f010070f0af00e0f01f010020f0ef01ff0301ff01ff0301ff01ff0301ff01ff0301ff01f70041d04701ff01f700d1f0d701ff01f700e1f0d701ff01f70041d04701ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01f01f010021ff00b0f08f010080f0af0051f0702d002071f04f00008ff3f08f020040bff0b04f0f0f0f0f0f0f0f0f0f090]]
,['shield']=
[[f0f0f0f0f0f0f0f0f0f0f010041d06f0f010020a3f0d04f0d003091f0e182f0b04f08002060b2f09021002092f0b0703f0100205070c2f0e09025002090e2f0e0a0702c00a4f0a06019001060a4f0ab01f0b080501f00105080b1fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb00e0f01f050020f0db00b0f04f050040f0bb0090f07f050070f09b0060f0af0500a0f06b0021f01f030021f02c0090f08f030080f09d0040f0e02f010020e0f04e00a0f0bf0100b0f0af0010d0f09f0090f0e01f000030e0f09d0090f0e03f020030e0f0b0190010b0f0e03f040030e0f0e0670060e0f0e03f060010b1f0b0430040b1f0b01f090060e1f0b150b1f0e06f0c001080e3f0e0801f0f001071d0701f0f0f0f0f0f0f0f0f0f0f000]]
,['color']=
[[f0f0f0f0f0f0f0f0f0f0d00105080b0d1f0d0b080501f09002080e9f0e0902f060072f0c080402100204080c2f07f030030c1f09029002091f0c03f000030e0f0d04d0040d0f0e03e0020e0f0c0140041d0460010c0f0e02d00c0f0b01500d1f0d10041d0410010c0f0cc0080f0d01600e1f0d100d1f0d20010d0f08a0021f0370041d04100e1f0d30031f0290090f09e0041d0440090f09901f02f070021f80050f0cf030041d04100c0f0570080f08f0300d1f0d10080f09700b0f04f0300e1f0d10040f0b700b0f04f030041d0410030f0e70090f074001060a0906f0001f70040f0e031002080e3f0c01e01f800a1f0b0c2f0b160d0f0b70041d0410011f90083f090220010d0f03600d1f0d10040f0ba001140150080f08600e1f0d10080f08f040080f0860041d04100c0f06f0400b0f05b0030f0e01f0400c0f0420041d0440090f09f0501f300d1f0d30041f02f0501f300e1f0d20010c0f08f0601f30041d04200c0f0c01f0600e0f0370010c0f0e01f070080f0c60040d0f0e03f080010e0f0c0420030a1f0c01f0a0030d2f0b0e1f0e0801f0c001080d2f0e0902f0f0200401f0f0f0f0f0f0f0f0f0f0e0]]
,['add']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0a01cf0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0700cffbf0c900cffbf0cf0701ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501cf0f0f0f0f0f0f0f0f0f0f0f0f0a0]]
,['refresh']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e004070b0e1f0c0b0703401cf040060d9f0d05201ff020030b1f0d080503100305090d1f0b02001ff010040e0f0d0690060e0f0e031ff000041f0901b001093ff0030e0f09f0092ff00b0f09c00c6fe0060f0d01c00c5f0ce00d0f06f0f030030f0df0f040080f08f0f0400b0f05f0f0400e0f01f0600c0ab01ff0701fb01ff0701fb00d0f03f050030f0eb00b0f05f050050f0bb0080f08f050080f08b0030f0df0500d0f03c00d0f06f030060f0cd0060f0d01f010010d0f06e00c0f0af0100a0f0bf0020e0f09f0090f0e03f000050e0f0a01b0010a1f03f020030e0f0d0690060d0f0e04f040020c1f0d080503100305080d1f0b03f070060d9f0d06f0b003080b0e1f0e0b0803f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e0]]
,['copy']=
[[f0f0f0f0f0f0f0f0f0f0f020070c9f0c06f070010cdf0c01f0500c0f0d05027002050d0f0cf040070f0d01b0010d0f06f0300c0f05d0050f0cf0301f01d0021ff0301ff01ff0301ff01fa0070c4f101ff01f80010c6f101ff01f800c0f0d0502501ff01f70070f0d01701ff01f700c0f05801ff01f701f01801ff01f701f901ff01f701f901ff01f701f901ff01f701f901ff01f701f901f01d0021f701f900c0f05d0050f0c701f90070f0d01b0010d0f06701fa00c0f0d05027002050d0f0c801fa0010cdf0c01801fc0060c9f0c06a01ff0f0501ff0f0501f01d0021ff0300c0f05d0050f0cf030070f0d01b0010d0f06f0400c0f0d05027002050d0f0cf050010cdf0c01f070060c9f0c06f0f0f0f0f0f0f0f0f0f0f020]]
,['link']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f07004090d4f0c500d4f0d0904d0010b7f0c500c7f0b01a0020d0f0e0802f01003080e0f0d01900c0f0c01f050010c0f0c80060f0d01f070010d0f06700c0f06f090060f0c60011ff0b01f60040f0c400dff0c400b0f0450040f0b400cff0c400c0f04601ff0a0011f700c0f06f090060f0c70060f0d01f070010d0f06800c0f0c01f050010c0f0c90010e0f0e0703f01002070e0f0d01a0010b7f0c500d7f0b01d004090d4f0c500c4f0d0904f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['star']=
[[f0f0f0f0f0f0f0f0f0f0f02013f0f040081f08f0f020023f02f0f010090f190f09f0f000021f121f02f0f0090f0910090f09f0e0021f0210021f02f0d0090f0930090f09f0c0021f0230021f02f09002040a0f0950090f0a0402f000010406070a0c3f0e0250020e3f0b0a0706040180066f0e0b09037003090b0e6f06700e0f0b09080504f010040508090b0f0e700d0f09f090090f0c70030e0f09f070090f0e0380030e0f09f050090f0e03a0030e0f09f02001090f0e03c0030e0f0c01f0010c0f0e03e0030e0f0c01d0010c0f0e03f000030e0f08d0080f0e03f020050f0bd00b0f05f030050f0bd00b0f05f030080f08d0080f08f0300a0f06d0050f0af0300c0f03d0030f0df0301f50071d07501ff020040f0c30060d3f0d06300c0f04f010060f0a10060d1f0b140b1f0d06100a0f06f010080f08040c1f0d0630060d1f0c04080f08f010080f0d1f0d0670060d1f0e0f08f010030e0f0e07b0070e0f0e04f020020401d0010402f0f0f0f0f0f0f0f0f0f090]]
,['starFilled']=
[[f0f0f0f0f0f0f0f0f0f0f02013f0f040081f08f0f020023f02f0f010093f09f0f000025f02f0f0095f09f0e0027f02f0d0097f09f0c0029f02f09002040a9f0a0402f000010406070a0cff1f0b0a070604018006ffdf06700effdf0e700dffdf0c70030effbf0e0380030eff9f0e03a0030eff7f0e03c0030eff5f0e03e0030eff3f0e03f000030eff1f0e03f02005ff1f05f03005ff1f05f03008ff1f08f0300aff1f0af0300cff1f0df030ff3ff02004ff3f04f010067f0b140b7f06f010085f0d0630060d5f08f010083f0d0670060d3f08f010030e0f0e07b0070e0f0e04f020020401d0010402f0f0f0f0f0f0f0f0f0f090]]
,['eye']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e004070b0c1f0c0b0704f0a001070d9f0d0701f060050e1f0c080503100204080c1f0e05f030010a1f0b0490040b1f0a01f000010c0f0e06d0050e0f0c01e0010c0f0d03f0030e0f0ce0080f0c014001070c1f0c070140010d0f08c0051f0340060e5f0e0640031f05b00d0f0740061f0a0410040b1f0640070f0da0060f0d40010e0f0650080f0e01400d0f06900c0f0640080f0a700b0f0840060f0b80011f01400c0f0470040f0c40011f0170060f0a501f901f500a0f0670040f05501f901f50050f04f0000c0f0470050f0cf090080f0a700b0f08f090010e0f0750070f0e01f0a0061f0b0410040b1f05f0c0060e5f0e05f0e001080c1f0c0801f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0]]
,['eyeOff']=
[[f0f0f0f0f0f0f0f0f0f0300e0c01f0f0400c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c011005080b0d1f0d0b0804f070010c0f0c0100068f0e0701f050010e0f0c0100050401100305080c1f0e06f03001092f0c0180040b1f0a01f000010c0f0e060c0f0c0190060e0f0c01f00c0f0c0300010c0f0c0190030e0f0ce0090f0e0120010c0f0c0100060c080140030c0f08c0040f0e0340071f0c0100060f0e0640031f05b00d0f0740061f0e0f0c0100061f0640070f0da0060f0d40010e0f08010c0f0c0100060f0e01400d0f06900b0f0640070f0b10010c0f0c0100060f0840060f0b80011f01400b0f0520010c0f0c0100060c40011f0170060f0a501f40010c0f0c010006500a0f0670040f05501f50010c0f0c0160050f04f0000b0f0550010c0f0c01f090070f0b60010e0f0c01f080020e0f0750072f0c01f080051f0b050001050a1f070c0f0c01f080050e5f0e0500010c0f0c01f08002070c1f0b080120010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0bf0f040010c09f0f0f0f0f0f0f0f0f0f030]]
,['chevronRight']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e00b0c01f0f0400b0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0bf0f030010c0f0bf0f020010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f0200b0f0c01f0f0300a0c01f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050]]
,['chevronLeft']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050010c0ef0f030010c0f0cf0f020010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f010010c0f0c01f0f0200c0f0c01f0f0300c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0c01f0f030010c0f0bf0f040010c0bf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e0]]
,['more']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f00116015001160150011601e0010c1f0c0130010c1f0c0130010c1f0c01d0073f0630073f0630073f06d0073f0630073f0630073f06d0010c1f0c0130010c1f0c0130010c1f0c01e00116015001160150011601f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0]]
,['lightbulb']=
[[f0f0f0f0f0f0f0f0f0f0e003070b0d1f0c0b0702f0b0030b9f0902f080071f0e080502100205090e1f06f060091f08017001081f09f040061f05b0061f06f020021f06d0061f02f0100b0f08f0090f0bf000020f0e01f0010e0f03f0080f09f010090f08f00b0f04f010050f0bf00e0f01f010020f0df01ff0301ff00e0f02f010010f0ef00b0f06f010040f0bf0080f0af010080f08f0030f0ef0100d0f03f0000c0f09f0080f0cf010041f06d0031f04f020090f0e03b0020e0f08f030010c0f0d0190010c0f0bf050010c0f0890080f0c01f060040f0c900c0f04f0801f0170011ff0900b0f0570050f0bf09008bf08f09004bf04f0a01f701ff0b00c0f0450040f0cf0b0080f0850080f08f0b0040f0e0430040e0f04f0c00b7f0bf0d001080d3f0d0801f0f0f0f0f0f0f0f0f0f0e0]]
,['grid']=
[[f0f0f0f0f0f0f0f0f0f03001080d7f0d074001080d7f0d078008bf083008bf08700e0f0370030f0d300e0f0370030f0d701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f700e0f0370030f0d300e0f0370030f0d7008bf083008bf0880080d7f0d0850080d7f0d08f0f0f0f0f0f0f0f0f0f08001080d7f0d074001080d7f0d078008bf083008bf08700e0f0370030f0d300e0f0370030f0d701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f701f901f301f901f700e0f0370030f0d300e0f0370030f0d7008bf083008bf0880080d7f0d0850080d7f0d08f0f0f0f0f0f0f0f0f0f040]]
,['list']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0b0041d04f0f0300d1f0d300cff5f0c700e1f0d300cff5f0c70041d04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f030041d04f0f0300d1f0d300cff5f0c700e1f0d300cff5f0c70041d04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f030041d04f0f0300d1f0d300cff5f0c700e1f0d300cff5f0c70041d04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['arrowLeft']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f000010c09f0f030030e0f0bf0f020030e0f0c01f0f010050e0f0901f0f010061f09f0f020061f09f0f020081f06f0f020091f06f0f01001090f0e05f0f010010c0f0e03f0f010010c0f0e03f0f010030c0f0c02f0f010030e0f0c01f0f0200effdf0c700dffdf0c70030e0f0c01f0f030030c0f0c02f0f030010c0f0e03f0f030010c0f0e03f0f040090f0e06f0f040091f06f0f040081f06f0f040061f09f0f040061f09f0f040040e0f0901f0f030030e0f0c01f0f030030e0f0cf0f040011cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f030]]
,['arrowRight']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0300b0c01f0f0400b0f0d03f0f030010c0f0e03f0f030010a0f0e04f0f040091f06f0f040091f06f0f040071f07f0f040061f09f0f040060e0f09f0f040030e0f0b01f0f030030e0f0c01f0f030030c0f0c02f0f030010c0f0e03700cffdf0d700cffdf0df0f020010c0f0e03f0f010030c0f0c02f0f010030e0f0c01f0f010030e0f0b01f0f010060e0f09f0f020061f09f0f020071f08f0f020091f06f0f020091f06f0f010010a0f0e04f0f010010c0f0e03f0f0200b0f0d03f0f0300b0c01f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f000]]
,['play']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0a0071e0801f0f010083f0e07f0f0000e0f03020a1f0d06f0e01f20040b1f0c04f0c01f40060d1f0b03f0a01f60070e1f0902f0801f7001081f0e0701f0601f9002091f0e07f0501fb0030b1f0d05f0301fd0040d1f0b04f0101ff0060d1f0a02f01ff00001080e1f08e01ff02001091f08d01ff040030f0ed01ff040030f0ed01ff02001091f08d01ff00001070e1f08e01ff0060d1f0a02f01fd0040d1f0b04f0101fb0030b1f0d06f0301f9002091f0e07f0501f7001072f0801f0601f60070e1f0902f0801f40060d1f0b03f0a01f20040b1f0d04f0c00e0f03020a1f0d06f0e0083f0e0801f0f000081e0901f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['pause']=
[[f0f0f0f0f0f0f0f0f0f060020a0d3f0d0a0250020a0d3f0d0a02c0020e7f0e0230020e7f0e02b00a0f0b0230020b0f0a300a0f0b0230020b0f0ab00e0f0250020f0d300e0f0250020f0db01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb01f701f301f701fb00e0f0150020f0d300e0f0150020f0db00a0f0b0230020b0f0a300a0f0b0230020b0f0ab0020e7f0e0230020e7f0e02c0020a0d3f0d0a0250020a0d3f0d0a02f0f0f0f0f0f0f0f0f0f060]]
,['stop']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f05001080dff5f0d07c008ff9f08b00e0f03f050030f0db01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb00e0f03f050030f0db008ff9f08c0080dff5f0d08f0f0f0f0f0f0f0f0f0f0f0f0f0f0f060]]
,['filter']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0500dff9f0cb00cff9f0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f00dff1f0cf0300cff1f0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0700d9f0cf0b00c9f0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0d0]]
,['history']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0701c4003070b0c1f0e0b0703f0601f20060d9f0d06f0401f00020b1f0d080403100105080d1f0c02f0201f030e0f0e0690060d0f0e04f0103f0901b001091f03f0002f09f0090f0e03f06f0c101c800a0f0bf00c5f0c101f80010d0f06f0801f90060f0cf0801fa00d0f03f0701fa0080f08f0701fa0040f0bb00a0c901fa0020f0eb01f901fb01fb01f906f0c501fb00d0f02800c5f0c40020f0db00b0f04f050040f0bb0080f08f050080f08b0030f0df0500d0f03c00d0f06f030060f0dd0060f0d01f010010d0f06e00b0f0af0100a0f0bf0020e0f09f0090f0e02f000030e0f0a01b0010a0f0e03f020030e0f0d0690060d0f0e04f040020c1f0e090504100305080d1f0b02f070060d9f0d06f0b003080b0e1f0d0b0803f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0e0]]
,['bookmark']=
[[f0f0f0f0f0f0f0f0f0f090050bff0b04f02009ff3f08f000050f0e0702d002081f04f00b0f07f010070f0bf01f01f010021ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01f70031c03701ff01f60070e1f0e07601ff01f40010a1f181f0a01401ff01f30040d0f0e0510050e0f0d04301ff01f20071f0b0230020b1f07201ff01f00020b1f0870081f0b02001ff01f050e0f0d0490040d0f0e051ff03f0a01b0010a3ff01f0e07f0070e1ff01c03f010031cf0f0f0f0f0f0f0f0f0f070]]
,['code']=
[[f0f0f0f0f0f0701cf0f040030f0df0f040080f09f0f0400c0f05f0f030011ff0f040060f0af0f0400a0f07f0f0400e0f02f070010b0880040f0c300b0c01f0100c0f0a80080f08300b0f0cf000090f0e01800d0f0430010e0f09e0090f0e0380020f0e50030e0f09c0061f0390070f0960031f06a0061f06a00a0f0670061f0680031f06a0011f0180061f0360030e0f09b0050f0ca0090f0e0340010e0f09c0090f07b0090f0e01300b0f0cd00d0f03c00c0f0b300b0f0cc0030f0dd00c0f0b30010e0f09b0080f09c0090f0e0140030e0f09a00c0f05b0090f0e0360031f0680011fb0061f0380061f0670060f0aa0061f06a0061f03600a0f0790031f06c0090f0e03500e0f0280030e0f09e0090f0e0130040f0c80010e0f09f0000c0f0a30080f08800b0f0cf010010b08300d0f0480080b01f070020f0ef0f040070f09f0f0400a0f06f0f030011f01f0f030050f0cf0f040090f07f0f0400d0f03f0f0400c0bf0f0f0f0f0f070]]
,['database']=
[[f0f0f0f0f0f0f0f0f0f0c00206080b0d3f0d0b080501f070040adf0a04f030010b2f0b080403200114080c2f0b01f000010c0f0e0801b002080e0f0c01f0090f0c01f0010c0f09f00d0f02f010020f0df01f02f010021ff01f0c01f0010c1ff02f0e0701b001070e2ff01f0b2f0b070403300304070b2f0b1ff01f00040adf0a04001ff01f200105080b0d3f0d0b080501201ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff00d0f02f010020f0df0090f0c01f0010c0f08f0010c0f0e0701b001070e0f0c01f000010b2f0b070403300304070b2f0b01f030040adf0a04f0700105080b0d3f0d0b080501f0f0f0f0f0f0f0f0f0f0c0]]
,['document']=
[[f0f0f0f0f0f0f0f0f0f080020a0d8f0e0901f070020ecf0c01f0600a0f0b02701f0c0f0c01f0500e0f02801f010c0f0c01f0401f901f00010c0f0c01f0301f901f10010c0f0c01f0201f901f20010c0f0c01f0101f901f30010c0f0c01f0001f901f40010c0f0c01f01f900e0f0340010c0f09f01f90089f0ef01fa0080d8ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff00e0f01f010020f0df00a0f0b02f0020b0f0af0020eff3f0e02f000020a0dff0d0a02f0f0f0f0f0f0f0f0f0f080]]
,['bug']=
[[f0f0f0f0f0f0f0f0f0f0f01c301cf0f01f301ff0501c700e0f0110020f0e701cb01f70090f0b120b0f09701fb01f60060d5f0c06601fb01f40010c9f0c01401fb01f400c0f0d05023002050d0f0c401fb01f0120060f0d0170010d0f0620021fb00b0f08200b0f0590050f0b20080f0ab0051f0702000e0f0190020f0e0002071f04c0085fb05f08e0040b3fb03f0b04f0301fb01ff0701fb01ff0701fb01ff00c8fb08f0c700c8fb08f0cf01fb01ff0701fb01ff0701fb01ff030050b3fb03f0b04e0095fb05f08c0050f0e0702001fb01f0002081f04b00b0f07200c0f0390030f0c20070f0bb01f0120080f0890090f0820021fb01f30021f0370031f02301fb01f40080f0e0350030e0f08401fb01f500c1f09031003091f0c501fb01f60087f08601fb01c7002080c1f0c0802701cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f050]]
,['cube']=
[[f0f0f0f0f0f0f0f0f0f0f0000106170601f0f0050a5f0a05f0a002070d2f0a180a2f0d0702f050050a2f0d07013001070d2f0a05f00002070d2f09049004092f0d0702b0040a2f0d0701d001070d2f0a0480052f0904f03004092f05700d0f0801f07001080f0d701f300c0d0701b001070d0c301f701f300c1f0e08027002080e1f0c301f701f40050b2f09043004092f0b05401f701f6003092f0b160b2f0903601f701f8002080e3f0e0802801f701fa001061f0601a01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01fc01f701fc01cc01f700d0f0801f07001090f0d70052f0904f03004092f0580040a2f0d0701d001070d2f0a04b002080d2f090490050a2f0d0802f000050a2f0d07013002070d2f0a05f05002080d2f0a170a2f0d0802f0a0050a5f0a05f0f00106180601f0f0f0f0f0f0f0f0f0f0f000]]
,['tag']=
[[f0f0f0f0f0f0f0f0f0f0f02001080d9f0c0901f060010cdf0e01f040010c0f0c0390030b0f09f030010c0f0c01b0010f0df020010c0f0c01d01ff010010c0f0c01e01ff000010c0f0c0170041d04301ff0010c0f0c01800d1f0d301fe0010c0f0c01900e1f0d301fd0010c0f0c01a0041d04301fc0010c0f0c01f0301fb0010c0f0c01f0401fa0010c0f0c01f0501f90010c0f0c01f0601f80010c0f0c01f060010f0d80090f0c01f0700a0f09801f02f070090f0e0270011ff070090f0e03900e0f05f050090f0e03a0070f0e03f030090f0e03c0090f0e03f010090f0e03e0090f0e03f0090f0e03f000090f0e03d0090f0e03f020090f0e03b0090f0e03f040090f0e0390090f0e03f060090f0e0370090f0e03f080090f0e0350090f0e03f0a0090f0e0330090f0e03f0c0090f0e040001090f0e03f0e0091f0c0e0f0e03f0f000070e1f0b02f0f0300301f0f0f0f0f0f0f0f0f0f0f030]]
,['braces']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f090050b0f0cb00c0f0b04f020092f0cb00c2f08f000050f0e0702d002081f04f00b0f07f010070f0bf01f01f010021ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301fe0020f0ef0300e0f02d00a0f09f030090f0ac00c0f0e02f030020e0f0cb00c0f0e02f030020e0f0cc00a0f09f030090f0ad0020f0ef0300e0f02e01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01ff0301ff01f01f010021ff00b0f08f010080f0af0051f0702d002071f04f000082f0cb00c2f08f020040b0f0cb00c0f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f090]]
,['text']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0700cff3f0cf010ff5ff0101f701f701ff0101f701f701ff0101f701f701ff0101c701f701cf0b01ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0501ff0f0100c7f0cf0d00c7f0cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0]]
,['number']=
[[f0f0f0f0f0f0f0f0f0f0f00b0c90080df080020f0e901ff080050f0b80030f0df080080f0880070f09f0800b0f0580090f07f0800e0f02800c0f04f070020f0e901ff080050f0b80040f0cf080080f0880070f09f0800b0f0580090f07f0000cffbf0c900cffbf0cf000050f0b80040f0bf080080f0880070f08f0800b0f0580090f06f0800e0f02800c0f03f070020f0e901ff080050f0b80040f0bf080080f0880080f08f0800b0f05800a0f06f0000cffbf0c900cffbf0cf000050f0a80050f0bf080080f0880080f08f0800b0f04800b0f05f0800e0f01800e0f02f070020f0d80020f0ef080050f0a80050f0bf080080f0880080f08f0800b0f04800b0f05f0800e0f01800e0f02f0800c0a900c0af0f0f0f0f0f0f0f0f0f0f0]]
,['checkbox']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f080070cff1f0c06f0010cff5f0c01d00c0f0d0502f002050d0f0cc0070f0d01f030010d0f06b00c0f05f050050f0cb01f01f050021fb01ff0701fb01ff0701fb01ff000010b08301fb01ff0010c0f0a301fb01fe0010c0f0c01301fb01fd0010c0f0c01401fb01fc0010c0f0c01501fb01fb0010c0f0c01601fb01f30080b0130010c0f0c01701fb01f300a0f0c0110010c0f0c01801fb01f30010c0f0c110c0f0c01901fb01f40010c0f1c0f0c01a01fb01f50010c1f0c01b01fb01f60011c01c01fb01ff0701fb01ff0701fb01f01f050021fb00c0f05f050050f0cb0070f0d01f030010d0f06c00c0f0d0502f002050d0f0cd0010cff5f0c01f0060cff1f0c06f0f0f0f0f0f0f0f0f0f0f0f0f0f0f080]]
,['table']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070050bff3f0b04e009ff7f08c0051f0701201f701f2001071f04b00b0f07401f701f40080f0bb01f01401f701f40011fb01f501f701f501fb01f501f701f501fb01f501f701f501fb0ffbfb0ffbfb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f501f701f501fb0ffbfb0ffbfb01f501f701f501fb01f501f701f501fb01f501f701f501fb01f01401f701f40011fb00b0f07401f701f40070f0ab0051f0701201f701f2001071f04c008ff7f08e0040bff3f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['pin']=
[[f0f0f0f0f0f0f0f0f0f0f040030a0e0b07f0f010040e3f0c01f0f00d0f0902040c0f0c01f0d0060f0d20010c0f0c01f0c00d0f0630010c0f0c01f0a0060f0d50010c0f0c01f0900d0f0660010c0f0c01f070060f0d80010c0f0c01f0600d0f0690010c0f0c01f040080f0db0010c0f0c01f01002081f05c0010c0f08f0050a2f06e0050f0cc002070d2f0904f0030f0ea0030a2f0d0701f010090f0a90010e1f0a05f020060d0f0e0290040f0e03f020060d1f0d03b00c0f0c01f0060d1f0d06d0010c0f0c01c0040d1f0d06f000010c0f0c01a0061f0d06f030010c0f0c0180031f07f060010c0f0c01700a0f08f080010c0f0c0150021f01f080010c1f0c0140070f0af080010c0f1c0f0c01300d0f05f070010c0f0c110c0f0c0110040f0df070010c0f0c0110010c0f0c0100090f08f060010c0f0c0130010c0f0c021f02f050010c0f0c0150010c0f0e0f0af0600c0f0c0170010c0f0e03f0600f0c01a00401f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f010]]
,['plug']=
[[f0f0f0f0f0f0f0f0f0f0f0f000010b08f0f030010c0f0af0f020010c0f0c01f0f010010c0f0c01f08004090e1f0e0a0400010c0f0c01f070010a7f0a0c0f0c01f070010c0f0e08021002080e1f0c01f0800b0f0c0250020c0f0af080010f0e0170020e0f04f070010f0e0180080f09f0800a0f0c0170020f0df080010c0f0c01701ff0301130010c0f0c01601ff010010a1f0a0120010c0f0c0140020f0df000010c0f1e0f0c0120010c0f0c0130080f09f0000a0f0c110c0f0c0120010c0f0c0110020e0f04f0040f0e0210010c0f0c0120010c0f0c110c0f09f000090f0830010c0f0c0120010c0f1e0f0c01f0000e0f0240010c0f0c0120010a1f0a01f0101f60010c0f0c013011f0301f70010c0f0c01f0800e0f0270010c0f0af080090f0880010e0f01f070040f0e0270010e0f01f0800a0f0c0250020c0f0af080010c1f0e07021002070e0f0c01f070010c0f0c0a7f0901f070010c0f0c0100040a0e1f0e0904f080010c0f0c01f0f010010c0f0c01f0f0200a0f0c01f0f030080b01f0f0f0f0f0f0f0f0f0f0f0f000]]
,['open']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f080070c5f0c300c9f0cc0010c7f0c300cafc00c0f0d0502f000010c2fb0070f0d01f010010c0f0c1fb00c0f05f010010c0f0c011fb01f01f000010c0f0c01001fb01ff000010c0f0c01101fb01ff0010c0f0c01201fb01fe0010c0f0c01301fb01fd0010c0f0c01401fb01fd00a0f0c01501fb01fd0080b01601cb01ff0f0501ff0f0501ff0f0501ff0f0501ff0701cb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01ff0701fb01f01f050021fb00c0f05f050050f0cb0070f0d01f030010d0f06c00c0f0d0502f002050d0f0cd0010cff5f0c01f0060cff1f0c06f0f0f0f0f0f0f0f0f0f0f0f0f0f0f080]]
,['checkCircle']=
[[f0f0f0f0f0f0f0f0f0f0e005090b0c1f0c0b0905f0a002090e9f0e0901f060070e1f0c070403100304080c1f0e07f030010c1f09029002091f0c01f000030e0f0d04d0040d0f0e03e0010e0f0b01f0010c0f0e01c0010c0f0bf0300c0f0cc0080f0d01f030010d0f08a0020e0f04f050040f0e0190090f09f0700a0f09900e0f02f070020f0e80050f0cf000010c0b500c0f0570090f07f0010c0f0c50080f08700b0f04e0010c0f0c0150040f0b700c0f03d0010c0f0c0160030f0c701f600b0c0130010c0f0c01801f701f600b0f0c0110010c0f0c01901f700c0f0350010c0f0c110c0f0c0190030f0c700b0f0460010c0f1c0f0c01a0040f0b70090f0770010c1f0c01b0080f0870050f0c80011c01c00c0f05800e0f02f070020f0e90090f09f0700a0f0990010e0f04f050040f0e01a0080f0d01f030010d0f08c00c0f0bf0300c0f0cd0010e0f0b01f0010c0f0e01e0030e0f0d04d0040d0f0e03f000010c1f090290020a1f0c01f030080e1f0c070403100304070c1f0e08f06001090e9f0e0901f0a005090b0c1f0c0b0805f0f0f0f0f0f0f0f0f0f0e0]]
,['errorCircle']=
[[f0f0f0f0f0f0f0f0f0f0e005090b0c1f0c0b0905f0a002090e9f0e0901f060070e1f0c070403100304080c1f0e07f030010c1f09029002091f0c01f000030e0f0d04d0040d0f0e03e0010e0f0b01f0010c0f0e01c0010c0f0bf0300c0f0cc0080f0d01f030010d0f08a0020e0f04900c0b90040f0e0190090f09a01fa00a0f09900e0f02a01fa0020f0e80050f0cb01fb00c0f0570090f07b01fb0080f08700b0f04b01fb0040f0b700c0f03b01fb0030f0c701fc01fc01f701fc01fc01f700c0f03b01fb0030f0c700b0f04b01cb0040f0b70090f07f090080f0870050f0cf0900c0f05800e0f0290021d0290020f0e90090f0990081f08900a0f0990010e0f0480021d0280040f0e01a0080f0d01f030010d0f08c00c0f0bf0300c0f0cd0010e0f0b01f0010c0f0e01e0030e0f0d04d0040d0f0e03f000010c1f090290020a1f0c01f030080e1f0c070403100304070c1f0e08f06001090e9f0e0901f0a005090b0c1f0c0b0805f0f0f0f0f0f0f0f0f0f0e0]]
,['monitorFilled']=
[[f0f0f0f0f0f0f0f0f0f03001080dff9f0d078008ffdf08700effdf0d70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff700effdf0d7008ffdf0880080dff9f0d08f0201f701ff0b01f701ff0b01f701ff0b01f701ff0700cff1f0cf0300cff1f0cf0f0f0f0f0f0f0f0f0f090]]
,['keyboardFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f03001080dff9f0d078008ffdf08700effdf0d70ffff70ffff704f0d120d1f0d120d1f0d120d1f0d120d4f704f0810081f0810081f0810081f0810084f704f0d120d1f0d120d1f0d120d1f0d120d4f70ffff70ffff707f0d120d1f0d120d1f0d120d7f707f0810081f0810081f0810087f707f0d120d1f0d120d1f0d120d7f70ffff70ffff70ffff705f03f010035f705f03f010035f70ffff700effdf0d7008ffdf0880080dff9f0d08f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f040]]
,['brushFilled']=
[[f0f0f0f0f0f0f0f0f0f0900c8f101f102f0cf0309f101f103ff0309f101f103ff0309f101f103ff0309f101f103ff0309f131f103ff030df103ff030df133ff030ff3ff030ff3ff030ff3ff030ff3ff030ff3ff030ff3ff0f0f0f0f0f030ff3ff030ff3ff0300eff1f0df0300aff1f0af030020eff0e02f040020a0dbf0d0a02f0b05ff0f0105ff0f0105ff0f0105ff0f0105ff0f0105ff0f0105ff0f0100e3f0df0f010083f08f0f020081d08f0f0f0f0f0f0f0f0f0f0f010]]
,['calendarFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070050bff3f0b04e009ff7f08c005ff9f04b00bff9f0bb0ffbfb0ffbff0f0f0f0f0b0ffbfb0ffbfb0ffbfb0ffbfb05f0b120b1f0b120b1f0b120b5fb05f0210021f0210021f0210025fb05f0110021f0110021f0110025fb05f0b120b1f0b120b1f0b120b5fb0ffbfb0ffbfb05f0b120b1f0b120bbfb05f0210021f021002bfb05f0110021f011002bfb05f0b120b1f0b120bbfb0ffbfb0ffbfb00bff9f0ab005ff9f04c008ff7f08e0040bff3f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f070]]
,['searchFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0d002070b0c1f0c0b0703f0b0040b9f0b04f08008df08f050010b3f0906031003060a3f0c01f0300b2f0a0270020a2f0cf020082f07b0072f08f000042f07d0072f03f00b1f0af00a1f0be0022f02f0022f02d0071f09f0100a1f08d00b1f06f010061f0bd00c1f03f010031f0dd02ff0302fd02ff0302fd00d1f03f010031f0dd00a1f06f010061f0bd0071f09f0100a1f08d0022f02f0022f02e00b1f0af00a1f0bf0042f07d0072f04f000082f07b0072f08f0200c2f0a0270020a3f09f020010a3f0a06031003060a6f09f03008df08092f09f030030b9f0b0410092f09f04002070b0c1f0d0b080340092f09f0f030092f09f0f030092f09f0f030092f06f0f030091f06f0f04016f0f0f0f0f0f0f0b0]]
,['folderFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050050b5f0d0801f0b0099f0c01f09005bf0c01f0800bcf0bf080cf0e0300030e9f0b0490bf0e0300030ecf0880af0e0300030eef04709f0d0300030eff0bf030030eff1ff01001060eff2f70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff70ffff700bffdf0a7005ffdf048008ffbf08a0040bff7f0b04f0f0f0f0f0f0f0f0f0f0f0f0f0f0f050]]
,['settingsFilled']=
[[f0f0f0f0f0f0f0f06001090b0e2f0b0901f0d0067f07f0d0087f08f0d00b7f0bf0d00e8ff05006090530039f0330050907c0062f0e0904050c9f0c0504080e2f06a0020eff9f0e02900bffbf0b8004ffdf04700affdf0a6002ffff0250020effdf0e0260030eaf0d0512050daf0e0380010c8f0d0130010d8f0c02a0010b7f0550057f0c01c0037f0150027f03d0037f0150027f03c0010b7f0550057f0c01a0010c8f0d0130010d8f0c0280030eaf0d0512050daf0e0360020effdf0e025001ffff02600affdf0a7004ffdf04800bffbf0b90020eff9f0e02a0062f0e0904050c9f0c0504080e2f06c006090530039f0330050907f0500e8ff0d00b7f0bf0d0087f08f0d0067f06f0d001090b3f0b0901f0f0f0f0f0f0f0f060]]
,['homeFilled']=
[[f0f0f0f0f0f0f0f0f0f0f010071d07f0f010010c3f0c01f0e0010c5f0c01f0c0030d7f0d03f0a0030e9f0e03f080050ebf0e05f06006ff06f04007ff1f07f02009ff3f09f00109ff5f0901c0010cff7f0c01b008ff9f08b00eff9f0eb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb09f0350039fb09f709fb09f709fb09f709fb09f709fb09f709fb09f709fb09f709fb09f709fb00e7f0d700e7f0db0087f0870087f08c0080d3f0d0890080d3f0d08f0f0f0f0f0f0f0f0f0f0f0f0f0f0f060]]
,['personFilled']=
[[f0f0f0f0f0f0f0f0f0f0f002080c1f0c0802f0e0087f08f0c00c9f0cf0a008bf08f08002df02f07008df08f0700cdf0cf070fff070fff0700cdf0cf07008df08f07002df02f08008bf08f0a00c9f0cf0c0087f08f0e002080c1f0c0802f0f0f0f0f0f060020a0dff3f0d0a02c0020eff7f0e02b00aff9f0ab00eff9f0db0ffbfb00bff9f0bb009ff9f09b004ff9f03c00cff7f0bd0020eff5f0e01e0030eff3f0e03f000010bff1f0b01f030040adf0a04f0700106080b0e3f0c0b080601f0f0f0f0f0f0f0f0f0f0c0]]
,['bellFilled']=
[[f0f0f0f0f0f0f0f0f0f0e003070b0d1f0d0b0703f0b0030b9f0b03f08007df07f06009ff09f04007ff1f06f02003ff3f02f0100bff3f0bf00002ff5f02f008ff5f08f00bff5f0bf00eff5f0ef0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7fe004ff7f04d009ff7f09c0010eff7f0ec006ff9f06b00aff9f0ab0ffaf0eb008ff9f07f0f0f0f0f0f0400a7f0af0d0047f04f0e0085f08f0f000040a1e0a04f0f0f0f0f0f0f0f0f0f0f000]]
,['globeFilled']=
[[f0f0f0f0f0f0f0f0f0f0e00210061d061003f0a002080e0300063f0600030e0802f060071f0900020e3f0e0200091f07f030030c2f0200095f0900022f0c03f000030e2f0c00017f01000c2f0e03e0010d3f0700077f0600073f0e03d00c4f03000b7f0a00034f0cc0084f0e109f100e4f08a0020e4f0b00049f04000a4f0e02f0f0f0f0f080056f04000b9f0b00046f0570086f04000b9f0b00046f08700b6f0300af0b00036f0b700e6f10bf106f0e707f10bf107f707f10bf107f700e6f10bf106f0e700b6f0300af0b00036f0b70086f04000b9f0b00046f0870056f04000b9f0b00046f05f0f0f0f0f080020e4f0b00049f04000b4f0e02a0084f0e109f100e4f07c00c4f03000b7f0b00034f0cd0010e3f0700067f0600073f0c01e0030e2f0c00017f01000c2f0e03f000030c2f0200095f0900022f0c03f030080e0f0900020e3f0e0200090f0e07f06002080e0300063f0600030e0802f0a00210061d061003f0f0f0f0f0f0f0f0f0f0e0]]
,['gridFilled']=
[[f0f0f0f0f0f0f0f0f0f03001080d7f0d074001080d7f0d078008bf083008bf08700ebf0d300ebf0d70df30df70df30df70df30df70df30df70df30df70df30df70df30df70df30df700ebf0d300ebf0d7008bf083008bf0880080d7f0d0850080d7f0d08f0f0f0f0f0f0f0f0f0f08001080d7f0d074001080d7f0d078008bf083008bf08700ebf0d300ebf0d70df30df70df30df70df30df70df30df70df30df70df30df70df30df70df30df700ebf0d300ebf0d7008bf083008bf0880080d7f0d0850080d7f0d08f0f0f0f0f0f0f0f0f0f040]]
,['musicFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0b0051801f0f00106090e2f0bf0c001060a7ff09002070caff06003070cdff05008ff0ff050ff1ff050ff1ff050df0c081ff050af0c0702101ff0507f0a0601401ff0503f0e090501701ff0501f0805b01ff0501fd01ff0501fd01ff0501fd01ff0501fd01ff0501fd01ff0501f70050b0f0e0a041ff0501f60097ff0501f50058ff0501f500b8ff0050b0f0e0a041f509fe0097f509fd0058f500b7f0ad00b8f50057f04d09f60085f08e09f70040b1f0b04f00b7f0af0d0057f04f0e0085f08f0f000040b1f0b04f0f0f0f0f0f0f0f0f0f0f090]]
,['shieldFilled']=
[[f0f0f0f0f0f0f0f0f0f0f010041d06f0f010020a3f0d04f0d003097f0b04f08002060bbf0b0703f0100205070cff1f0e0a0702c00aff9f0ab0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb0ffbfb00eff9f0db00bff9f0bb009ff9f09b006ff9f06b002ff9f02c009ff7f09d004ff7f04e00aff5f0af0010dff3f0e01f000030eff1f0e03f020030eff0e03f040030edf0e03f060010bbf0b01f090060e7f0e06f0c001080e3f0e0801f0f001071d0701f0f0f0f0f0f0f0f0f0f0f000]]
,['historyFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0e0080f084004080b0d1f0e0b0805f0502f1001070e9f0d0701f0202f00050edf0d05f0102f083f0d080502100105080d3f08f0005f0d0690060d2f09f04f0a01b0010a2f08e07f0810080f0860092f05d08f102f700a1f0d01c0086f08102f70010d1f08f0702f80061f0df0702f900d1f05f0602f90081f08f0602f90041f0b90080f08902f90021f0e902f907f08402f902f908f402f900d1f0180086f0830021f0d900b1f04f050051f0b90081f08f050081f0890041f0df0500d1f04a00d1f06f030061f0db0081f0d01f010010e1f08b0010e1f09f010091f0e01c0052f09f0092f05e0082f0a01b0010a2f08f000092f0d0690060d2f09f020083f0d090503100305080d3f08f040050edf0e05f06001080e9f0d0801f0a004080b0e1f0e0b0805f0f0f0f0f0f0f0f0f0f0f0f0f060]]
,['bookmarkFilled']=
[[f0f0f0f0f0f0f0f0f0f090050bff0b04f02009ff3f08f00005ff5f04f00bff5f0bf0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0af18aff08f0e0510050e8ff07f0b0230020b7ff06f0870086ff04f0d0490040d4ff03f0a01b0010a3ff01f0e07f0070e1ff01c03f010031cf0f0f0f0f0f0f0f0f0f070]]
,['codeFilled']=
[[f0f0f0f0f0f060021d02f0f030081f08f0f0300d1f05f0f020031f0ef0f030071f09f0f0300c1f06f0f020022f01f07007090170061f0b20050701f010091f08700a1f0710031f0bf000072f06702f0210032f09e0062f0970051f0d30072f08c0062f0a80091f0840092f06a0030e1f0c01800d1f0350092f0580030e1f0c0180031f0e60010c1f0e0360030e1f0e0190081f0970010c1f0e0340010c1f0e03a00c1f0580020e1f0c0130091f0e03a0022f0190030e1f08300e1f05b0071f0ab0041f0e300d1f05b00a1f07b0041f0e30081f0e0390012f02a0030e1f0830010c1f0e0380051f0ca0020e1f0c0140030e1f0e0270091f0890010c1f0e0360030e1f0c01600e1f0380010c1f0e0380030e1f0c0140041f0d90092f05a0062f0b40081f0980092f06c0062f09300d1f0570072f08e0072f0510022f70032f09f000091f0310071f0a70031f0bf0200503200b1f0680050701f060012f01f0f020061f0cf0f0300a1f07f0f0300e1f03f0f020051f0df0f030081f08f0f030021d02f0f0f0f0f0f060]]
,['databaseFilled']=
[[f0f0f0f0f0f0f0f0f0f0c00105070b0d3f0d0b070501f0700409df0904f0300109ff1f0901f000010cff3f0c01f008ff5f08f00eff5f0df00eff5f0df008ff5f08f0010cff3f0c01f0000109ff1f0901f00006100409df09041006f00f0901100105080b0d3f0d0b0805011001090ff01f0e0903d003090e1ff04f0d0907040230020407090d4ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff00eff5f0df008ff5f08f0010cff3f0c01f0000109ff1f0901f0300409df0904f0700105080b0d3f0d0b080501f0f0f0f0f0f0f0f0f0f0c0]]
,['documentFilled']=
[[f0f0f0f0f0f0f0f0f0f07001080d8f1003f08008af100e03f0700eaf100f0e03f060bf101f0e03f050bf102f0e03f040bf103f0e03f030bf104f0e03f020bf105f0e03f010bf106f0e03f000bf01000c6f0e03f0bf08f0a0cf0702f080ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff0ff7ff00eff5f0df008ff5f08f000080dff1f0d08f0f0f0f0f0f0f0f0f0f080]]
,['bugFilled']=
[[f0f0f0f0f0f0f0f0f0f0f01c301cf0f01f301ff0501c700e0f0110020f0e701cb01f70090f0b120b0f09701fb01f60060d5f0c06601fb01f40010c9f0c01401fb01f400cbf0c401fb01f012006df0620021fb00b0f08200bdf0b20080f0ab0051f0702000edf0e0002071f04c008ff7f08e0040bff3f0b04f030fff070fff070fff00cffdf0c700cffdf0cf0fff070fff070fff030050bff3f0b04e009ff7f08c0050f0e070200ff0002081f04b00b0f07200cdf0c20070f0bb01f012008df0820021fb01f3002df02301fb01f4008bf08401fb01f500c9f0c501fb01f60087f08601fb01c7002080c1f0c0802701cf0f0f0f0f0f0f0f0f0f0f0f0f0f0f050]]
,['cubeFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0000106170601f0f0050a5f0a05f0a002070d9f0d0702f050050aff0a05f00002070dff3f0d0702b0040aff9f0a048005ffdf05700dffdf0d705f0302080ebf0e0802035f705f031001070d7f0d070110035f706f0a0420060b3f0b0620040a6f708f0c062004190420060c8f70af0d07013001070daf70cf0e0910090ecf70ef10ef70ef10ef70ef10ef70ef10ef70ef10ef70ef10ef70ef10ef70ef10ef70ef10ef70ef13ef700dffdf0d7005ffdf0580040aff9f0a04b002080dff3f0d0802f000050aff0a05f05002080d9f0d0802f0a0050a5f0a05f0f00106180601f0f0f0f0f0f0f0f0f0f0f000]]
,['plugFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f000080f06f0f030092ff0f020092f08f0f010092f09f08004090e1f0d090400092f09f070010a7f0d2f09f070010cbf09f0800abf0df08001df04f07001df09f0800acf0df080010ccff0301130010cbff010010a1f0a0120010c9f0df000010c3f0c0120010c8f09f0000a5f0c0120010c7f04f0047f0c0120010c5f0af000098f0c0120010c3f0c01f0000d9f0c0120010a1f0a01f010bf0c013011f030cf0c01f0800dcf0af08009df01f07004df01f0800dbf0af08009bf0c01f070092f0d7f0901f070092f090004090d1f0e0904f080092f09f0f010082f09f0f0202f09f0f030080f08f0f0f0f0f0f0f0f0f0f0f0f000]]
,['pinFilled']=
[[f0f0f0f0f0f0f0f0f0f0f040030a0e0b07f0f010030e3f0c01f0f00d5f0c01f0d0067f0c01f0c00d8f0c01f0a006af0c01f0900dbf0c01f07006df0c01f0600def0c01f04008ff0f0c01f0100208ff2f08f0050aff4f0cc002070dff6f0ea0030aff9f0a90010eff9f0e039004ff9f0d04b00cff6f0d06d0010cff3f0d06f000010cff0f0d06f030010cef07f060010ccf08f080010cbf02f080010caf0af080010c0f1c8f05f070010c0f0c110c6f0df070010c0f0c0110010c5f08f060010c0f0c0130010c4f02f050010c0f0c0150010c2f0af0600c0f0c0170010c0f0e03f0600f0c01a00401f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f010]]
,['checkFilled']=
[[f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0900605f0f040091f05f0f020092f06f0f010092f09f0f010092f09f0f010092f09f0f010092f09f0f010092f09f0f010092f09f0f010092f09f0f010092f09f0f010092f09f00016e0092f09f000061f09c0092f09f010062f06a0092f09f030092f0680092f09f0500c2f0360092f09f060010c1f0e0340092f09f080010e1f0e0120092f09f0a0030e1f0c0100092f09f0c0032f0c092f09f0e0065f09f0f000063f09f0f020091f09f0f04016f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f080]]
}return table.freeze(masks)end function __DARKLUA_BUNDLE_MODULES.e():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.e if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.e=v end return v.c end end do local
function __modImpl()local Layout={Header=48,Rail=48,MinimalWidth=420,Breakpoint=
560,ShortHeight=400,ShortBreakpoint=760}function Layout.scale(view:Vector2,
override:number?,touchOnly:boolean?):number if override then return math.clamp(
override,0.65,2)end local reference=math.min(view.X/1920,view.Y/1080)if
reference>=0.94 and reference<=1.04 then return 1 end local floor=1-0.1*math.
clamp((view.X-560)/320,0,1)if view.Y>0 and view.Y<Layout.ShortHeight and view.X
>=560 then floor=math.min(floor,0.9)end return math.clamp(reference,floor,if
touchOnly then 1.5 else 1)end local function axis(value:number,parentPixels:
number,factor:number):UDim local offset=math.round(value)local correction=math.
round(value*factor)-offset*factor return UDim.new(if parentPixels>0 then
correction/parentPixels else 0,offset)end function Layout.pixels(value:Vector2,
parentPixels:Vector2,factor:number):UDim2 return UDim2.new(axis(value.X,
parentPixels.X,factor),axis(value.Y,parentPixels.Y,factor))end function Layout.
fit(view:Vector2,requested:Vector2,origin:Vector2?,open:number,maximized:boolean
?)local margin=if maximized then 0 else math.min(8,math.floor(math.min(math.max(
0,view.X),math.max(0,view.Y))/4))local width=if maximized then view.X else math.
min(math.max(320,requested.X),math.max(0,view.X-2*margin))local height=if
maximized then view.Y else math.min(math.max(240,requested.Y),math.max(0,view.Y-
2*margin))local full=Vector2.new(width,height)local visible=Vector2.new(width,
math.min(height,Layout.Header+(height-Layout.Header)*open))local start=if
maximized then Vector2.zero else origin or(view-full)/2 local position=Vector2.
new(math.clamp(start.X,margin,math.max(margin,view.X-visible.X-margin)),math.
clamp(start.Y,margin,math.max(margin,view.Y-visible.Y-margin)))return position,
full,visible end function Layout.isCompact(full:Vector2):boolean return full.X<
Layout.Breakpoint or(full.Y<Layout.ShortHeight and full.X<Layout.ShortBreakpoint
)end function Layout.sidebar(width:number,expanded:number):number return math.
round(Layout.Rail+(math.clamp(width*0.28,176,232)-Layout.Rail)*expanded)end
function Layout.resize(view:Vector2,pos:Vector2,size:Vector2,delta:Vector2,edge:
Vector2)local function resizeAxis(limit:number,start:number,length:number,
movement:number,side:number,minimum:number)if side==0 or limit<=minimum+16 then
return start,length elseif side<0 then local nextStart=math.clamp(start+movement
,8,math.max(8,start+length-minimum))return nextStart,start+length-nextStart end
return start,math.clamp(length+movement,minimum,math.max(minimum,limit-start-8))
end local x,w=resizeAxis(view.X,pos.X,size.X,delta.X,edge.X,320)local y,h=
resizeAxis(view.Y,pos.Y,size.Y,delta.Y,edge.Y,240)return Vector2.new(x,y),
Vector2.new(w,h)end return table.freeze(Layout)end function
__DARKLUA_BUNDLE_MODULES.f():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.f if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.f=v end
return v.c end end do local function __modImpl()return __VITRA_FLUX_RUNTIME end
function __DARKLUA_BUNDLE_MODULES.g():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.g if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.g=v end return v.c end end do local function
__modImpl()local Runtime:RuntimeApi__DARKLUA_TYPE_u=__DARKLUA_BUNDLE_MODULES.g()
::any local _Maid=__DARKLUA_BUNDLE_MODULES.d()local function signal<T>(initial:T
):(()->T,(T)->())local read,write=Runtime.createSignal(initial)return read,
function(value:T)write(value)Runtime.flush()end end local function effect(owner:
Maid__DARKLUA_TYPE_s,render:()->())local scope=Runtime.scope(function()Runtime.
createEffect(render)return true end)owner:Give(function()scope:Destroy()end)
Runtime.flush()end local function setParent(instance:any,parent:Instance?)
instance.Parent=parent end local function create<T>(owner:Maid__DARKLUA_TYPE_s,
className:string,parent:Instance?,configure:(T)->()):T assert(not owner:
IsDestroyed(),'Cannot mount on a destroyed owner')local instance:any=Instance.
new(className)local ok,err=pcall(configure,instance)if not ok then instance:
Destroy()error(err,2)end if owner:IsDestroyed()then instance:Destroy()error(
'Owner destroyed during configuration',2)end if parent~=nil then local parentOk,
parentErr=pcall(setParent,instance,parent)if not parentOk then instance:Destroy(
)error(parentErr,2)end end owner:Give(instance)assert(not owner:IsDestroyed(),
'Owner destroyed during parenting')return instance end return table.freeze({
signal=signal,effect=effect,create=create})end function __DARKLUA_BUNDLE_MODULES
.h():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.h if not v then v
={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.h=v end return v.c end end do
local function __modImpl()local masks=__DARKLUA_BUNDLE_MODULES.e()local Layout=
__DARKLUA_BUNDLE_MODULES.f()local Maid=__DARKLUA_BUNDLE_MODULES.d()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local Flux=__DARKLUA_BUNDLE_MODULES.h()local create=
Flux.create local textService=game:GetService('TextService')local input=game:
GetService('UserInputService')local guiService=game:GetService('GuiService')
local tweens=game:GetService('TweenService')local UI={}local function supports(
className:string,configure:(any)->()):boolean local ok,probe=pcall(Instance.new,
className,nil)if not ok then return false end local supported=typeof(probe)==
'Instance'and pcall(configure,probe)probe:Destroy()return supported end local
function shadowProperties(v:any,blur:number,offset:number)v.BlurRadius=UDim.new(
0,blur)v.Offset=UDim2.fromOffset(0,offset)v.Spread=UDim2.fromOffset(0,0)v.ZIndex
=-1 v.Enabled=true v.ShowBehindParent=false end local hasNativeShadow=supports(
'UIShadow',function(v)shadowProperties(v,1,0)end)local innerStrokeOk=supports(
'UIStroke',function(v)v.BorderStrokePosition=(Enum::any).BorderStrokePosition.
Inner end)local function configureConical(g:any)g.Type=(Enum::any).GradientType.
Conical g.TileMode=(Enum::any).GradientTileMode.Clamp g.Scale=1 end local
function blurProperties(v:any)v.Strength=(Enum::any).UIBlurStrength.Heavy v.
Color=Color3.new(1,1,1)v.Transparency=0 v.Enabled=true end local nativeBlur:
boolean?=nil function UI.acrylic(owner:Maid__DARKLUA_TYPE_s,panel:GuiObject,
amount:(boolean|(()->number))?)if not amount then return end local blur:any=nil
Flux.effect(owner,function()local alpha=if type(amount)=='function'then amount()
else 0.065 if alpha>0 and nativeBlur==nil then nativeBlur=supports('UIBlur',
blurProperties)and game:GetService('RunService'):IsStudio()end if alpha>0 and
nativeBlur and not blur then blur=create(owner,'UIBlur',panel,blurProperties)end
if blur then blur.Enabled=alpha>0 end panel.BackgroundTransparency=alpha end)end
UI.hasNativeShadow=hasNativeShadow UI.hasInnerStroke=innerStrokeOk UI.
hasConicalGradient=supports('UIGradient',configureConical)UI.configureConical=
configureConical function UI.isTouchOnly():boolean return input.TouchEnabled==
true and input.MouseEnabled~=true end function UI.controlHeight():number return
Theme.ControlHeight+(if UI.isTouchOnly()then 8 else 0)end local sharedFocusRings
:{[Context__DARKLUA_TYPE_z]:FocusCache__DARKLUA_TYPE_G}=setmetatable({},{__mode=
'k'})::any local function focusVisual(ctx:Context__DARKLUA_TYPE_z,radius:number|
'Pill'):Frame local cache=sharedFocusRings[ctx]if not cache then local ringOwner
=if ctx.owner then ctx.owner:Fork()else Maid.new()cache={owner=ringOwner,rings={
}}ringOwner:Give(function()if sharedFocusRings[ctx]==cache then sharedFocusRings
[ctx]=nil end end)ringOwner:Give(ctx.view.Destroying:Connect(function()ringOwner
:Destroy()end))sharedFocusRings[ctx]=cache end local existing=cache.rings[radius
]if existing then return existing end local ring=create(cache.owner,'Frame',nil,
function(f:Frame)f.Name='FocusVisual'f.BackgroundTransparency=1 f.
BorderSizePixel=0 f.Size=UDim2.new(1,2,1,2)f.Position=UDim2.fromOffset(-1,-1)f.
ZIndex=99 end)UI.corner(cache.owner,ring,if radius=='Pill'then'Pill'else radius+
1)local stroke=create(cache.owner,'UIStroke',ring,function(l:UIStroke)l.
ApplyStrokeMode=Enum.ApplyStrokeMode.Border end)local inner=create(cache.owner,
'Frame',ring,function(f:Frame)f.Name='FocusInner'f.BackgroundTransparency=1 f.
BorderSizePixel=0 f.Size=UDim2.fromScale(1,1)end)UI.corner(cache.owner,inner,if
radius=='Pill'then'Pill'else radius+1)local innerStroke=UI.hairline(cache.owner,
inner,ctx.scale)Flux.effect(cache.owner,function()local p=ctx.palette()stroke.
Color=p.FocusStroke stroke.Thickness=math.max(2,math.round(2*ctx.scale()))/ctx.
scale()innerStroke.Color=if p.IsContrast then p.LayerFillAlt elseif p.IsDark
then Color3.new()else Color3.new(1,1,1)innerStroke.Transparency=if p.IsContrast
then 0 else 0.3 end)cache.rings[radius]=ring return ring end function UI.
focusRing(s:Scope__DARKLUA_TYPE_E,target:GuiObject,radius:number|'Pill')local ok
=pcall(function()local ring=focusVisual(s.ctx,radius)target.Selectable=true
target.SelectionImageObject=ring end)if not ok then target.Selectable=true end
end function UI.visibleIn(object:GuiObject,view:Frame):boolean local node:
Instance?=object while node and node~=view do if node:IsA('GuiObject')and(node.
Visible==false or node.Interactable==false)then return false end node=node.
Parent end return node==view end function UI.trapFocus(owner:
Maid__DARKLUA_TYPE_s,ctx:Context__DARKLUA_TYPE_z,group:Frame,target:()->
GuiObject?,fallback:GuiObject?)local previous=guiService.SelectedObject local
box=input:GetFocusedTextBox()if box and box:IsDescendantOf(ctx.view)and not box:
IsDescendantOf(group)then box:ReleaseFocus()end group.SelectionGroup=true group.
SelectionBehaviorUp=Enum.SelectionBehavior.Stop group.SelectionBehaviorDown=Enum
.SelectionBehavior.Stop group.SelectionBehaviorLeft=Enum.SelectionBehavior.Stop
group.SelectionBehaviorRight=Enum.SelectionBehavior.Stop local function redirect
()if owner:IsDestroyed()or(ctx.popup and ctx.popup~=owner)then return end local
selected=guiService.SelectedObject if selected and selected:IsDescendantOf(ctx.
view)and not selected:IsDescendantOf(group)then guiService.SelectedObject=
target()end end owner:Give(function()group.SelectionGroup=false local selected=
guiService.SelectedObject if selected and selected:IsDescendantOf(group)then
local restore=previous and previous.Selectable and UI.visibleIn(previous,ctx.
view)and not previous:IsDescendantOf(group)guiService.SelectedObject=if restore
then previous else fallback end end)owner:Give(guiService:
GetPropertyChangedSignal('SelectedObject'):Connect(redirect))redirect()end
function UI.child(s:Scope__DARKLUA_TYPE_E,host:GuiObject?):Scope__DARKLUA_TYPE_E
return{owner=s.owner:Fork(),ctx=s.ctx,host=host or s.host,surface=s.surface,page
=s.page,enabled=s.enabled}end function UI.isEnabled(s:Scope__DARKLUA_TYPE_E):
boolean return s.enabled==nil or s.enabled()end function UI.palette(s:
Scope__DARKLUA_TYPE_E):Palette__DARKLUA_TYPE_v local p=s.ctx.palette()return if
UI.isEnabled(s)then p else Theme.disabled(p)end function UI.onDisabled(s:
Scope__DARKLUA_TYPE_E,reset:()->())local enabled=s.enabled if enabled then Flux.
effect(s.owner,function()if not enabled()then reset()end end)end end function UI
.toneColor(p:Palette__DARKLUA_TYPE_v,tone:Tone__DARKLUA_TYPE_C?):Color3 return
if tone=='Accent'then p.AccentText elseif tone=='Secondary'then p.TextSecondary
elseif tone=='Info'then p.StatusInfo elseif tone=='Success'then p.StatusSuccess
elseif tone=='Warning'then p.StatusWarning elseif tone=='Error'then p.
StatusError else p.TextPrimary end local bounds:GetTextBoundsParams?=nil
function UI.measure(text:string,size:number,font:Enum.Font|Font,room:Vector2):
Vector2 local kind=Theme.Typography local heavy=font==kind.Heading or(typeof(
font)=='Font'and font.Weight.Value>=600)if kind.Custom then local params=bounds
or Instance.new('GetTextBoundsParams')bounds=params params.Text=text params.Size
=size params.Font=if heavy then kind.SemiBoldFace else kind.BodyFace params.
Width=room.X local ok,result=pcall(textService.GetTextBoundsAsync,textService,
params)if ok then return result end end return textService:GetTextSize(text,size
,if heavy then kind.Heading else kind.Body,room)end function UI.textWidth(text:
string,size:number?,semibold:boolean?):number return math.ceil(UI.measure(text,
size or Theme.Typography.BodySize,if semibold then Theme.Typography.Heading else
Theme.Typography.Body,Vector2.new(10000,40)).X)end function UI.fillHeight(s:
Scope__DARKLUA_TYPE_E,requested:number?,apply:(number)->())local page=s.page
local minimum=requested or(if page then page.minimum else nil)or 240 if not page
then apply(minimum)return end local view,content=page.view,page.list local last=
-1 local function update()if s.owner:IsDestroyed()then return end local scale=s.
ctx.scale()local others=((content.AbsoluteContentSize or Vector2.zero).Y-s.host.
AbsoluteSize.Y)/scale local height=math.max(minimum,math.floor(view.AbsoluteSize
.Y/scale-page.inset()-math.max(0,others)))if height<last or height>last+math.
ceil(1/scale)then last=height apply(height)end end local queued=false local
function queue()if queued then return end queued=true task.defer(function()
queued=false update()end)end Flux.effect(s.owner,update)s.owner:Give(view:
GetPropertyChangedSignal('AbsoluteSize'):Connect(queue))s.owner:Give(view:
GetPropertyChangedSignal('Visible'):Connect(queue))s.owner:Give(content:
GetPropertyChangedSignal('AbsoluteContentSize'):Connect(queue))end function UI.
paint(s:Scope__DARKLUA_TYPE_E,fn:Painter__DARKLUA_TYPE_w)Flux.effect(s.owner,
function()fn(UI.palette(s))end)end function UI.tween(s:Scope__DARKLUA_TYPE_E,
target:Instance)local current:Tween?=nil local function cancel()if current then
current:Cancel()current:Destroy()current=nil end end s.owner:Give(cancel)return
function(props:{[string]:any},duration:number?)if s.owner:IsDestroyed()then
return end cancel()local mode=if s.ctx.motion then s.ctx.motion()else'Full'if
mode=='Off'or(mode=='Reduced'and(props.Position or props.Size or props.Rotation)
)then for key,value in props do(target::any)[key]=value end return end local t=
tweens:Create(target,TweenInfo.new(duration or Theme.Motion.Hover,Theme.Motion.
Style,Theme.Motion.Direction),props)current=t t:Play()end,cancel end function UI
.transition(owner:Maid__DARKLUA_TYPE_s,initial:number,apply:(number)->(),
symmetric:boolean?,motion:(()->MotionMode__DARKLUA_TYPE_x)?)local clock=create(
owner,'NumberValue',nil,function(v:NumberValue)v.Value=1 end)local current:Tween
?=nil local value,start,goal=initial,initial,initial local function cancel()if
current then current:Cancel()current:Destroy()current=nil end end owner:Give(
cancel)owner:Give(clock.Changed:Connect(function()local x=clock.Value local t=if
not symmetric and goal<start then 1-Theme.Motion.Enter(1-x)else Theme.Motion.
Enter(x)value=start+(goal-start)*t apply(value)end))return function(target:
number,duration:number,from:number?)cancel()start,goal=from or value,target if
duration<=0 or start==goal or(motion and motion()~='Full')then start=goal value=
goal apply(value)return end value=start clock.Value=0 apply(start)local tween=
tweens:Create(clock,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Value=1})
current=tween tween:Play()end end function UI.frame(s:Scope__DARKLUA_TYPE_E,
parent:Instance,name:string,size:UDim2):Frame return create(s.owner,'Frame',
parent,function(f:Frame)f.Name=name f.Size=size f.BorderSizePixel=0 f.
BackgroundTransparency=1 end)end function UI.corner(owner:Maid__DARKLUA_TYPE_s,f
:GuiObject,radius:number|'Pill'):UICorner return create(owner,'UICorner',f,
function(c:UICorner)c.CornerRadius=if radius=='Pill'then UDim.new(0.5,0)else
UDim.new(0,radius)end)end function UI.round(s:Scope__DARKLUA_TYPE_E,f:GuiObject,
radius:number|'Pill')UI.corner(s.owner,f,radius)end function UI.hairline(owner:
Maid__DARKLUA_TYPE_s,f:GuiObject,scale:()->number):UIStroke local line=create(
owner,'UIStroke',f,function(l:UIStroke)l.ApplyStrokeMode=Enum.ApplyStrokeMode.
Border if innerStrokeOk then(l::any).BorderStrokePosition=(Enum::any).
BorderStrokePosition.Inner end end)Flux.effect(owner,function()line.Thickness=
Theme.StrokeWidth/scale()end)return line end function UI.surface(s:
Scope__DARKLUA_TYPE_E,f:GuiObject,radius:number|'Pill'):UIStroke UI.round(s,f,
radius)local line=create(s.owner,'UIStroke',f,function(l:UIStroke)l.
ApplyStrokeMode=Enum.ApplyStrokeMode.Border if innerStrokeOk then(l::any).
BorderStrokePosition=(Enum::any).BorderStrokePosition.Inner end end)Flux.effect(
s.owner,function()line.Thickness=Theme.StrokeWidth/s.ctx.scale()line.Color=UI.
palette(s).StrokeDefault end)f.BackgroundTransparency=0 return line end function
UI.paintFlyout(p:Palette__DARKLUA_TYPE_v,panel:GuiObject,stroke:UIStroke)panel.
BackgroundColor3=p.FlyoutFillDefault stroke.Color=if p.IsContrast then p.
TextPrimary else Color3.new()stroke.Transparency=p.FlyoutStrokeTransparency end
function UI.shadow(s:Scope__DARKLUA_TYPE_E,host:GuiObject,panel:GuiObject,radius
:number,baseZ:number?,blur:number?,offsetY:number?,transparencyDark:number?,
transparencyLight:number?,strength:(()->number)?)if hasNativeShadow then local
sh:any=create(s.owner,'UIShadow',panel,function(v:any)v.Name='ElevationShadow'
shadowProperties(v,blur or 16,offsetY or 8)end)UI.paint(s,function(p)sh.Color=p.
Shadow local alpha=if p.IsDark then(transparencyDark or 0.56)else(
transparencyLight or 0.8)sh.Transparency=1-(1-alpha)*(if strength then strength(
)else 1)end)return end local z=baseZ or 1 local outer=create(s.owner,'Frame',
host,function(f:Frame)f.Name='ElevationOuter'f.BackgroundTransparency=1 f.
BorderSizePixel=0 f.ZIndex=z end)UI.round(s,outer,radius+1)local inner=create(s.
owner,'Frame',host,function(f:Frame)f.Name='ElevationSoft'f.
BackgroundTransparency=1 f.BorderSizePixel=0 f.ZIndex=z end)UI.round(s,inner,
radius+3)local function sync()local p=panel.Position or UDim2.new()local sz=
panel.Size or UDim2.new()outer.Position=UDim2.new(p.X.Scale,p.X.Offset-1,p.Y.
Scale,p.Y.Offset+1)outer.Size=UDim2.new(sz.X.Scale,sz.X.Offset+2,sz.Y.Scale,sz.Y
.Offset+2)inner.Position=UDim2.new(p.X.Scale,p.X.Offset-3,p.Y.Scale,p.Y.Offset+3
)inner.Size=UDim2.new(sz.X.Scale,sz.X.Offset+6,sz.Y.Scale,sz.Y.Offset+6)end
sync()s.owner:Give(panel:GetPropertyChangedSignal('Position'):Connect(sync))s.
owner:Give(panel:GetPropertyChangedSignal('Size'):Connect(sync))UI.paint(s,
function(p)outer.BackgroundColor3=p.Shadow local opacity=if strength then
strength()else 1 outer.BackgroundTransparency=1-(1-p.ShadowTransparency)*opacity
inner.BackgroundColor3=p.Shadow inner.BackgroundTransparency=1-math.max(0.04,
0.92-p.ShadowTransparency)*opacity end)end function UI.tooltipShadow(s:
Scope__DARKLUA_TYPE_E,tip:TextLabel)if hasNativeShadow then UI.shadow(s,s.ctx.
view,tip,Theme.Radius.Control,1,8,2,0.68,0.86)end end local function shadowMask(
):EditableImage?local size=Vector2.new(64,64)local image=game:GetService(
'AssetService'):CreateEditableImage({Size=size})if not image then return nil end
local pixels=buffer.create(64*64*4)for y=0,63 do for x=0,63 do local dx=math.
max(0,math.abs(x-31.5)-6)local dy=math.max(0,math.abs(y-31.5)-6)local distance=
math.max(0,math.sqrt(dx*dx+dy*dy)-Theme.Radius.Surface)local alpha=math.exp(-
distance*distance/90)buffer.writeu8(pixels,(y*64+x)*4+3,math.round(255*alpha))
end end image:WritePixelsBuffer(Vector2.zero,size,pixels)return image end
function UI.thumbShadow(s:Scope__DARKLUA_TYPE_E,thumb:Frame)if hasNativeShadow
then UI.shadow(s,thumb.Parent::GuiObject,thumb,10,1,3,1,0.6,0.82)else local
shade=UI.frame(s,thumb.Parent::GuiObject,'ThumbShadow',thumb.Size)shade.
AnchorPoint=thumb.AnchorPoint shade.BackgroundColor3=Color3.new()shade.
BackgroundTransparency=0.84 shade.ZIndex=1 UI.round(s,shade,'Pill')local
function follow()shade.Position=(thumb.Position or UDim2.new())+UDim2.
fromOffset(0,1)end follow()s.owner:Give(thumb:GetPropertyChangedSignal(
'Position'):Connect(follow))end end function UI.windowShadow(s:
Scope__DARKLUA_TYPE_E,shell:Frame,strength:()->number)if hasNativeShadow then UI
.shadow(s,s.ctx.view,shell,Theme.Radius.Surface,1,28,8,0.48,0.78,strength)return
end local ok,image=pcall(shadowMask)if not ok or not image then UI.shadow(s,s.
ctx.view,shell,Theme.Radius.Surface,nil,nil,nil,nil,nil,strength)return end s.
owner:Give(function()image:Destroy()end)local shadow=create(s.owner,'ImageLabel'
,s.ctx.view,function(v:ImageLabel)v.Name='WindowShadow'v.BackgroundTransparency=
1 v.ImageContent=Content.fromObject(image)v.ScaleType=Enum.ScaleType.Slice v.
SliceCenter=Rect.new(31,31,33,33)v.ZIndex=1 end)local function sync()shadow.
Position=shell.Position+UDim2.fromOffset(-18,-13)shadow.Size=shell.Size+UDim2.
fromOffset(36,36)end sync()s.owner:Give(shell:GetPropertyChangedSignal(
'Position'):Connect(sync))s.owner:Give(shell:GetPropertyChangedSignal('Size'):
Connect(sync))UI.paint(s,function(p)shadow.ImageTransparency=1-(1-p.
ShadowTransparency)*strength()end)end function UI.list(s:Scope__DARKLUA_TYPE_E,
parent:GuiObject,gap:number)return create(s.owner,'UIListLayout',parent,function
(l:UIListLayout)l.SortOrder=Enum.SortOrder.LayoutOrder l.Padding=UDim.new(0,gap)
end)end function UI.label(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,value:string,
muted:boolean,name:string?):TextLabel local label=create(s.owner,'TextLabel',
parent,function(l:TextLabel)l.Name=name or'Label'l.BackgroundTransparency=1 l.
Size=UDim2.new(1,0,0,20)l.Text=value l.TextXAlignment=Enum.TextXAlignment.Left l
.Font=Theme.Typography.Body l.FontFace=Theme.Typography.BodyFace l.TextSize=if
muted then Theme.Typography.CaptionSize else Theme.Typography.BodySize l.
TextTruncate=Enum.TextTruncate.AtEnd end)local applied:Color3?=nil UI.paint(s,
function(p)if applied and label.TextColor3~=applied then return end label.
TextColor3=if muted then p.TextSecondary else p.TextPrimary applied=label.
TextColor3 end)return label end function UI.wrap(l:TextLabel)l.TextTruncate=Enum
.TextTruncate.None l.TextWrapped=true l.AutomaticSize=Enum.AutomaticSize.Y local
lastWidth=l.AbsoluteSize.X l:GetPropertyChangedSignal('AbsoluteSize'):Connect(
function()local width=l.AbsoluteSize.X if width~=lastWidth then l.TextWrapped=
false l.TextWrapped=true end lastWidth=width end)end function UI.padText(s:
Scope__DARKLUA_TYPE_E,object:GuiObject,left:number,right:number)create(s.owner,
'UIPadding',object,function(p:UIPadding)p.PaddingLeft=UDim.new(0,left)p.
PaddingRight=UDim.new(0,right)end)end local function elevation(lightEdge:boolean
,edgeAlpha:number,faceAlpha:number,accent:boolean)local edge=if lightEdge then
Color3.new(1,1,1)else Color3.new()local face=if accent then Color3.new(1,1,1)
else edge local function opacity(alpha:number)return 1-alpha/255 end return{
color=ColorSequence.new({ColorSequenceKeypoint.new(0,edge),ColorSequenceKeypoint
.new(1/32,edge),ColorSequenceKeypoint.new(3/32,face),ColorSequenceKeypoint.new(1
,face)}),transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,opacity(
edgeAlpha)),NumberSequenceKeypoint.new(1/32,opacity(edgeAlpha)),
NumberSequenceKeypoint.new(3/32,opacity(faceAlpha)),NumberSequenceKeypoint.new(1
,opacity(faceAlpha))})}end local darkControl=elevation(true,0x18,0x12,false)
local lightControl=elevation(false,0x29,0xf,false)local darkAccent=elevation(
false,0x23,0x14,true)local lightAccent=elevation(false,0x66,0x14,true)function
UI.button(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,text:string,accent:boolean,
padLeft:number?,padRight:number?,borderOverride:((Palette__DARKLUA_TYPE_v)->
Color3?)?,checked:(()->boolean)?,active:(()->boolean)?):TextButton local b=
create(s.owner,'TextButton',parent,function(v:TextButton)v.Name=text v.
AutoButtonColor=false v.Text=text v.Font=Theme.Typography.Body v.FontFace=Theme.
Typography.BodyFace v.TextSize=Theme.Typography.BodySize v.Size=UDim2.new(1,0,0,
Theme.ControlHeight)v.BorderSizePixel=0 v.TextTruncate=Enum.TextTruncate.AtEnd
end)UI.padText(s,b,padLeft or 8,padRight or 8)UI.round(s,b,Theme.Radius.Control)
UI.focusRing(s,b,Theme.Radius.Control)local stroke=UI.hairline(s.owner,b,s.ctx.
scale)local edge=create(s.owner,'UIGradient',stroke,function(g:UIGradient)g.Name
='ButtonEdge'end)local animate,cancelAnimate=UI.tween(s,b)local hover,down=false
,false local lastPalette:Palette__DARKLUA_TYPE_v?=nil UI.onDisabled(s,function()
hover,down=false,false end)local function update(p:Palette__DARKLUA_TYPE_v,snap:
boolean?)local disabled=b.Interactable==false or not UI.isEnabled(s)local filled
=accent or(checked~=nil and checked())local highlighted=filled and not disabled
local color=if disabled then(if filled then p.AccentFillDisabled else p.
ControlFillDisabled)elseif s.surface then Theme.buttonFill(p,if s.surface==
'Dialog'then p.LayerFillAlt else p.FlyoutFillDefault,highlighted,hover,down)
elseif highlighted then(if down then p.AccentFillPressed elseif hover then p.
AccentFillHover else p.AccentFillDefault)else(if down then p.ControlFillPressed
elseif hover then p.ControlFillHover else p.ControlFillDefault)b.TextColor3=if
disabled then(if filled then p.TextOnAccentDisabled else p.TextDisabled)elseif
highlighted then(if down then p.TextOnAccentSecondary else p.TextOnAccent)elseif
down or(active and not active())then p.TextSecondary elseif p.IsContrast then p.
StrokeStrong else p.TextPrimary b.TextTransparency=0 local customBorder=if
borderOverride then borderOverride(p)else nil edge.Enabled=not p.IsContrast and
not disabled and not down and customBorder==nil if edge.Enabled then local brush
=if highlighted then(if p.IsDark then darkAccent else lightAccent)else(if p.
IsDark then darkControl else lightControl)edge.Rotation=if p.IsDark and not
highlighted then 90 else-90 edge.Color=brush.color edge.Transparency=brush.
transparency stroke.Color=Color3.new(1,1,1)stroke.Transparency=0 else stroke.
Color=customBorder or p.StrokeDefault stroke.Transparency=if highlighted or(
filled and not p.IsContrast)then 1 else 0 end if snap then cancelAnimate()b.
BackgroundColor3=color else animate({BackgroundColor3=color},if down then Theme.
Motion.Press else Theme.Motion.Hover)end end UI.paint(s,function(p)local snap=
lastPalette~=nil and lastPalette~=p lastPalette=p update(p,snap or(not hover and
not down))end)s.owner:Give(b:GetPropertyChangedSignal('Interactable'):Connect(
function()if b.Interactable==false then hover,down=false,false end update(UI.
palette(s),true)end))s.owner:Give(b.MouseEnter:Connect(function()if b.
Interactable==false then return end hover=true update(UI.palette(s))end))s.owner
:Give(b.MouseLeave:Connect(function()if b.Interactable==false then return end
hover,down=false,false update(UI.palette(s))end))s.owner:Give(b.MouseButton1Down
:Connect(function()if b.Interactable==false then return end down=true update(UI.
palette(s))end))s.owner:Give(b.MouseButton1Up:Connect(function()if b.
Interactable==false then return end down=false update(UI.palette(s))end))return
b end function UI.ghostButton(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,name:
string,size:UDim2,destructive:boolean?):(TextButton,(active:boolean,snap:boolean
?)->())local b=create(s.owner,'TextButton',parent,function(v:TextButton)v.Name=
name v.AutoButtonColor=false v.Text=''v.BackgroundTransparency=1 v.Size=size v.
BorderSizePixel=0 end)UI.round(s,b,Theme.Radius.Control)UI.focusRing(s,b,Theme.
Radius.Control)local animate,cancelAnimate=UI.tween(s,b)local hover,down,
selected=false,false,false UI.onDisabled(s,function()hover,down=false,false end)
local function update(p:Palette__DARKLUA_TYPE_v,snap:boolean?)local tertiary=if
selected then hover and not down else down local goalColor=if destructive then(
if down then p.ClosePressed else p.CloseHover)else(if tertiary then p.
SubtleFillPressed else p.SubtleFillHover)local goalTrans=if hover or down or
selected then(if destructive then 0 elseif tertiary then p.
SubtleFillPressedTransparency else p.SubtleFillHoverTransparency)else 1 if snap
then cancelAnimate()b.BackgroundColor3=goalColor b.BackgroundTransparency=
goalTrans else animate({BackgroundColor3=goalColor,BackgroundTransparency=
goalTrans},if down then Theme.Motion.Press else Theme.Motion.Hover)end end UI.
paint(s,function(p)update(p,true)end)s.owner:Give(b.MouseEnter:Connect(function(
)hover=true update(UI.palette(s))end))s.owner:Give(b.MouseLeave:Connect(function
()hover,down=false,false update(UI.palette(s))end))s.owner:Give(b.
MouseButton1Down:Connect(function()down=true update(UI.palette(s))end))s.owner:
Give(b.MouseButton1Up:Connect(function()down=false update(UI.palette(s))end))
return b,function(active:boolean,snap:boolean?)if selected~=active then selected
=active update(UI.palette(s),snap)end end end function UI.pointer(s:
Scope__DARKLUA_TYPE_E,b:GuiButton):(()->boolean,()->boolean)local hover,setHover
=Flux.signal(false)local down,setDown=Flux.signal(false)s.owner:Give(b.
MouseEnter:Connect(function()setHover(true)end))s.owner:Give(b.MouseLeave:
Connect(function()setHover(false)setDown(false)end))s.owner:Give(b.
MouseButton1Down:Connect(function()setDown(true)end))s.owner:Give(b.
MouseButton1Up:Connect(function()setDown(false)end))UI.onDisabled(s,function()
setHover(false)setDown(false)end)return hover,down end function UI.plainButton(s
:Scope__DARKLUA_TYPE_E,parent:GuiObject,name:string,size:UDim2):TextButton local
b=create(s.owner,'TextButton',parent,function(v:TextButton)v.Name=name v.
AutoButtonColor=false v.Text=''v.BackgroundTransparency=1 v.Size=size v.
BorderSizePixel=0 end)UI.round(s,b,Theme.Radius.Control)UI.focusRing(s,b,Theme.
Radius.Control)return b end function UI.checkBox(s:Scope__DARKLUA_TYPE_E,parent:
GuiObject,name:string,radius:number,checked:()->boolean,hover:()->boolean,down:(
)->boolean):Frame local box=UI.frame(s,parent,name,UDim2.fromOffset(20,20))box.
BackgroundTransparency=0 UI.round(s,box,radius)local border=UI.hairline(s.owner,
box,s.ctx.scale)local mark=UI.glyph(s,box,'check',4,4,function(p)return if down(
)then p.TextOnAccentSecondary else p.TextOnAccent end,12)mark.Name='CheckGlyph'
UI.paint(s,function(p)local on=checked()box.BackgroundColor3=if on then(if down(
)then p.AccentFillPressed elseif hover()then p.AccentFillHover else p.
AccentFillDefault)else(if down()then p.ControlAltPressed elseif hover()then p.
ControlAltHover else p.ControlAlt)border.Color=if on then box.BackgroundColor3
elseif down()then p.StrokeStrongDisabled else p.StrokeStrong mark.Visible=on end
)return box end function UI.pressChevron(s:Scope__DARKLUA_TYPE_E,button:
GuiButton,chevron:GuiObject)local rest=chevron.Position local move=UI.tween(s,
chevron)local function to(offset:number)move({Position=rest+UDim2.fromOffset(0,
offset)},Theme.Motion.Control)end s.owner:Give(button.MouseButton1Down:Connect(
function()to(2)end))s.owner:Give(button.MouseButton1Up:Connect(function()to(0)
end))s.owner:Give(button.MouseLeave:Connect(function()to(0)end))end function UI.
commandButton(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,name:string,title:string,
icon:string?,iconOnly:boolean?,initial:{Disabled:boolean?,Checked:boolean?,
Tooltip:string?}):CommandButton__DARKLUA_TYPE_H local hasIcon=icon~=nil and icon
~=''local compact=hasIcon and iconOnly==true local textSize=Theme.Typography.
CaptionSize local width=if compact then 36 else(if hasIcon then 30 else 10)+UI.
textWidth(title,textSize)+12 local enabled,writeEnabled=Flux.signal(initial.
Disabled~=true)local checked,writeChecked=Flux.signal(initial.Checked==true)
local button=UI.ghostButton(s,parent,name,UDim2.fromOffset(width,36))local hover
,down=UI.pointer(s,button)local plate=UI.frame(s,button,'CheckedPlate',UDim2.
fromScale(1,1))plate.BackgroundTransparency=0 UI.round(s,plate,Theme.Radius.
Control)local function ink(p:Palette__DARKLUA_TYPE_v):Color3 if not enabled()
then return if checked()then p.TextOnAccentDisabled else p.TextDisabled elseif
checked()then return if down()then p.TextOnAccentSecondary else p.TextOnAccent
end return if down()then p.TextSecondary else p.TextPrimary end UI.icon(s,button
,icon,if compact then 10 else 8,10,ink,16)local label:TextLabel?=nil if not
compact then local text=UI.label(s,button,title,false)text.TextSize=textSize
text.Position=UDim2.fromOffset(if hasIcon then 30 else 10,0)text.Size=UDim2.new(
1,if hasIcon then-38 else-20,1,0)label=text end UI.paint(s,function(p)plate.
BackgroundColor3=if not enabled()then p.AccentFillDisabled elseif down()then p.
AccentFillPressed elseif hover()then p.AccentFillHover else p.AccentFillDefault
plate.Visible=checked()if label then label.TextColor3=ink(p)end button.
Interactable=enabled()button.Selectable=enabled()if not enabled()then button.
BackgroundTransparency=1 end end)local tip=initial.Tooltip or(if compact then
title else nil)if tip then UI.tooltip(s,button,tip)end return{button=button,
width=width,isEnabled=enabled,setEnabled=writeEnabled,isChecked=checked,
setChecked=writeChecked}end function UI.underline(s:Scope__DARKLUA_TYPE_E,shell:
Frame):(Palette__DARKLUA_TYPE_v,boolean,boolean,boolean?)->()local strip=UI.
frame(s,shell,'Focus',UDim2.new())strip.AnchorPoint=Vector2.new(0,1)strip.
Position=UDim2.fromScale(0,1)strip.ClipsDescendants=true local edge=UI.frame(s,
strip,'FocusEdge',UDim2.new(1,0,0,Theme.Radius.Control*4))edge.AnchorPoint=
Vector2.new(0,1)edge.Position=UDim2.fromScale(0,1)edge.BackgroundTransparency=0
UI.round(s,edge,Theme.Radius.Control)local grow,stopGrow=UI.tween(s,strip)local
tint,stopTint=UI.tween(s,edge)local thick=false local function thickness():UDim2
local scale=s.ctx.scale()local height=if shell.AbsoluteSize.Y>0 then shell.
AbsoluteSize.Y else Theme.ControlHeight*scale local pixels=if thick then math.
max(2,math.round(2*scale))else Theme.StrokeWidth return UDim2.fromScale(1,pixels
/height)end s.owner:Give(shell:GetPropertyChangedSignal('AbsoluteSize'):Connect(
function()stopGrow()strip.Size=thickness()end))return function(p:
Palette__DARKLUA_TYPE_v,focused:boolean,visible:boolean,snap:boolean?)strip.
Visible=visible thick=focused local color=if focused then(if p.IsContrast then p
.FocusStroke else p.AccentFillDefault)else p.StrokeStrong local size=thickness()
if snap then stopGrow()stopTint()strip.Size=size edge.BackgroundColor3=color
else grow({Size=size},Theme.Motion.Control)tint({BackgroundColor3=color},Theme.
Motion.Control)end end end function UI.field(s:Scope__DARKLUA_TYPE_E,parent:
GuiObject,placeholder:string,leftPad:number?,clearable:boolean?,numberName:
string?,trailingIcon:string?,backing:((Palette__DARKLUA_TYPE_v)->Color3)?,active
:(()->boolean)?):(TextBox,Frame)local shell=UI.frame(s,parent,'Field',UDim2.new(
1,0,0,Theme.ControlHeight))local stroke=UI.surface(s,shell,Theme.Radius.Control)
local box=create(s.owner,'TextBox',shell,function(b:TextBox)b.Name=numberName or
'Input'b.BackgroundTransparency=1 b.Text=''b.PlaceholderText=placeholder b.
ClearTextOnFocus=false b.Font=Theme.Typography.Body b.FontFace=Theme.Typography.
BodyFace b.TextSize=Theme.Typography.BodySize b.TextXAlignment=Enum.
TextXAlignment.Left b.Size=UDim2.fromScale(1,1)b.BorderSizePixel=0 b.
ClipsDescendants=true end)UI.padText(s,box,leftPad or 11,if numberName then 3
else 7)local reserved=if trailingIcon then 32 else 0 if trailingIcon then local
icon=UI.glyph(s,shell,trailingIcon,0,0,function(p)return p.TextSecondary end,12)
icon.AnchorPoint=Vector2.new(0.5,0.5)icon.Position=UDim2.new(1,-17,0.5,0)icon.
ZIndex=2 box.Size=UDim2.new(1,-reserved,1,0)end local underline=UI.underline(s,
shell)local tint,cancelTint=UI.tween(s,shell)local focused,hover=false,false UI.
onDisabled(s,function()hover=false end)local clear:TextButton?=nil local
function showClear()if clear then local visible=box.Text~=''and(focused or hover
or input.TouchEnabled==true)clear.Visible=visible box.Size=UDim2.new(1,-reserved
-(if visible then 30 else 0),1,0)end end if clearable then local button=UI.
ghostButton(s,shell,'ClearText',UDim2.fromOffset(26,24))button.AnchorPoint=
Vector2.new(1,0.5)button.Position=UDim2.new(1,-4-reserved,0.5,0)button.ZIndex=2
UI.glyph(s,button,'close',7,6,function(p)return p.TextSecondary end,12)UI.
tooltip(s,button,'Clear')clear=button s.owner:Give(box:GetPropertyChangedSignal(
'Text'):Connect(showClear))s.owner:Give(button.Activated:Connect(function()box.
Text=''box:CaptureFocus()end))end local function paintFocus(p:
Palette__DARKLUA_TYPE_v,snap:boolean?)showClear()local disabled=box.Interactable
==false or not UI.isEnabled(s)local visible=numberName==nil or focused or hover
if numberName then shell.BackgroundTransparency=if visible then 0 else 1 stroke.
Enabled=visible end box.TextColor3=if disabled then p.TextDisabled elseif
visible then p.TextPrimary elseif active and not active()then p.TextDisabled
else p.TextSecondary box.PlaceholderColor3=if disabled then p.TextDisabled else
p.TextSecondary local fill=if disabled then p.ControlFillDisabled elseif focused
then p.ControlFillFocused elseif backing then Theme.buttonFill(p,backing(p),
false,hover,false)elseif hover then p.ControlFillHover else p.ControlFillDefault
if snap then cancelTint()shell.BackgroundColor3=fill else tint({BackgroundColor3
=fill},Theme.Motion.Hover)end underline(p,focused,visible and not disabled,snap)
end s.owner:Give(shell.MouseEnter:Connect(function()hover=true paintFocus(UI.
palette(s))end))s.owner:Give(shell.MouseLeave:Connect(function()hover=false
paintFocus(UI.palette(s))end))s.owner:Give(box.Focused:Connect(function()focused
=true paintFocus(UI.palette(s))end))s.owner:Give(box.FocusLost:Connect(function(
)focused=false paintFocus(UI.palette(s))end))s.owner:Give(box:
GetPropertyChangedSignal('Interactable'):Connect(function()paintFocus(UI.
palette(s),true)end))UI.paint(s,function(p)paintFocus(p,true)end)return box,
shell end function UI.sliderNumber(s:Scope__DARKLUA_TYPE_E,host:GuiObject,name:
string,digits:number,read:()->number,commit:(number)->(),active:(()->boolean)?):
Frame local box,shell=UI.field(s,host,'',3,false,name,nil,nil,active)box.
TextXAlignment=Enum.TextXAlignment.Center box.TextSize=Theme.Typography.
CaptionSize local fmt='%.'..digits..'f'local function refresh()box.Text=string.
format(fmt,read())end Flux.effect(s.owner,refresh)s.owner:Give(box.Focused:
Connect(function()box.CursorPosition=#box.Text+1 box.SelectionStart=1 task.
defer(function()if not s.owner:IsDestroyed()and box:IsFocused()then box.
CursorPosition=#box.Text+1 box.SelectionStart=1 end end)end))s.owner:Give(box.
FocusLost:Connect(function(_,key)if s.owner:IsDestroyed()then return end local n
=tonumber(box.Text)if n and math.abs(n)<math.huge and not(key and key.KeyCode==
Enum.KeyCode.Escape)then commit(n)end if not s.owner:IsDestroyed()then refresh()
end end))return shell end local images:{[string]:{image:EditableImage,count:
number}}={}local editableUnavailable=false local variants:{[string]:{from:string
,bold:boolean?}}={checkBold={from='check',bold=true},closeBold={from='close',
bold=true},up={from='down'}}local function decode(mask:string,variant:{from:
string,bold:boolean?}?):EditableImage?local pixels=buffer.create(40*40*4)buffer.
fill(pixels,0,255)local offset=3 for i=1,#mask,2 do local run=assert(tonumber(
mask:sub(i,i+1),16))for _=0,math.floor(run/16)do buffer.writeu8(pixels,offset,(
run%16)*17)offset+=4 end end if variant then local source=pixels pixels=buffer.
create(40*40*4)for y=0,39 do buffer.copy(pixels,y*160,source,(if variant.bold
then y else 39-y)*160,160)end if variant.bold then for y=1,38 do for x=1,38 do
local at=(y*40+x)*4+3 buffer.writeu8(pixels,at,math.max(buffer.readu8(source,at)
,buffer.readu8(source,at-4),buffer.readu8(source,at+4),buffer.readu8(source,at-
160),buffer.readu8(source,at+160)))end end end end local size=Vector2.new(40,40)
local image=game:GetService('AssetService'):CreateEditableImage({Size=size})if
image then image:WritePixelsBuffer(Vector2.zero,size,pixels)end return image end
local iconAliases:{[string]:string}={user='person',earth='globe',world='globe'}
local function resolveGlyphName(name:string):string local key=name:match(
'^vitra:(.+)$')or name return iconAliases[key]or key end function UI.filledGlyph
(name:string):string?local key=resolveGlyphName(name)..'Filled'return if masks[
key]then key else nil end function UI.isGlyphName(name:string):boolean local key
=resolveGlyphName(name)return masks[key]~=nil or variants[key]~=nil or key==
'infoMark'or key=='warningMark'or key=='star'or key=='starFilled'or key=='bug'or
key=='sword'or key=='wind'end function UI.isImageIcon(icon:string):boolean
return icon:sub(1,13)=='rbxassetid://'or icon:sub(1,11)=='rbxthumb://'or icon:
sub(1,11)=='rbxasset://'or icon:sub(1,7)=='http://'or icon:sub(1,8)=='https://'
end local inkScale:{[string]:number}={add=1.08,check=0.96,checkBold=0.96,
checkFilled=0.96,chevronLeft=1.15,chevronRight=1.15,close=1.15,closeBold=1.15,
down=1.1,eye=1.21,eyeOff=1.21,info=1.17,infoMark=1,more=1.2,search=1.17,settings
=1.18,settingsFilled=1.18,up=1.1,warningMark=1}local function fluent(s:
Scope__DARKLUA_TYPE_E,root:Frame,name:string,color:((Palette__DARKLUA_TYPE_v)->
Color3)?):boolean if editableUnavailable then return false end local variant=
variants[name]local mask=masks[if variant then variant.from else name]if not
mask then return false end local entry=images[name]if not entry then local ok,
image=pcall(decode,mask,variant)if not ok or not image then editableUnavailable=
true return false end entry={image=image,count=0}images[name]=entry end entry.
count+=1 s.owner:Give(function()entry.count-=1 if entry.count==0 then images[
name]=nil entry.image:Destroy()end end)local icon=create(s.owner,'ImageLabel',
root,function(label:ImageLabel)label.Name='FluentIcon'label.Size=UDim2.
fromScale(1,1)label.BackgroundTransparency=1 label.ScaleType=Enum.ScaleType.Fit
label.ImageContent=Content.fromObject(entry.image)end)UI.paint(s,function(p)icon
.ImageColor3=if color then color(p)else p.TextPrimary end)return true end
function UI.glyph(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,name:string,x:number,
y:number,colorOverride:((Palette__DARKLUA_TYPE_v)->Color3)?,sizePx:number?):
Frame name=resolveGlyphName(name)local size=sizePx or 20 local glyph=UI.frame(s,
parent,'Glyph',UDim2.fromOffset(size,size))glyph.Position=UDim2.fromOffset(x,y)
local dim=size+2*math.round(size*((inkScale[name]or 1.25)-1)/2)local k=dim/20
local root=UI.frame(s,glyph,'Ink',UDim2.fromScale(dim/size,dim/size))root.
AnchorPoint=Vector2.new(0.5,0.5)root.Position=UDim2.fromScale(0.5,0.5)if fluent(
s,root,name,colorOverride)then return glyph end if name~='starFilled'then name=
name:gsub('Filled$','')end if name=='star'or name=='starFilled'then local
fallback=UI.label(s,root,utf8.char(if name=='star'then 0x2606 else 0x2605),false
)fallback.TextSize=dim fallback.Size=UDim2.fromScale(1,1)fallback.TextXAlignment
=Enum.TextXAlignment.Center if colorOverride then UI.paint(s,function(p)fallback
.TextColor3=colorOverride(p)end)end return glyph end local strokes:{UIStroke}={}
local fills:{Frame}={}local strokeThickness=math.max(1.25,1.35*k)local function
box(px:number,py:number,w:number,h:number,r:number|'Pill')local f=UI.frame(s,
root,'Outline',UDim2.fromOffset(math.round(w*k),math.round(h*k)))f.Position=
UDim2.fromOffset(math.round(px*k),math.round(py*k))UI.round(s,f,if r=='Pill'then
'Pill'else math.max(1,math.round(r*k)))local stroke=create(s.owner,'UIStroke',f,
function(l:UIStroke)l.ApplyStrokeMode=Enum.ApplyStrokeMode.Border l.Thickness=
strokeThickness end)table.insert(strokes,stroke)return f end local function
solid(px:number,py:number,w:number,h:number,r:number|'Pill')local f=UI.frame(s,
root,'Fill',UDim2.fromOffset(math.max(1,math.round(w*k)),math.max(1,math.round(h
*k))))f.Position=UDim2.fromOffset(math.round(px*k),math.round(py*k))f.
BackgroundTransparency=0 UI.round(s,f,if r=='Pill'then'Pill'else r*k)table.
insert(fills,f)return f end local function hline(x1:number,x2:number,py:number,t
:number?)local thickness=math.max(1.25,(t or 1.4)*k)local f=UI.frame(s,root,
'Path',UDim2.new((x2-x1)/20,0,thickness/dim,0))f.Position=UDim2.fromScale(x1/20,
py/20)f.BackgroundTransparency=0 UI.round(s,f,'Pill')table.insert(fills,f)return
f end local function vline(px:number,y1:number,y2:number,t:number?)local
thickness=math.max(1.25,(t or 1.4)*k)local f=UI.frame(s,root,'Path',UDim2.new(
thickness/dim,0,(y2-y1)/20,0))f.Position=UDim2.fromScale(px/20,y1/20)f.
BackgroundTransparency=0 UI.round(s,f,'Pill')table.insert(fills,f)return f end
local function line(x1:number,y1:number,x2:number,y2:number,t:number?)local dx,
dy=(x2-x1)*k,(y2-y1)*k local thickness=math.max(1.25,(t or 1.4)*k)local len=math
.sqrt(dx*dx+dy*dy)+thickness*0.4 local f=UI.frame(s,root,'Path',UDim2.fromScale(
len/dim,thickness/dim))f.AnchorPoint=Vector2.new(0.5,0.5)f.Position=UDim2.
fromScale((x1+x2)*0.5/20,(y1+y2)*0.5/20)f.Rotation=math.deg(math.atan2(dy,dx))f.
BackgroundTransparency=0 UI.round(s,f,'Pill')table.insert(fills,f)return f end
if name=='calendar'then box(2,4,16,14,2)hline(2,18,8)vline(6,2,6)vline(14,2,6)
elseif name=='clock'then box(2,2,16,16,'Pill')line(10,5,10,10)line(10,10,14,12)
elseif name=='settings'then box(4,4,12,12,'Pill')box(8,8,4,4,'Pill')for i=0,7 do
local angle=i*math.pi/4 local dx,dy=math.cos(angle),math.sin(angle)line(10+dx*6,
10+dy*6,10+dx*8.5,10+dy*8.5,2.5)end elseif name=='person'then box(6,2,8,8,'Pill'
)box(3,12,14,7,4)elseif name=='edit'then line(4,14,14,4,1.3)line(14,4,17,7,1.3)
line(17,7,7,17,1.3)line(7,17,3,18,1.3)line(3,18,4,14,1.3)line(12,6,15,9,1.2)
elseif name=='people'then box(3,2,7,7,'Pill')box(1,11,11,6,3)box(12,4,5,5,'Pill'
)box(13,11,5,5,2)elseif name=='music'then solid(1,13,6,5,'Pill')solid(12,11,6,5,
'Pill')vline(5.5,5,15)vline(16.5,3,13)line(6,5,17,3,2)elseif name=='volume'then
hline(2,5,7)hline(2,5,12)vline(2,7,13)line(5,7.5,10,3.5)line(5,12.5,10,16.5)
line(10,3.5,10,16.5)for _,radius in{4,7}do local wx,wy=11+radius*0.8,10-radius*
0.6 for step=-1,2 do local angle=step*0.322 local nx,ny=11+radius*math.cos(angle
),10+radius*math.sin(angle)line(wx,wy,nx,ny)wx,wy=nx,ny end end elseif name==
'globe'then box(2,2,16,16,'Pill')box(6.5,2,7,16,'Pill')hline(2,18,9.5,1.3)elseif
name=='keyboard'then box(1.5,4,17,12,2)for row=0,1 do for col=0,4 do solid(3.5+
col*3,6+row*3,1.5,1.5,0.5)end end hline(6,14,12.5)elseif name=='brush'then line(
7,11,15,2)line(15,2,18,5)line(18,5,9,13)line(7,11,9,13)line(11,7,13,9)line(7,11,
4,12)line(4,12,2,18)line(2,18,8,16)line(8,16,9,13)elseif name=='bell'then line(3
,14,5,11)line(5,11,5,7)line(5,7,6.5,4)line(6.5,4,10,2.5)line(10,2.5,13.5,4)line(
13.5,4,15,7)line(15,7,15,11)line(15,11,17,14)line(3,14,17,14)line(8,17,10,18)
line(10,18,12,17)elseif name=='monitor'then box(1.5,3,17,11,2)vline(10-(math.
max(1.25,1.5*k)/k)*0.5,14,17,1.5)hline(6,14,17,1.5)elseif name=='down'then line(
5,8,10,13,1.5)line(10,13,15,8,1.5)elseif name=='up'then line(5,13,10,8,1.5)line(
10,8,15,13,1.5)elseif name=='chevronRight'then line(8,5,13,10,1.5)line(13,10,8,
15,1.5)elseif name=='chevronLeft'then line(12,5,7,10,1.5)line(7,10,12,15,1.5)
elseif name=='more'then solid(3,8.5,3,3,'Pill')solid(8.5,8.5,3,3,'Pill')solid(14
,8.5,3,3,'Pill')elseif name=='lightbulb'then box(5,2,10,10,'Pill')hline(7,13,14)
hline(8,12,17)elseif name=='grid'then box(3,3,6,6,1)box(11,3,6,6,1)box(3,11,6,6,
1)box(11,11,6,6,1)elseif name=='list'then solid(3,4.5,2.5,2.5,'Pill')solid(3,9,
2.5,2.5,'Pill')solid(3,13.5,2.5,2.5,'Pill')hline(8,17,5)hline(8,17,9.5)hline(8,
17,14)elseif name=='eye'then box(2,6,16,8,'Pill')solid(8,8,4,4,'Pill')elseif
name=='eyeOff'then box(2,6,16,8,'Pill')solid(8,8,4,4,'Pill')line(3,17,17,3,1.5)
elseif name=='search'then box(3,3,11,11,'Pill')line(12.5,12.5,17.5,17.5,1.6)
elseif name=='check'then line(4.5,10.5,8.5,14.5,1.9)line(8.5,14.5,16,6,1.9)
elseif name=='close'or name=='closeBold'then local weight=if name=='close'then
1.4 else 2.4 line(5,5,15,15,weight)line(15,5,5,15,weight)elseif name=='minimize'
then hline(5,15,10,1.4)elseif name=='infoMark'or name=='warningMark'then local
flip=name=='warningMark'local dot=UI.frame(s,root,'Fill',UDim2.fromScale(2.2/20,
2.2/20))dot.AnchorPoint=Vector2.new(0.5,0.5)dot.Position=UDim2.fromScale(0.5,(if
flip then 14.4 else 5.6)/20)dot.BackgroundTransparency=0 UI.round(s,dot,'Pill')
table.insert(fills,dot)local stem=UI.frame(s,root,'Path',UDim2.fromScale(math.
max(1.25,2*k)/dim,6.4/20))stem.AnchorPoint=Vector2.new(0.5,0)stem.Position=UDim2
.fromScale(0.5,(if flip then 4.8 else 8.8)/20)stem.BackgroundTransparency=0 UI.
round(s,stem,'Pill')table.insert(fills,stem)elseif name=='warning'then line(10,2
,1.5,17,1.8)line(1.5,17,18.5,17,1.8)line(18.5,17,10,2,1.8)solid(9,7,2,5,'Pill')
solid(9,13,2,2,'Pill')elseif name=='menu'then hline(3,17,4.5,1.6)hline(3,17,9.5,
1.6)hline(3,17,14.5,1.6)elseif name=='bug'then box(5.5,6.5,9,10.5,'Pill')box(7.5
,3,5,4,'Pill')hline(2,5.5,9.5,1.3)hline(14.5,18,9.5,1.3)hline(2,5.5,13.5,1.3)
hline(14.5,18,13.5,1.3)vline(9.3,8.5,16,1.2)elseif name=='sword'then line(15.5,
3.5,6.5,12.5,1.6)line(13.5,3.5,16.5,3.5,1.5)line(16.5,3.5,16.5,6.5,1.5)line(5,
10.5,9.5,15,1.6)line(3.5,16.5,7,13,1.8)elseif name=='wind'then hline(2,14,6.5,
1.5)box(12.5,3.5,4,4,'Pill')hline(2,17,10.5,1.5)hline(2,12,14.5,1.5)box(10.5,
13.5,4,4,'Pill')else box(2,2,16,16,'Pill')solid(9,6,2,2,'Pill')vline(9,9.5,14.5,
1.8)end UI.paint(s,function(p)local color=if colorOverride then colorOverride(p)
else p.TextPrimary for _,st in strokes do st.Color=color end for _,fl in fills
do fl.BackgroundColor3=color end end)return glyph end function UI.icon(s:
Scope__DARKLUA_TYPE_E,parent:GuiObject,icon:string?,x:number,y:number,
colorOverride:((Palette__DARKLUA_TYPE_v)->Color3)?,sizePx:number?):GuiObject?if
not icon or icon==''then return nil end if icon:sub(1,6)=='vitra:'then return UI
.glyph(s,parent,icon:sub(7),x,y,colorOverride,sizePx)end if UI.isImageIcon(icon)
then local dim=sizePx or 18 local image=create(s.owner,'ImageLabel',parent,
function(i:ImageLabel)i.Name='Icon'i.BackgroundTransparency=1 i.Position=UDim2.
fromOffset(x,y)i.Size=UDim2.fromOffset(dim,dim)i.ScaleType=Enum.ScaleType.Fit i.
Image=icon end)UI.paint(s,function(p)image.ImageColor3=if colorOverride then
colorOverride(p)else p.TextPrimary end)return image end return UI.glyph(s,parent
,icon,x,y,colorOverride,sizePx)end function UI.rowSelection(s:
Scope__DARKLUA_TYPE_E,row:TextButton,select:(boolean,boolean?)->())local plate=
UI.frame(s,row,'AlternatingRow',UDim2.fromScale(1,1))UI.round(s,plate,Theme.
Radius.Control)local mark=UI.frame(s,row,'Indicator',UDim2.fromOffset(3,16))mark
.AnchorPoint=Vector2.new(0,0.5)mark.Position=UDim2.fromScale(0,0.5)mark.
BackgroundTransparency=0 mark.Visible=false UI.round(s,mark,'Pill')local stretch
,stopStretch=UI.tween(s,mark)local function press(down:boolean)if mark.Visible
then stretch({Size=UDim2.fromOffset(3,if down then 10 else 16)},Theme.Motion.
Press)end end s.owner:Give(row.MouseButton1Down:Connect(function()press(true)end
))s.owner:Give(row.MouseButton1Up:Connect(function()press(false)end))s.owner:
Give(row.MouseLeave:Connect(function()press(false)end))return function(active:
boolean,alternating:boolean,snap:boolean)local p=UI.palette(s)plate.
BackgroundColor3=p.SubtleFillPressed plate.BackgroundTransparency=if alternating
and not active then p.SubtleFillPressedTransparency else 1 mark.BackgroundColor3
=p.AccentFillDefault select(active,snap)if snap then stopStretch()mark.Size=
UDim2.fromOffset(3,16)elseif active and not mark.Visible then mark.Size=UDim2.
fromOffset(3,8)stretch({Size=UDim2.fromOffset(3,16)},Theme.Motion.Control)end
mark.Visible=active end end function UI.cardDivider(s:Scope__DARKLUA_TYPE_E,row:
Frame,name:string,bleed:(()->(number,number))?):Frame local line=UI.frame(s,row,
name,UDim2.new(1,0,0,0))line.BackgroundTransparency=0 UI.paint(s,function(p)line
.BackgroundColor3=p.Divider end)local lastH,lastLeft,lastRight=-1,-1,-1 local
function thickness()local h=row.AbsoluteSize.Y local left,right=0,0 if bleed
then left,right=bleed()end if h>0 and(h~=lastH or left~=lastLeft or right~=
lastRight)then lastH,lastLeft,lastRight=h,left,right line.Position=UDim2.
fromOffset(-left,0)line.Size=UDim2.new(1,left+right,Theme.StrokeWidth/h,0)end
end Flux.effect(s.owner,thickness)s.owner:Give(row:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(thickness))return line end function UI.columns(width:
number,icon:boolean):(number,number)if width<350 then return 16,if icon then 52
else 16 end return 18,if icon then 58 else 16 end function UI.card(s:
Scope__DARKLUA_TYPE_E,row:Frame)UI.round(s,row,Theme.Radius.Control)row.
BackgroundTransparency=0 local border=UI.frame(s,row,'CardBorder',UDim2.
fromScale(1,1))border.ZIndex=2 UI.round(s,border,Theme.Radius.Control)local
stroke=UI.hairline(s.owner,border,s.ctx.scale)UI.paint(s,function(p)row.
BackgroundColor3=p.CardFillDefault stroke.Color=p.CardStroke end)end function UI
.row(parent:Scope__DARKLUA_TYPE_E,title:string,height:number,icon:string?,
description:string?,inlineControl:boolean?,inlineWidth:number?,bare:boolean?,
beside:((number)->number)?,header:boolean?):Scope__DARKLUA_TYPE_E local s=UI.
child(parent)local around=parent.enabled local ownEnabled,setOwnEnabled=Flux.
signal(true)local function enabled():boolean return ownEnabled()and(around==nil
or around())end s.enabled=enabled local row=UI.frame(s,parent.host,title,UDim2.
new(1,0,0,height))row.Visible=true local isInline=inlineControl==true or height
==56 if parent.cards and not bare then UI.card(s,row)end local rowMinimum=if
header or(parent.cards and not bare)then Theme.Row.Card else Theme.Row.Item s.
height=rowMinimum s.bleed=parent.bleed local dividers=parent.dividers local
function refreshDividers()if not dividers then return end local seen=false for _
,entry in dividers do if entry.row.Visible~=false then if entry.line.Visible~=
seen then entry.line.Visible=seen end seen=true elseif entry.line.Visible then
entry.line.Visible=false end end end if dividers then local divider=UI.
cardDivider(s,row,'Divider',parent.bleed)local hasPrior=false for i=#dividers,1,
-1 do if dividers[i].row.Visible~=false then hasPrior=true break end end divider
.Visible=hasPrior local entry:DividerEntry__DARKLUA_TYPE_A={row=row,line=divider
}table.insert(dividers,entry)s.owner:Give(function()if parent.owner:IsDestroyed(
)then return end local i=table.find(dividers,entry)if i then table.remove(
dividers,i)end refreshDividers()end)end if dividers or parent.cards then parent.
lastRow={setVisible=function(visible:boolean)if s.owner:IsDestroyed()or row.
Visible==visible then return end if not visible and s.ctx.popupAnchor and s.ctx.
popupAnchor:IsDescendantOf(row)then UI.dismiss(s.ctx)end row.Visible=visible
refreshDividers()end,isVisible=function():boolean return not s.owner:
IsDestroyed()and row.Visible~=false end,setEnabled=function(value:boolean)if s.
owner:IsDestroyed()or ownEnabled()==value then return end if not value then if s
.ctx.popupAnchor and s.ctx.popupAnchor:IsDescendantOf(row)then UI.dismiss(s.ctx)
end local box=input:GetFocusedTextBox()if box and box:IsDescendantOf(row)then
box:ReleaseFocus()end local selected=guiService.SelectedObject if selected and
selected:IsDescendantOf(row)then guiService.SelectedObject=nil end end row.
Interactable=value setOwnEnabled(value)end,isEnabled=function():boolean return
not s.owner:IsDestroyed()and enabled()end}end s.host=row parent.lastControl=s s.
ctx.sequence+=1 row.LayoutOrder=s.ctx.sequence if height>0 then local label=UI.
label(s,row,title,false)local detail=if description and description~=''then UI.
label(s,row,description,true)else nil local glyph=UI.icon(s,row,icon,16,20,nil,
20)local lastW,lastScale,lastRowH=-1,-1,-1 local revision=-1 local lastLabelW,
lastLabelText,lastLabelExtra=-1,'',0 local lastMeasureW,lastMeasureText,
lastExtra=-1,'',0 local function layout()local sc=s.ctx.scale()local w=row.
AbsoluteSize.X/sc local nextRevision=if s.ctx.textRevision then s.ctx.
textRevision()else 0 if nextRevision~=revision then revision=nextRevision lastW,
lastLabelW,lastMeasureW=-1,-1,-1 end local labelText=label.Text local detailText
=if detail then detail.Text else''if w==lastW and sc==lastScale and labelText==
lastLabelText and detailText==lastMeasureText then return end lastW,lastScale=w,
sc local narrow=w<350 and not isInline local iconX,left=UI.columns(w,glyph~=nil
and w>=235)local below=isInline and inlineWidth==nil and w<350 and detail~=nil
local trailingW=if isInline then(inlineWidth or 104)else math.min(220,math.
floor(w*0.45))+32 local labelOffset=-left-(if narrow then 16 else trailingW)-(if
beside then beside(w)else 0)local labelWidth=math.max(1,math.floor(w+labelOffset
)-2)if labelWidth~=lastLabelW or labelText~=lastLabelText then local lMeasured=
UI.measure(labelText,label.TextSize,label.FontFace,Vector2.new(labelWidth,10000)
)lastLabelExtra=math.max(0,math.ceil(lMeasured.Y)+2-20)lastLabelW=labelWidth
lastLabelText=labelText end local labelExtra=lastLabelExtra if labelExtra>0 then
label.TextWrapped=true label.TextTruncate=Enum.TextTruncate.None else label.
TextWrapped=false label.TextTruncate=Enum.TextTruncate.AtEnd end label.Size=
UDim2.new(1,labelOffset,0,20+labelExtra)local extra=0 if detail then local inset
=if below then-32 else labelOffset local width=math.max(1,math.floor(w+inset)-2)
if width~=lastMeasureW or detailText~=lastMeasureText then local measured=UI.
measure(detailText,detail.TextSize,detail.FontFace,Vector2.new(width,10000))
lastExtra=math.max(0,math.ceil(measured.Y)+4-20)lastMeasureW=width
lastMeasureText=detailText end extra=lastExtra detail.Size=UDim2.new(1,inset,0,
20+extra)else lastMeasureText=detailText end local rowH=(if narrow then(if
detail then 98 else 78)elseif below then 76 else math.max(rowMinimum,if detail
then 56 else 0))+labelExtra+extra+(if narrow and UI.isTouchOnly()then 6 else 0)
if glyph then glyph.Visible=w>=235 glyph.Position=UDim2.fromOffset(iconX,if
narrow then 11 elseif below then 20 else math.round((rowH-20)/2))end if narrow
then label.Position=UDim2.fromOffset(left,10)if detail then detail.Position=
UDim2.fromOffset(left,30+labelExtra)end elseif below then label.Position=UDim2.
fromOffset(left,19)if detail then detail.Position=UDim2.fromOffset(16,46+
labelExtra)end elseif detail then local blockH=38+labelExtra+extra local topY=
math.max(9,math.round((rowH-blockH)/2))label.Position=UDim2.fromOffset(left,topY
)detail.Position=UDim2.fromOffset(left,topY+18+labelExtra)else label.Position=
UDim2.fromOffset(left,math.round((rowH-(20+labelExtra))/2))end if rowH~=lastRowH
then lastRowH=rowH row.Size=UDim2.new(1,0,0,rowH)end end if detail then detail.
TextWrapped=true detail.TextTruncate=Enum.TextTruncate.None end Flux.effect(s.
owner,layout)s.owner:Give(row:GetPropertyChangedSignal('AbsoluteSize'):Connect(
layout))end return s end function UI.trailing(s:Scope__DARKLUA_TYPE_E,v:
GuiObject,preferredWidth:((number,boolean)->number)?,inset:number?,beside:((
number)->number)?):()->()local lastW,lastScale,lastRowH=-1,-1,-1 local function
layout()local sc=s.ctx.scale()local w=s.host.AbsoluteSize.X/sc local rowH=s.host
.Size.Y.Offset if w==lastW and sc==lastScale and rowH==lastRowH then return end
lastW,lastScale,lastRowH=w,sc,rowH local narrow=w<350 local maxW=if narrow then
math.max(1,w-32)else math.min(220,math.floor(w*0.45))local width=if
preferredWidth then math.clamp(preferredWidth(maxW,narrow),math.min(48,maxW),
maxW)else maxW local controlH=UI.controlHeight()v.Size=UDim2.fromOffset(width,
controlH)v.Position=UDim2.new(1,-width-(inset or 16)-(if beside and not narrow
then beside(w)else 0),0,if narrow then math.max(10,rowH-(controlH+10))else math.
round((rowH-controlH)/2))end Flux.effect(s.owner,layout)s.owner:Give(s.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))s.owner:Give(s.host:
GetPropertyChangedSignal('Size'):Connect(layout))return layout end function UI.
adaptiveScroll(s:Scope__DARKLUA_TYPE_E,scroll:ScrollingFrame,thin:number,both:
boolean?)local fade=UI.tween(s,scroll)local hot,over=false,false local timer:
thread?=nil local function cancel()if timer then task.cancel(timer)end timer=nil
end local function paint(scrolling:boolean)fade({ScrollBarImageTransparency=if
hot then 0.05 elseif over or scrolling then 0.35 else 1},Theme.Motion.Control)
end scroll.ScrollBarThickness=thin scroll.ScrollBarImageTransparency=1 scroll.
VerticalScrollBarInset=Enum.ScrollBarInset.None UI.paint(s,function(p)scroll.
ScrollBarImageColor3=p.StrokeStrong end)s.owner:Give(cancel)s.owner:Give(scroll.
MouseEnter:Connect(function()over=true cancel()paint(false)end))s.owner:Give(
scroll.MouseMoved:Connect(function(x,y)local distance=scroll.AbsolutePosition.X+
scroll.AbsoluteSize.X-x local bottom=scroll.AbsolutePosition.Y+scroll.
AbsoluteSize.Y-(y or 0)local near=(both and bottom>=0 and bottom<=10*s.ctx.
scale())or distance>=0 and distance<=10*s.ctx.scale()if hot==near then return
end hot=near scroll.ScrollBarThickness=if hot then 7 else thin paint(false)end))
s.owner:Give(scroll.MouseLeave:Connect(function()over,hot=false,false scroll.
ScrollBarThickness=thin paint(false)end))s.owner:Give(scroll:
GetPropertyChangedSignal('CanvasPosition'):Connect(function()if over or(scroll.
AbsoluteCanvasSize.Y<=scroll.AbsoluteSize.Y and scroll.AbsoluteCanvasSize.X<=
scroll.AbsoluteSize.X)then return end if not timer then paint(true)end cancel()
timer=task.delay(0.75,function()timer=nil paint(false)end)end))end function UI.
scroll(s:Scope__DARKLUA_TYPE_E,parent:GuiObject):ScrollingFrame local scroll=
create(s.owner,'ScrollingFrame',parent,function(f:ScrollingFrame)f.
BackgroundTransparency=1 f.BorderSizePixel=0 f.Size=UDim2.fromScale(1,1)f.
CanvasSize=UDim2.fromOffset(0,0)f.AutomaticCanvasSize=Enum.AutomaticSize.Y f.
ScrollingDirection=Enum.ScrollingDirection.Y end)UI.adaptiveScroll(s,scroll,3)UI
.list(s,scroll,4)return scroll end function UI.dismiss(ctx:
Context__DARKLUA_TYPE_z)if ctx.popup then ctx.popup:Destroy()end if ctx.capture
then ctx.capture()end end function UI.popup(parent:Scope__DARKLUA_TYPE_E,anchor:
GuiObject?,width:number,height:number,options:{pad:number?,modal:boolean?,
alignLeft:boolean?,lightDismiss:boolean?,escaped:(()->())?,cover:number?}?):
Scope__DARKLUA_TYPE_E local ctx=parent.ctx local isSameAnchor=anchor~=nil and
ctx.popupAnchor==anchor UI.dismiss(ctx)local s=UI.child(parent)if isSameAnchor
then s.owner:Destroy()return s end ctx.popup=s.owner ctx.popupAnchor=anchor s.
owner:Give(function()if ctx.popup==s.owner then ctx.popup=nil ctx.popupAnchor=
nil end end)local modalHost:Frame=if options and options.modal and ctx.shell
then ctx.shell else ctx.view local overlay=UI.frame(s,modalHost,'PopupOverlay',
UDim2.fromScale(1,1))overlay.ZIndex=100 s.overlay=overlay s.surface=if options
and options.modal then'Dialog'else'Flyout'local blocker=create(s.owner,
'TextButton',overlay,function(b:TextButton)b.Name='Backdrop'b.Text=''b.Size=
UDim2.fromScale(1,1)b.ZIndex=1 b.AutoButtonColor=false b.Selectable=false b.
BorderSizePixel=0 end)if options and options.modal and ctx.shell then UI.round(s
,blocker,Theme.Radius.Surface)end local lightDismiss=anchor~=nil or(options~=nil
and options.lightDismiss==true)UI.paint(s,function(p)blocker.BackgroundColor3=p.
Scrim blocker.BackgroundTransparency=if lightDismiss then 1 else p.
ScrimTransparency end)if not lightDismiss then local dim=UI.tween(s,blocker)
blocker.BackgroundTransparency=1 dim({BackgroundTransparency=ctx.palette().
ScrimTransparency},Theme.Motion.Control)end if lightDismiss then s.owner:Give(
blocker.Activated:Connect(function()s.owner:Destroy()end))end local panel=
create(s.owner,'TextButton',overlay,function(v:TextButton)v.Name='Flyout'v.Text=
''v.AutoButtonColor=false v.BorderSizePixel=0 v.BackgroundTransparency=0 v.Size=
UDim2.fromOffset(width,height)v.Active=true v.Selectable=false v.ZIndex=3 end)if
options and options.modal then UI.shadow(s,overlay,panel,Theme.Radius.Surface,2,
28,8,0.48,0.76)else UI.shadow(s,overlay,panel,Theme.Radius.Surface,2)end UI.
round(s,panel,Theme.Radius.Surface)local stroke=UI.hairline(s.owner,panel,ctx.
scale)UI.paint(s,function(p)if options and options.modal then panel.
BackgroundColor3=p.DialogFill stroke.Color=p.DialogStroke stroke.Transparency=p.
DialogStrokeTransparency else UI.paintFlyout(p,panel,stroke)end end)if not(
options and options.modal)then UI.acrylic(s.owner,panel,ctx.acrylic)end local
pad=if options and options.pad~=nil then options.pad else 12 local animate,
cancelAnimate=UI.tween(s,panel)local entering=true local modal=options~=nil and
options.modal==true local zoom=if modal then create(s.owner,'UIScale',panel,
function(v:UIScale)v.Name='DialogScale'end)else nil local settle:((number)->())?
=nil local cover=if options then options.cover else nil local inner=UI.frame(s,
panel,'Inner',UDim2.new(1,-2*pad,1,-2*pad))inner.Position=UDim2.fromOffset(pad,
pad)inner.ZIndex=2 local shown=0 local open=UI.transition(s.owner,0,function(t)
shown=t if settle then settle(t)end end,false,ctx.motion)local function place()
local size=modalHost.AbsoluteSize/ctx.scale()local margin=if options and options
.modal and ctx.shell then 12 else 8 local w=math.min(width,math.max(0,size.X-2*
margin))local h=math.min(height,math.max(0,size.Y-2*margin))local travel=16
local x,y=(size.X-w)/2,(size.Y-h)/2 if anchor then travel=-8 local pos=(anchor.
AbsolutePosition-modalHost.AbsolutePosition)/ctx.scale()x=if options and options
.alignLeft then pos.X else pos.X+anchor.AbsoluteSize.X/ctx.scale()-w y=pos.Y+
anchor.AbsoluteSize.Y/ctx.scale()+4 if cover then y=pos.Y+anchor.AbsoluteSize.Y/
ctx.scale()/2-cover elseif y+h>size.Y-margin then local above=pos.Y-h-4 if above
>=margin then y=above travel=8 end end end local position=Vector2.new(math.
clamp(x,margin,math.max(margin,size.X-w-margin)),math.clamp(y,margin,math.max(
margin,size.Y-h-margin)))local full=Layout.pixels(Vector2.new(w,h),modalHost.
AbsoluteSize,ctx.scale())panel.Size=full local goal=Layout.pixels(position,
modalHost.AbsoluteSize,ctx.scale())if zoom then local scaled=zoom settle=
function(t:number)local extra=0.05*(1-t)scaled.Scale=1+extra panel.Position=goal
-UDim2.fromOffset(w*extra/2,h*extra/2)end if entering then entering=false open(1
,Theme.Motion.Slide)else settle(shown)end elseif cover and anchor then local top
=(anchor.AbsolutePosition.Y-modalHost.AbsolutePosition.Y)/ctx.scale()local
bottom=top+anchor.AbsoluteSize.Y/ctx.scale()settle=function(t:number)local from=
math.min(0,position.Y-top)*(1-t)local to=math.max(0,position.Y+h-bottom)*(1-t)
local moving=t<1 panel.ClipsDescendants=moving panel.Position=if moving then
UDim2.fromOffset(goal.X.Offset,goal.Y.Offset-from)else goal panel.Size=if moving
then UDim2.fromOffset(w,h+from-to)else full inner.Position=UDim2.fromOffset(pad,
pad+from)inner.Size=if moving then UDim2.new(1,-2*pad,0,h-2*pad)else UDim2.new(1
,-2*pad,1,-2*pad)end if entering then entering=false open(1,Theme.Motion.Slide)
else settle(shown)end elseif entering then entering=false panel.Position=Layout.
pixels(position+Vector2.new(0,travel),modalHost.AbsoluteSize,ctx.scale())
animate({Position=goal},if anchor then Theme.Motion.Control else Theme.Motion.
Slide)else cancelAnimate()panel.Position=goal end end Flux.effect(s.owner,place)
s.resizePopup=function(nextWidth:number,nextHeight:number)if width~=nextWidth or
height~=nextHeight then width,height=nextWidth,nextHeight place()end end s.owner
:Give(modalHost:GetPropertyChangedSignal('AbsoluteSize'):Connect(place))if
anchor then s.owner:Give(anchor:GetPropertyChangedSignal('AbsolutePosition'):
Connect(place))s.owner:Give(anchor:GetPropertyChangedSignal('AbsoluteSize'):
Connect(place))end s.owner:Give(input.InputBegan:Connect(function(key)if key.
KeyCode==Enum.KeyCode.Escape then s.owner:Destroy()if options and options.
escaped then options.escaped()end end end))s.host=inner if lightDismiss and
guiService.SelectedObject and guiService.SelectedObject~=ctx.pointerFocus then
task.defer(function()if s.owner:IsDestroyed()then return end UI.trapFocus(s.
owner,ctx,overlay,function()local preferred=s.initialSelection if preferred and
UI.visibleIn(preferred,ctx.view)then return preferred end for _,child in s.host:
GetDescendants()do if child:IsA('GuiButton')and child.Selectable and UI.
visibleIn(child,ctx.view)then return child end end return nil end,nil)end)end
return s end local sharedTips:{[Context__DARKLUA_TYPE_z]:
SharedTip__DARKLUA_TYPE_I}=setmetatable({},{__mode='k'})::any local function
ensureTooltip(s:Scope__DARKLUA_TYPE_E):SharedTip__DARKLUA_TYPE_I local existing=
sharedTips[s.ctx]if existing then return existing end local tipOwner=if s.ctx.
owner then s.ctx.owner:Fork()else Maid.new()local tip=create(tipOwner,
'TextLabel',s.ctx.view,function(l:TextLabel)l.Name='HoverTooltip'l.Visible=false
l.Active=false l.ZIndex=96 l.BackgroundTransparency=0 l.BorderSizePixel=0 l.Font
=Theme.Typography.Body l.FontFace=Theme.Typography.BodyFace l.TextSize=Theme.
Typography.CaptionSize l.TextXAlignment=Enum.TextXAlignment.Center l.Size=UDim2.
fromOffset(64,26)end)local tipScope:Scope__DARKLUA_TYPE_E={owner=tipOwner,ctx=s.
ctx,host=s.ctx.view}UI.round(tipScope,tip,Theme.Radius.Control)UI.tooltipShadow(
tipScope,tip)UI.acrylic(tipOwner,tip,s.ctx.acrylic)tip.TextTruncate=Enum.
TextTruncate.AtEnd tip.TextWrapped=true local stroke=UI.hairline(tipOwner,tip,s.
ctx.scale)UI.paint(tipScope,function(p)UI.paintFlyout(p,tip,stroke)tip.
TextColor3=p.TextPrimary end)local state:SharedTip__DARKLUA_TYPE_I={label=tip,
stroke=stroke,timer=nil,owner=nil}tipOwner:Give(function()if state.timer then
task.cancel(state.timer)state.timer=nil end if sharedTips[s.ctx]==state then
sharedTips[s.ctx]=nil end end)tipOwner:Give(s.ctx.view.Destroying:Connect(
function()tipOwner:Destroy()end))sharedTips[s.ctx]=state return state end
function UI.resizeHint(s:Scope__DARKLUA_TYPE_E,grip:GuiObject,horizontal:boolean
)local hint:Scope__DARKLUA_TYPE_E?=nil local function hide()if hint then hint.
owner:Destroy()hint=nil end end s.owner:Give(grip.MouseLeave:Connect(hide))s.
owner:Give(input.WindowFocusReleased:Connect(hide))s.owner:Give(grip.MouseMoved:
Connect(function(x,y)local sub=hint or UI.child(s)if not hint then local arrow=
UI.frame(sub,grip,'ResizeHint',UDim2.fromOffset(28,14))sub.host=arrow arrow.
AnchorPoint=Vector2.new(0.5,0.5)arrow.Rotation=if horizontal then 90 else 0
arrow.ZIndex=8 UI.glyph(sub,arrow,'chevronRight',0,0,nil,14).Rotation=180 UI.
glyph(sub,arrow,'chevronRight',14,0,nil,14)hint=sub end local pos=(Vector2.new(x
,y)-grip.AbsolutePosition)/s.ctx.scale()sub.host.Position=if horizontal then
UDim2.new(0,pos.X,0.5,0)else UDim2.new(0.5,0,0,pos.Y)end))end function UI.
tooltip(s:Scope__DARKLUA_TYPE_E,target:GuiObject,textOrFn:string|(()->string),
placement:string?)if UI.isTouchOnly()then return end local state=ensureTooltip(s
)local token={}local function cancel()if state.owner~=token then return end if
state.timer then task.cancel(state.timer)state.timer=nil end state.owner=nil
state.label.Visible=false end s.owner:Give(cancel)s.owner:Give(target.MouseEnter
:Connect(function()if UI.isTouchOnly()then return end if state.timer then task.
cancel(state.timer)state.timer=nil end state.owner=token state.label.Visible=
false state.timer=task.delay(0.4,function()state.timer=nil if state.owner~=token
or s.owner:IsDestroyed()or target.Visible==false then return end local labelText
=if type(textOrFn)=='function'then textOrFn()else textOrFn if labelText==''then
return end local tip=state.label tip.Text=labelText local f=s.ctx.scale()local
viewSize=s.ctx.view.AbsoluteSize/f local wrapWidth=math.max(1,math.min(320,
viewSize.X-24))local bounds=UI.measure(labelText,tip.TextSize,tip.FontFace,
Vector2.new(wrapWidth,10000))local w=math.max(40,math.ceil(bounds.X)+18)local h=
math.clamp(math.ceil(bounds.Y)+14,28,220)local pos=(target.AbsolutePosition-s.
ctx.view.AbsolutePosition)/f local tw,th=target.AbsoluteSize.X/f,target.
AbsoluteSize.Y/f w=math.min(w,math.max(1,viewSize.X-8),338)local x=pos.X+(tw-w)*
0.5 local y=pos.Y+th+6 if placement=='Right'or placement=='Left'then y=pos.Y+(th
-h)/2 local left=pos.X-w-6 local right=pos.X+tw+6 x=if(placement=='Left'and left
>=4)or right+w>viewSize.X-4 then left else right elseif(placement~='Bottom'or y+
h>viewSize.Y-4)and pos.Y-h-6>=4 then y=pos.Y-h-6 end tip.Size=UDim2.fromOffset(w
,h)tip.Position=Layout.pixels(Vector2.new(math.clamp(x,4,math.max(4,viewSize.X-w
-4)),math.clamp(y,4,math.max(4,viewSize.Y-h-4))),s.ctx.view.AbsoluteSize,f)tip.
Visible=true end)end))s.owner:Give(target.MouseLeave:Connect(cancel))s.owner:
Give(target.InputBegan:Connect(function(inp)if inp.UserInputType==Enum.
UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
cancel()end end))end return table.freeze(UI)end function
__DARKLUA_BUNDLE_MODULES.i():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.i if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.i=v end
return v.c end end do local function __modImpl()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Maid=__DARKLUA_BUNDLE_MODULES.d()local input=
game:GetService('UserInputService')local aliases:{[string]:string}={enter=
'return',esc='escape',del='delete',ins='insert',['0']='zero',['1']='one',['2']=
'two',['3']='three',['4']='four',['5']='five',['6']='six',['7']='seven',['8']=
'eight',['9']='nine',[',']='comma',['.']='period',['/']='slash',['-']='minus',[
'=']='equals'}local function matches(chord:string,key:Enum.KeyCode):boolean
local parts=string.split(string.lower((chord:gsub('%s+',''))),'+')local name=
table.remove(parts)or''name=aliases[name]or name if name~=string.lower(key.Name)
then return false end local K=Enum.KeyCode local function held(a:Enum.KeyCode,b:
Enum.KeyCode):boolean return input:IsKeyDown(a)or input:IsKeyDown(b)end for _,
part in parts do if part~='ctrl'and part~='shift'and part~='alt'then return
false end end return(table.find(parts,'ctrl')~=nil)==held(K.LeftControl,K.
RightControl)and(table.find(parts,'shift')~=nil)==held(K.LeftShift,K.RightShift)
and(table.find(parts,'alt')~=nil)==held(K.LeftAlt,K.RightAlt)end local function
dispatch(ctx:Context__DARKLUA_TYPE_z,event:InputObject)local registry=ctx.
accelerators if not registry or ctx.handledKey==event or ctx.popup or ctx.
capture or not ctx.canUseShortcuts()or input:GetFocusedTextBox()then return end
local entries=registry.entries for i=#entries,1,-1 do local entry=entries[i]if
matches(entry.chord,event.KeyCode)and(not entry.enabled or entry.enabled())then
entry.run()return end end end local function bind(s:Scope__DARKLUA_TYPE_E,chord:
string,run:()->(),enabled:(()->boolean)?)local ctx=s.ctx local registry=ctx.
accelerators if not registry then local listener=Maid.new()registry={entries={},
listener=listener}ctx.accelerators=registry listener:Give(input.InputBegan:
Connect(function(event,processed)if not processed then dispatch(ctx,event)end
end))end local active=registry::Accelerators__DARKLUA_TYPE_y local entry={chord=
chord,run=run,enabled=enabled}table.insert(active.entries,entry)s.owner:Give(
function()local index=table.find(active.entries,entry)if index then table.
remove(active.entries,index)end if#active.entries==0 and ctx.accelerators==
active then ctx.accelerators=nil active.listener:Destroy()end end)end return
table.freeze({matches=matches,bind=bind})end function __DARKLUA_BUNDLE_MODULES.j
():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.j if not v then v={
c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.j=v end return v.c end end do local
function __modImpl()local requireMaid=__DARKLUA_BUNDLE_MODULES.d()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Theme=__DARKLUA_BUNDLE_MODULES.a()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Shortcuts=__DARKLUA_BUNDLE_MODULES.j()local
function toggle(parent:Scope__DARKLUA_TYPE_E,o:ToggleOptions__DARKLUA_TYPE_J)
local s=UI.row(parent,o.Label,60,o.Icon,o.Description)local read,write=Flux.
signal(o.Default==true)local button=UI.button(s,s.host,o.Title,false,nil,nil,nil
,read)local width=UI.measure(o.Title,button.TextSize,button.FontFace,Vector2.
new(1000,32)).X UI.trailing(s,button,function()return math.max(96,math.ceil(
width)+24)end)local function set(v:boolean)if s.owner:IsDestroyed()or read()==v
then return end write(v)if o.Callback then o.Callback(v)end end s.owner:Give(
button.Activated:Connect(function()set(not read())end))return{GetValue=function(
_:unknown)return read()end,SetValue=function(_,v:boolean)set(v)end,Destroy=
function(_:unknown)s.owner:Destroy()end}end local function link(parent:
Scope__DARKLUA_TYPE_E,o:LinkOptions__DARKLUA_TYPE_K)local s=UI.row(parent,o.
Title,0)local height=s.height or Theme.Row.Item s.host.Size=UDim2.new(1,0,0,
height)local width=UI.measure(o.Title,Theme.Typography.BodySize,Theme.Typography
.Body,Vector2.new(1000,32)).X local b=UI.ghostButton(s,s.host,o.Title,UDim2.new(
1,-16,0,32))b.Position=UDim2.fromOffset(8,(height-32)/2)Flux.create(s.owner,
'UISizeConstraint',b,function(c:UISizeConstraint)c.MaxSize=Vector2.new(math.
ceil(width)+20,32)end)local label=UI.label(s,b,o.Title,false)label.Position=
UDim2.fromOffset(8,0)label.Size=UDim2.new(1,-16,1,0)local hover,down=UI.pointer(
s,b)UI.paint(s,function(p)label.TextColor3=if down()then p.AccentTextPressed
elseif hover()then p.AccentTextHover else p.AccentText end)s.owner:Give(b.
Activated:Connect(function()o.Callback()end))return{Destroy=function(_:unknown)s
.owner:Destroy()end}end local MENU_PAD=4 local function menuRow():number return
if UI.isTouchOnly()then 36 else 28 end local function menuHeight(items:{
MenuItem__DARKLUA_TYPE_M},start:number?):number local h,rowH=2*MENU_PAD,menuRow(
)for i=start or 1,#items do local item=items[i]h+=(if item.Separator then 1 else
rowH)+(if i<#items then MENU_PAD else 0)end return math.min(504,h)end local
MENU_WIDTH,MENU_MAX_WIDTH=212,380 local function suffixWidth(accelerator:string)
:number local size=UI.measure(accelerator,Theme.Typography.CaptionSize,Theme.
Typography.Body,Vector2.new(300,20))return math.clamp(size.X+4,32,96)end local
function menuInset(items:{MenuItem__DARKLUA_TYPE_M}):number for _,item in items
do if item.Checked~=nil or item.Toggle or item.RadioGroup or item.Swatch or(item
.Icon and item.Icon~='')then return 39 end end return 12 end local function
menuWidth(items:{MenuItem__DARKLUA_TYPE_M}):number local inset,widest=menuInset(
items),MENU_WIDTH for _,item in items do if item.Title then local title=UI.
measure(item.Title,Theme.Typography.BodySize,Theme.Typography.Body,Vector2.new(
MENU_MAX_WIDTH,20)).X local trailing=if item.Items then 36 elseif item.
Accelerator then suffixWidth(item.Accelerator)+24 else 8 widest=math.max(widest,
inset+math.ceil(title)+4+trailing+12)end end return math.min(widest,
MENU_MAX_WIDTH)end local input=game:GetService('UserInputService')local gui=game
:GetService('GuiService')local function fillMenu(pop:Scope__DARKLUA_TYPE_E,items
:{MenuItem__DARKLUA_TYPE_M},root:Scope__DARKLUA_TYPE_E?,back:(()->())?,cascade:
boolean?):(ScrollingFrame,{TextButton})local top=root or pop local rowH=menuRow(
)local list=UI.scroll(pop,pop.host)local rows:{TextButton}={}local selects:{[
TextButton]:(boolean,boolean?)->()}={}local layout=list:FindFirstChildOfClass(
'UIListLayout')if layout then layout.Padding=UDim.new(0,MENU_PAD)end list.
Position=UDim2.fromOffset(-MENU_PAD,0)list.Size=UDim2.new(1,2*MENU_PAD,1,0)UI.
padText(pop,list,MENU_PAD,MENU_PAD)local child:Scope__DARKLUA_TYPE_E?=nil local
current:TextButton?=nil local pending:thread?=nil local function cancel()if
pending then task.cancel(pending)pending=nil end end pop.owner:Give(cancel)local
function closeChild()cancel()if child then child.owner:Destroy()child=nil end if
current and not pop.owner:IsDestroyed()then selects[current](false)end current=
nil list.Visible=true end local commands:{[number]:()->()}={}pop.owner:Give(
input.InputBegan:Connect(function(e,processed)if processed or child or input:
GetFocusedTextBox()or top.owner:IsDestroyed()or not e.KeyCode then return end if
back and(e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.DPadLeft)then
back()return end for i,item in items do if item.Disabled or item.Separator then
continue end local k=e.KeyCode if(item.Accelerator and Shortcuts.matches(item.
Accelerator,k))or(gui.SelectedObject==rows[i]and((item.Items and(k==Enum.KeyCode
.Right or k==Enum.KeyCode.DPadRight))or k==Enum.KeyCode.Return))then top.ctx.
handledKey=e commands[i]()return end end end))if back and not cascade then local
previous=UI.ghostButton(pop,list,'MenuBack',UDim2.new(1,0,0,rowH))previous.
LayoutOrder=0 UI.glyph(pop,previous,'chevronLeft',11,(rowH-12)/2,nil,12)local
caption=UI.label(pop,previous,'Back',false)caption.Position=UDim2.fromOffset(36,
0)caption.Size=UDim2.new(1,-48,1,0)pop.owner:Give(previous.Activated:Connect(
function()back()end))end local inset=menuInset(items)for i,item in items do if
item.Separator then local wrap=UI.frame(pop,list,'MenuSeparator',UDim2.new(1,0,0
,1))wrap.LayoutOrder=i local rule=UI.frame(pop,wrap,'Rule',UDim2.new(1,2*
MENU_PAD,1,0))rule.Position=UDim2.fromOffset(-MENU_PAD,0)rule.
BackgroundTransparency=0 UI.paint(pop,function(p)rule.BackgroundColor3=p.Divider
rule.Size=UDim2.new(1,2*MENU_PAD,Theme.StrokeWidth/pop.ctx.scale(),0)end)
continue end local titleText=item.Title or''local disabled=item.Disabled==true
local row,select=UI.ghostButton(pop,list,titleText,UDim2.new(1,0,0,rowH))rows[i]
=row selects[row]=select row.LayoutOrder=i row.Interactable=not disabled row.
Selectable=not disabled local hasIcon=item.Icon~=nil and item.Icon~=''if item.
RadioGroup and item.Checked then local dot=UI.frame(pop,row,'Radio',UDim2.
fromOffset(6,6))dot.Position=UDim2.fromOffset(14,(rowH-6)/2)dot.
BackgroundTransparency=0 UI.round(pop,dot,'Pill')UI.paint(pop,function(p)dot.
BackgroundColor3=if disabled then p.TextDisabled else p.TextPrimary end)elseif
item.Checked then UI.glyph(pop,row,'check',13,(rowH-12)/2,function(p)return if
disabled then p.TextDisabled else p.TextPrimary end,12)elseif item.Swatch then
local chip=UI.frame(pop,row,'MenuSwatch',UDim2.fromOffset(16,16))chip.Position=
UDim2.fromOffset(11,(rowH-16)/2)UI.surface(pop,chip,Theme.Radius.Control)chip.
BackgroundColor3=item.Swatch elseif hasIcon then UI.icon(pop,row,item.Icon,11,(
rowH-16)/2,function(p)return if disabled then p.TextDisabled else p.TextPrimary
end,16)end local label=UI.label(pop,row,titleText,false)label.Position=UDim2.
fromOffset(inset,0)label.Size=UDim2.new(1,-inset-8,1,0)if item.Items then local
arrow=UI.glyph(pop,row,'chevronRight',0,0,function(p)return if disabled then p.
TextDisabled else p.TextSecondary end,12)arrow.Position=UDim2.new(1,-23,0.5,-6)
label.Size=UDim2.new(1,-inset-36,1,0)elseif item.Accelerator then local suffix=
UI.label(pop,row,item.Accelerator,true)local width=suffixWidth(item.Accelerator)
suffix.TextSize=Theme.Typography.CaptionSize suffix.TextXAlignment=Enum.
TextXAlignment.Right suffix.Position=UDim2.new(1,-width-11,0,0)suffix.Size=UDim2
.new(0,width,1,0)label.Size=UDim2.new(1,-inset-width-24,1,0)if disabled then UI.
paint(pop,function(p)suffix.TextColor3=p.TextDisabled end)end end if disabled
then UI.paint(pop,function(p)label.TextColor3=p.TextDisabled end)end local
function openSub(focus:boolean)local nested=item.Items if disabled or not nested
or current==row then return end closeChild()local sub=UI.child(pop)current=row
child=sub select(true)local overlay=top.overlay local scale=pop.ctx.scale()local
bounds=pop.ctx.view.AbsoluteSize/scale local pos=(row.AbsolutePosition-pop.ctx.
view.AbsolutePosition)/scale local right=pos.X+row.AbsoluteSize.X/scale+4 local
width=menuWidth(nested)local side=overlay~=nil and not UI.isTouchOnly()and(right
+width+8<=bounds.X or pos.X>=width+8)if side and overlay then local h=math.min(
menuHeight(nested),math.max(36,bounds.Y-16))local panel=UI.frame(sub,overlay,
'SubMenu',UDim2.fromOffset(width,h))panel.ZIndex=pop.host.ZIndex+5 panel.Active=
true panel.Position=UDim2.fromOffset(if right+width+8<=bounds.X then right else
pos.X-width-4,math.clamp(pos.Y-MENU_PAD,8,math.max(8,bounds.Y-h-8)))panel.
BackgroundTransparency=0 UI.round(sub,panel,Theme.Radius.Surface)local stroke=UI
.hairline(sub.owner,panel,sub.ctx.scale)UI.paint(sub,function(p)UI.paintFlyout(p
,panel,stroke)end)UI.shadow(sub,overlay,panel,Theme.Radius.Surface,panel.ZIndex-
1)UI.acrylic(sub.owner,panel,pop.ctx.acrylic)sub.host=UI.frame(sub,panel,
'SubMenuInner',UDim2.new(1,-2*MENU_PAD,1,-2*MENU_PAD))sub.host.Position=UDim2.
fromOffset(MENU_PAD,MENU_PAD)sub.host.ZIndex=panel.ZIndex+1 else list.Visible=
false end local _,buttons=fillMenu(sub,nested,top,function()closeChild()gui.
SelectedObject=row end,side)if focus then for j,entry in nested do if buttons[j]
and not entry.Disabled then gui.SelectedObject=buttons[j]break end end end end
pop.owner:Give(row.MouseEnter:Connect(function()cancel()if current==row or UI.
isTouchOnly()then return end if child or item.Items then pending=task.delay(0.25
,function()pending=nil closeChild()if item.Items and top.overlay then openSub(
false)end end)end end))pop.owner:Give(row.MouseLeave:Connect(cancel))local
function invoke()if disabled then return end if item.Items then openSub(gui.
SelectedObject==row)return end if item.RadioGroup then for _,peer in items do if
peer.RadioGroup==item.RadioGroup then peer.Checked=peer==item end end elseif
item.Toggle then item.Checked=not item.Checked end top.owner:Destroy()if item.
CheckedChanged then item.CheckedChanged(item.Checked==true)end if item.Callback
then item.Callback()end end commands[i]=invoke pop.owner:Give(row.Activated:
Connect(function()invoke()end))end return list,rows end local function
menuFlyout(parent:Scope__DARKLUA_TYPE_E,o:MenuFlyoutOptions__DARKLUA_TYPE_N):
Handle__DARKLUA_TYPE_F assert(#o.Items>0,'MenuFlyout requires at least one item'
)local items=table.clone(o.Items)local tempOwner:Maid__DARKLUA_TYPE_s?=nil local
anchor=o.Anchor if not anchor and o.Position then local pos=o.Position local f=
parent.ctx.scale()local origin=parent.ctx.view.AbsolutePosition local fork=
parent.owner:Fork()tempOwner=fork anchor=Flux.create(fork,'Frame',parent.ctx.
view,function(dot:Frame)dot.Name='MenuAnchor'dot.BackgroundTransparency=1 dot.
BorderSizePixel=0 dot.Size=UDim2.fromOffset(1,1)dot.Position=UDim2.fromOffset(
math.round((pos.X-origin.X)/f),math.round((pos.Y-origin.Y)/f))end)end local pop=
UI.popup(parent,anchor,o.Width or menuWidth(items),menuHeight(items),{pad=
MENU_PAD,alignLeft=if o.AlignLeft==nil then o.Anchor==nil else o.AlignLeft,
lightDismiss=true})local temporary=tempOwner if temporary then if pop.owner:
IsDestroyed()then temporary:Destroy()else pop.owner:Give(function()temporary:
Destroy()end)end end if not pop.owner:IsDestroyed()then fillMenu(pop,items,nil,
nil)end return{Destroy=function(_self:unknown)pop.owner:Destroy()end}end local
function actionItems(actions:{Action__DARKLUA_TYPE_L}):{MenuItem__DARKLUA_TYPE_M
}local result:{MenuItem__DARKLUA_TYPE_M}={}for i,v in actions do result[i]={
Title=v.Title,Icon=v.Icon,Swatch=v.Swatch,Accelerator=v.Accelerator,Callback=v.
Callback}end return result end local function bindActions(s:
Scope__DARKLUA_TYPE_E,items:{Action__DARKLUA_TYPE_L})for _,action in items do if
action.Accelerator then Shortcuts.bind(s,action.Accelerator,action.Callback,
function()return UI.visibleIn(s.host,s.ctx.view)end)end end end local function
menu(s:Scope__DARKLUA_TYPE_E,host:GuiObject,more:TextButton,arrow:Frame,items:{
Action__DARKLUA_TYPE_L})bindActions(s,items)UI.pressChevron(s,more,arrow)s.owner
:Give(more.Activated:Connect(function()local entries=actionItems(items)local
width=math.max(menuWidth(entries),math.round(host.AbsoluteSize.X/s.ctx.scale()))
local pop=UI.popup(s,host,width,menuHeight(entries),{pad=MENU_PAD})if pop.owner:
IsDestroyed()then return end fillMenu(pop,entries,nil,nil)end))end local
function bar(parent:Scope__DARKLUA_TYPE_E,o:BarOptions__DARKLUA_TYPE_P)assert(#o
.Menus>0,'MenuBar requires menus')for _,m in o.Menus do assert(#m.Items>0,
'MenuBar requires actions in each menu')end local s=UI.row(parent,'MenuBar',0)s.
host.Size=UDim2.new(1,0,0,46)local rail=Flux.create(s.owner,'ScrollingFrame',s.
host,function(v:ScrollingFrame)v.Name='MenuHeaders'v.Position=UDim2.fromOffset(6
,7)v.Size=UDim2.new(1,-12,0,36)v.BackgroundTransparency=1 v.BorderSizePixel=0 v.
ScrollingDirection=Enum.ScrollingDirection.X v.ScrollBarThickness=2 end)local
headers:{TextButton}={}local function open(i:number)local button=headers[i]local
items=o.Menus[i].Items local entries=actionItems(items)local pop=UI.popup(s,
button,menuWidth(entries),menuHeight(entries),{pad=MENU_PAD,alignLeft=true})if
pop.owner:IsDestroyed()then return end fillMenu(pop,entries,nil,nil)local
overlay=pop.overlay::Frame for j,header in headers do local hit=Flux.create(pop.
owner,'TextButton',overlay,function(v:TextButton)v.Name='MenuHit_'..o.Menus[j].
Title v.Text=''v.AutoButtonColor=false v.BackgroundTransparency=1 v.ZIndex=2 end
)if i==j then UI.round(pop,hit,Theme.Radius.Control)UI.paint(pop,function(p)hit.
BackgroundColor3=p.SubtleFillHover hit.BackgroundTransparency=p.
SubtleFillHoverTransparency end)end local function place()local scale=s.ctx.
scale()local left=math.max(header.AbsolutePosition.X,rail.AbsolutePosition.X)
local right=math.min(header.AbsolutePosition.X+header.AbsoluteSize.X,rail.
AbsolutePosition.X+rail.AbsoluteSize.X)hit.Position=UDim2.fromOffset((left-
overlay.AbsolutePosition.X)/scale,(header.AbsolutePosition.Y-overlay.
AbsolutePosition.Y)/scale)hit.Size=UDim2.fromOffset(math.max(0,right-left)/scale
,header.AbsoluteSize.Y/scale)end place()pop.owner:Give(header:
GetPropertyChangedSignal('AbsolutePosition'):Connect(place))pop.owner:Give(rail:
GetPropertyChangedSignal('AbsoluteSize'):Connect(place))if i~=j then pop.owner:
Give(hit.MouseEnter:Connect(function()open(j)end))end pop.owner:Give(hit.
Activated:Connect(function()open(j)end))end end local x=0 for i,m in o.Menus do
bindActions(s,m.Items)local width=math.ceil(UI.measure(m.Title,Theme.Typography.
BodySize,Theme.Typography.Body,Vector2.new(1000,32)).X)+22 local button=UI.
ghostButton(s,rail,'Menu_'..m.Title,UDim2.fromOffset(width,32))headers[i]=button
button.Position=UDim2.fromOffset(x,0)button.Text=m.Title button.FontFace=Theme.
Typography.BodyFace button.TextSize=Theme.Typography.BodySize local _,down=UI.
pointer(s,button)UI.paint(s,function(p)button.TextColor3=if down()then p.
TextSecondary else p.TextPrimary rail.ScrollBarImageColor3=p.StrokeStrong end)s.
owner:Give(button.Activated:Connect(function()open(i)end))x+=width+8 end rail.
CanvasSize=UDim2.fromOffset(x,0)return{Destroy=function(_:unknown)s.owner:
Destroy()end}end local function dropdown(parent:Scope__DARKLUA_TYPE_E,o:
MenuOptions__DARKLUA_TYPE_Q)assert(#o.Items>0,
'DropDownButton requires menu actions')local s=UI.row(parent,o.Label,60,o.Icon,o
.Description)local accent=o.Style=='Accent'local button=UI.button(s,s.host,o.
Title,accent,12,31)button.TextXAlignment=Enum.TextXAlignment.Left UI.trailing(s,
button,function(maxW:number,narrow:boolean)return if narrow then maxW else UI.
textWidth(o.Title)+43 end)local arrow=UI.glyph(s,button,'down',0,0,function(p)
return if accent then p.TextOnAccent else p.TextSecondary end,12)arrow.
AnchorPoint=Vector2.new(0,0.5)arrow.Position=UDim2.new(1,8,0.5,0)menu(s,button,
button,arrow,table.clone(o.Items))return{Destroy=function(_:unknown)s.owner:
Destroy()end}end local function splitParts(parent:Scope__DARKLUA_TYPE_E,o:
SplitOptions__DARKLUA_TYPE_O|ToggleSplitOptions__DARKLUA_TYPE_R,accent:boolean,
checked:(()->boolean)?)assert(#o.Items>0,
'SplitButton requires at least one menu action')local items=table.clone(o.Items)
local s=UI.row(parent,o.Label,60,o.Icon,o.Description)local host=UI.frame(s,s.
host,if checked then'ToggleSplitButton'else'SplitButton',UDim2.new())UI.
trailing(s,host,function(maxW:number,narrow:boolean)return if narrow then maxW
else UI.textWidth(o.Title)+24+36 end)local main=UI.button(s,host,o.Title,accent,
nil,nil,nil,checked)local more=UI.button(s,host,if checked then'ToggleSplitMenu'
else'SplitMenu',accent,0,0,nil,checked)main.Size=UDim2.new(1,-36,1,0)more.Text=
''more.Size=UDim2.new(0,35,1,0)more.Position=UDim2.new(1,-35,0,0)local left=main
:FindFirstChildOfClass('UICorner')local right=more:FindFirstChildOfClass(
'UICorner')if left and right then left.TopRightRadius=UDim.new(0,0)left.
BottomRightRadius=UDim.new(0,0)right.TopLeftRadius=UDim.new(0,0)right.
BottomLeftRadius=UDim.new(0,0)end local arrow=UI.glyph(s,more,'down',0,0,
function(p)return if accent or(checked and checked())then p.TextOnAccent else p.
TextSecondary end,12)arrow.AnchorPoint=Vector2.new(0.5,0.5)arrow.Position=UDim2.
fromScale(0.5,0.5)menu(s,host,more,arrow,items)return s,main end local function
split(parent:Scope__DARKLUA_TYPE_E,o:SplitOptions__DARKLUA_TYPE_O)local s,main=
splitParts(parent,o,o.Style=='Accent',nil)s.owner:Give(main.Activated:Connect(
function()UI.dismiss(s.ctx)o.Callback()end))return{Destroy=function(_:unknown)s.
owner:Destroy()end}end local function toggleSplit(parent:Scope__DARKLUA_TYPE_E,o
:ToggleSplitOptions__DARKLUA_TYPE_R)local read,write=Flux.signal(o.Default==true
)local s,main=splitParts(parent,o,false,read)local function set(v:boolean)if s.
owner:IsDestroyed()or read()==v then return end write(v)if o.Callback then o.
Callback(v)end end s.owner:Give(main.Activated:Connect(function()UI.dismiss(s.
ctx)set(not read())end))return{GetValue=function(_:unknown)return read()end,
SetValue=function(_:unknown,v:boolean)set(v)end,Destroy=function(_:unknown)s.
owner:Destroy()end}end return table.freeze({toggle=toggle,link=link,split=split,
dropdown=dropdown,bar=bar,toggleSplit=toggleSplit,fillMenu=fillMenu,menuFlyout=
menuFlyout,menuHeight=menuHeight})end function __DARKLUA_BUNDLE_MODULES.k():
typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.k if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.k=v end return v.c end end do local
function __modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local
function badge(s:Scope__DARKLUA_TYPE_E,host:GuiObject)local pill=UI.frame(s,host
,'InfoBadge',UDim2.fromOffset(8,8))pill.BackgroundTransparency=0 pill.ZIndex=3
UI.round(s,pill,'Pill')local stroke=UI.hairline(s.owner,pill,s.ctx.scale)local
label=Flux.create(s.owner,'TextLabel',pill,function(l:TextLabel)l.Name=
'BadgeText'l.Size=UDim2.fromScale(1,1)l.BackgroundTransparency=1 l.FontFace=
Theme.Typography.SemiBoldFace l.Text=''l.TextXAlignment=Enum.TextXAlignment.
Center l.ZIndex=4 end)local function draw(value:BadgeValue__DARKLUA_TYPE_T,kind:
BadgeKind__DARKLUA_TYPE_S,compact:boolean)local p=UI.palette(s)pill.Visible=
value~=nil if value==nil then return 0 end local dot=value=='dot'local text=if
type(value)=='number'then(if value>99 then'99+'else tostring(math.max(0,math.
floor(value))))else''local height=if dot then 8 elseif compact then 14 else 16
local width=if dot then 8 else math.max(height,(#text+1)*(if compact then 6 else
7)+1)pill.Size=UDim2.fromOffset(width,height)label.Visible=not dot label.Text=
text label.TextSize=if compact then 10 else 11 pill.BackgroundColor3=if kind==
'Success'then p.StatusSuccess elseif kind=='Warning'then p.StatusWarning elseif
kind=='Error'then p.StatusError elseif kind=='Info'then p.StatusInfo else p.
AccentFillDefault label.TextColor3=if kind=='Accent'or kind=='Info'then p.
TextOnAccent elseif p.IsDark then Color3.fromRGB(24,24,24)else Color3.new(1,1,1)
stroke.Color=p.LayerFillAlt stroke.Transparency=if compact then 0 else 1 return
width end return pill,draw end local function initials(name:string)local first,
last='',''for word in name:gmatch('%S+')do local letter=word:match(utf8.
charpattern)or''if first==''then first=letter else last=letter end end return
string.upper(first..last)end local function portrait(s:Scope__DARKLUA_TYPE_E,
host:GuiObject,size:number,name:string,image:string?)local avatar=UI.frame(s,
host,'Account',UDim2.fromOffset(size,size))UI.round(s,avatar,'Pill')avatar.
BackgroundTransparency=0 local letters=UI.label(s,avatar,'',false,'Initials')
letters.Size=UDim2.fromScale(1,1)letters.TextXAlignment=Enum.TextXAlignment.
Center letters.FontFace=Theme.Typography.SemiBoldFace letters.TextSize=math.
floor(size*0.38)local fallback=UI.glyph(s,avatar,'person',size/4,size/4,nil,size
/2)local photo=Flux.create(s.owner,'ImageLabel',avatar,function(i:ImageLabel)i.
Name='ProfilePhoto'i.Size=UDim2.fromScale(1,1)i.BackgroundTransparency=1 i.
ScaleType=Enum.ScaleType.Crop end)UI.round(s,photo,'Pill')local outline=UI.
hairline(s.owner,avatar,s.ctx.scale)UI.paint(s,function(p)avatar.
BackgroundColor3=p.ControlAltPressed outline.Color=p.CardStroke end)local fade,
cancel=UI.tween(s,photo)local shown:string?=nil local function refresh()local
loaded=photo.Image~=''and photo.IsLoaded==true letters.Visible=not loaded and
letters.Text~=''fallback.Visible=not loaded and letters.Text==''local nextImage=
if loaded then photo.Image else''if shown==nextImage then return end shown=
nextImage if loaded then fade({ImageTransparency=0})else cancel()photo.
ImageTransparency=0.99 end end local function setName(v:string)letters.Text=
initials(v)refresh()end local pending:thread?=nil local function stopChecking()
if pending then task.cancel(pending)pending=nil end end s.owner:Give(
stopChecking)local function setImage(v:string?)stopChecking()photo.Image=v or''
local function check(delaySeconds:number)pending=nil refresh()if photo.Image~=''
and not photo.IsLoaded and delaySeconds<=6.4 then pending=task.delay(
delaySeconds,function()check(delaySeconds*2)end)end end check(0.05)end s.owner:
Give(photo:GetPropertyChangedSignal('IsLoaded'):Connect(refresh))setName(name)
setImage(image)return avatar,setName,setImage end local function status(s:
Scope__DARKLUA_TYPE_E,host:GuiObject,value:BadgeValue__DARKLUA_TYPE_T,kind:
BadgeKind__DARKLUA_TYPE_S?,overlay:boolean)local pill,draw=badge(s,host)local
style:BadgeKind__DARKLUA_TYPE_S=kind or'Accent'pill.AnchorPoint=if overlay then
Vector2.new(1,1)else Vector2.new(1,0.5)pill.Position=if overlay then UDim2.new(1
,1,1,0)else UDim2.new(1,-16,0.5,0)local function render()draw(value,style,
overlay)end UI.paint(s,render)local function set(_:unknown,v:
BadgeValue__DARKLUA_TYPE_T,k:BadgeKind__DARKLUA_TYPE_S?)if s.owner:IsDestroyed()
then return end value=v if k then style=k end render()end return set,function(_:
unknown)return value,style end end local function person(parent:
Scope__DARKLUA_TYPE_E,o:PersonOptions__DARKLUA_TYPE_V)local s=UI.row(parent,o.
Title,0)s.host.Size=UDim2.new(1,0,0,80)local avatar,setName,setImage=portrait(s,
s.host,48,o.Title,o.Image)avatar.Position=UDim2.fromOffset(16,16)local setBadge,
getBadge=status(s,avatar,o.Badge,o.BadgeKind,true)local title=UI.label(s,s.host,
o.Title,false,'PersonName')title.FontFace=Theme.Typography.SemiBoldFace title.
TextSize=16 title.Size=UDim2.new(1,-94,0,24)local detail=UI.label(s,s.host,'',
true,'PersonDetail')detail.Size=UDim2.new(1,-94,0,20)detail.Position=UDim2.
fromOffset(78,41)local function describe(_:unknown,v:string)detail.Text=v detail
.Visible=v~=''title.Position=UDim2.fromOffset(78,if v==''then 28 else 18)end
describe(nil,o.Description or'')return{SetTitle=function(_:unknown,v:string)
title.Text=v setName(v)end,SetDesc=describe,SetImage=function(_:unknown,v:string
?)setImage(v)end,SetBadge=setBadge,GetBadge=getBadge,Destroy=function(_:unknown)
s.owner:Destroy()end}end local function info(parent:Scope__DARKLUA_TYPE_E,o:
BadgeOptions__DARKLUA_TYPE_U)local s=UI.row(parent,o.Title,0)local height=s.
height or Theme.Row.Item local pad=(height-20)/2 s.host.Size=UDim2.new(1,0,0,
height)local icon=UI.icon(s,s.host,o.Icon,18,pad,nil,20)local title=UI.label(s,s
.host,o.Title,false,'BadgeTitle')local function place()local iconX,left=UI.
columns(s.host.AbsoluteSize.X/s.ctx.scale(),icon~=nil)if icon then icon.Position
=UDim2.fromOffset(iconX,pad)end title.Position=UDim2.fromOffset(left,pad)title.
Size=UDim2.new(1,-left-56,0,20+pad)end Flux.effect(s.owner,place)s.owner:Give(s.
host:GetPropertyChangedSignal('AbsoluteSize'):Connect(place))UI.wrap(title)Flux.
create(s.owner,'UIPadding',title,function(p:UIPadding)p.PaddingBottom=UDim.new(0
,pad)end)s.host.AutomaticSize=Enum.AutomaticSize.Y local set,get=status(s,s.host
,o.Value,o.Kind,false)return{SetValue=set,GetValue=get,Destroy=function(_:
unknown)s.owner:Destroy()end}end return table.freeze({badge=badge,portrait=
portrait,person=person,info=info})end function __DARKLUA_BUNDLE_MODULES.l():
typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.l if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.l=v end return v.c end end do local
function __modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local function new(s:Scope__DARKLUA_TYPE_E,host:
GuiObject,height:number,pitch:number,make:(Scope__DARKLUA_TYPE_E,Frame)->
Bind__DARKLUA_TYPE_W)local view=Flux.create(s.owner,'ScrollingFrame',host,
function(v:ScrollingFrame)v.Name='Viewport'v.BackgroundTransparency=1 v.
BorderSizePixel=0 v.Size=UDim2.new(1,0,0,height)v.AutomaticCanvasSize=Enum.
AutomaticSize.None v.ScrollingDirection=Enum.ScrollingDirection.XY end)UI.
adaptiveScroll(s,view,3,true)local pool:{{frame:Frame,scope:
Scope__DARKLUA_TYPE_E,index:number,revision:number,bind:Bind__DARKLUA_TYPE_W}}={
}local count,width=0,0 local offsets:{number}?=nil local function edge(i:number)
:number local positions=offsets return if positions then positions[i]else i*
pitch end local function indexAt(y:number):number if not offsets then return
math.floor(y/pitch)+1 end local lo,hi=1,count while lo<hi do local mid=math.
floor((lo+hi)/2)if edge(mid)<=y then lo=mid+1 else hi=mid end end return lo end
local revision=0 local pending:thread?=nil local function cancel()if pending
then task.cancel(pending)pending=nil end end s.owner:Give(cancel)local function
draw(force:boolean,budget:boolean?)cancel()if force then revision+=1 end local
deadline=if budget then os.clock()+0.003 else math.huge if s.owner:IsDestroyed()
then return end local scale=s.ctx.scale()local y=view.CanvasPosition.Y/scale
local capacity=math.min(count,if offsets then indexAt(y+height)-indexAt(y)+5
else math.ceil(height/pitch)+5)while#pool>capacity do local slot=table.remove(
pool)if slot then slot.scope.owner:Destroy()end end if capacity==0 then return
end local first=math.clamp(indexAt(y)-2,1,count-capacity+1)for i=first,first+
capacity-1 do local k=(i-1)%capacity+1 local slot=pool[k]if not slot then local
sub=UI.child(s)local frame=UI.frame(sub,view,'Slot',UDim2.new())sub.host=frame
slot={frame=frame,scope=sub,index=0,revision=-1,bind=make(sub,frame)}pool[k]=
slot end if slot.index~=i or slot.revision~=revision then if i>first and os.
clock()>=deadline then pending=task.delay(0,function()pending=nil draw(false,
true)end)return end slot.revision=revision slot.index=i local h=edge(i)-edge(i-1
)slot.frame.Size=if width>0 then UDim2.fromOffset(width,h)else UDim2.new(1,0,0,h
)slot.frame.Position=UDim2.fromOffset(0,edge(i-1))slot.bind(i)end end end local
function refresh(n:number,w:number?,extentOnly:boolean?,budget:boolean?,measured
:{number}?)offsets=measured count=n width=w or 0 view.CanvasSize=UDim2.
fromOffset(width,edge(count))draw(not extentOnly,budget)end local function
scroll(i:number)if i<1 or i>count then return end local p=view.CanvasPosition
local scale=s.ctx.scale()view.CanvasPosition=Vector2.new(p.X,math.max(0,math.
clamp(p.Y,math.min(edge(i-1),edge(i)-height)*scale,edge(i-1)*scale)))draw(false)
end local function resize(h:number)if h==height or s.owner:IsDestroyed()then
return end height=h view.Size=UDim2.new(1,0,0,h)draw(false)end s.owner:Give(view
:GetPropertyChangedSignal('CanvasPosition'):Connect(function()draw(false)end))
return{view=view,refresh=refresh,scroll=scroll,resize=resize}end return table.
freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.m():typeof(__modImpl())
local v=__DARKLUA_BUNDLE_MODULES.cache.m if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.m=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local input=game:GetService('UserInputService')local
T=Enum.UserInputType local MOUSE_SLOP,TOUCH_SLOP=5,10 local HOLD=0.4 local EDGE,
STEP=32,10 local function new(s:Scope__DARKLUA_TYPE_E):Handle__DARKLUA_TYPE_Y
local pointer:InputObject?=nil local origin,last=Vector2.zero,Vector2.zero local
make:((Vector2)->Drag__DARKLUA_TYPE_X?)?=nil local source:GuiObject?=nil local
drag:Drag__DARKLUA_TYPE_X?=nil local hold:thread?=nil local ticker:thread?=nil
local locked:{{frame:ScrollingFrame,value:boolean}}={}local swallow=false local
function release(apply:boolean)if hold then task.cancel(hold)hold=nil end if
ticker then task.cancel(ticker)ticker=nil end pointer,make,source=nil,nil,nil
for _,entry in locked do entry.frame.ScrollingEnabled=entry.value end table.
clear(locked)local active=drag drag=nil if active then active.Finish(apply)end
end local function autoScroll(active:Drag__DARKLUA_TYPE_X)local frame=active.
Scroll if not frame then return end local factor=s.ctx.scale()local across=
active.Horizontal==true local origin_,size=frame.AbsolutePosition,frame.
AbsoluteSize local from=(if across then origin_.X else origin_.Y)+(active.Inset
or 0)*factor local to=if across then origin_.X+size.X else origin_.Y+size.Y
local at=if across then last.X else last.Y local step=if at<from+EDGE*factor
then-STEP elseif at>to-EDGE*factor then STEP else 0 if step==0 then return end
local position=frame.CanvasPosition local value=math.max(0,(if across then
position.X else position.Y)+step*factor)local canvas=frame.AbsoluteCanvasSize
local extent=if across then canvas.X else canvas.Y if extent>0 then value=math.
min(value,math.max(0,extent-(if across then size.X else size.Y)))end frame.
CanvasPosition=if across then Vector2.new(value,position.Y)else Vector2.new(
position.X,value)active.Move(last)end local function tick()ticker=task.delay(
0.03,function()ticker=nil local active=drag if active then autoScroll(active)
tick()end end)end local function start()local begin=make if not begin or s.owner
:IsDestroyed()then return end make=nil if hold then task.cancel(hold)hold=nil
end local result=begin(origin)if not result then release(false)return end drag=
result swallow=true local node:Instance?=source while node and node~=s.ctx.view
do if node:IsA('ScrollingFrame')then table.insert(locked,{frame=node,value=node.
ScrollingEnabled})node.ScrollingEnabled=false end node=node.Parent end result.
Move(last)if result.Scroll then tick()end end local function owns(e:InputObject)
:boolean local active=pointer return active~=nil and(e==active or(active.
UserInputType==T.MouseButton1 and e.UserInputType==T.MouseMovement))end s.owner:
Give(input.InputChanged:Connect(function(e)if not owns(e)then return end last=
Vector2.new(e.Position.X,e.Position.Y)if drag then drag.Move(last)return end
local touch=(pointer::InputObject).UserInputType==T.Touch if(last-origin).
Magnitude>(if touch then TOUCH_SLOP else MOUSE_SLOP)*s.ctx.scale()then if touch
then release(false)else start()end end end))s.owner:Give(input.InputEnded:
Connect(function(e)local active=pointer if active and(e==active or(active.
UserInputType==T.MouseButton1 and e.UserInputType==T.MouseButton1))then release(
e.UserInputState~=Enum.UserInputState.Cancel)end end))s.owner:Give(input.
InputBegan:Connect(function(e)if drag then if e.KeyCode==Enum.KeyCode.Escape
then release(false)end elseif e.UserInputType==T.MouseButton1 or e.UserInputType
==T.Touch then swallow=false end end))s.owner:Give(input.WindowFocusReleased:
Connect(function()release(false)end))s.owner:Give(function()release(false)end)
return{press=function(event:InputObject,target:GuiObject,begin:(Vector2)->
Drag__DARKLUA_TYPE_X?)local kind=event.UserInputType if drag or(kind~=T.
MouseButton1 and kind~=T.Touch)then return end release(false)swallow=false
pointer,make,source=event,begin,target origin=Vector2.new(event.Position.X,event
.Position.Y)last=origin if kind==T.Touch then hold=task.delay(HOLD,function()
hold=nil start()end)end end,suppressed=function(event:InputObject?)local kind=if
event then event.UserInputType else nil return swallow and(kind==T.MouseButton1
or kind==T.Touch)end,cancel=function()release(false)end}end local function
preview(s:Scope__DARKLUA_TYPE_E,text:string,size:Vector2):
Preview__DARKLUA_TYPE_Z local view=s.ctx.view local sub=UI.child(s,view)local
ghost=UI.frame(sub,view,'DragGhost',UDim2.fromOffset(size.X,size.Y))ghost.ZIndex
=96 local stroke=UI.surface(sub,ghost,Theme.Radius.Control)local label=UI.label(
sub,ghost,text,false,'DragLabel')label.Position=UDim2.fromOffset(12,0)label.Size
=UDim2.new(1,-24,1,0)label.ZIndex=97 local line=UI.frame(sub,view,'DropLine',
UDim2.new())line.ZIndex=97 line.BackgroundTransparency=0 line.Visible=false UI.
round(sub,line,'Pill')UI.paint(sub,function(p)UI.paintFlyout(p,ghost,stroke)line
.BackgroundColor3=p.AccentFillDefault end)local function place(frame:Frame,
position:Vector2)local factor=s.ctx.scale()local corner=view.AbsolutePosition
frame.Position=UDim2.fromOffset((position.X-corner.X)/factor,(position.Y-corner.
Y)/factor)end return{follow=function(position:Vector2)place(ghost,position)end,
mark=function(position:Vector2,extent:Vector2)line.Size=UDim2.fromOffset(extent.
X,extent.Y)place(line,position)line.Visible=true end,destroy=function()sub.owner
:Destroy()end}end local function scroller(s:Scope__DARKLUA_TYPE_E,from:GuiObject
):ScrollingFrame?local node:Instance?=from while node and node~=s.ctx.view do if
node:IsA('ScrollingFrame')then return node end node=node.Parent end return nil
end return table.freeze({new=new,preview=preview,scroller=scroller})end function
__DARKLUA_BUNDLE_MODULES.n():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.n if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.n=v end
return v.c end end do local function __modImpl()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Virtual=__DARKLUA_BUNDLE_MODULES.m()local
Config=__DARKLUA_BUNDLE_MODULES.b()local Reorder=__DARKLUA_BUNDLE_MODULES.n()
local Actions=__DARKLUA_BUNDLE_MODULES.k()local input=game:GetService(
'UserInputService')local gui=game:GetService('GuiService')local navigationKeys:{
[Enum.KeyCode]:boolean}={}for _,key in{Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.
KeyCode.Left,Enum.KeyCode.Right,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadDown,Enum.
KeyCode.DPadLeft,Enum.KeyCode.DPadRight,Enum.KeyCode.PageUp,Enum.KeyCode.
PageDown,Enum.KeyCode.Home,Enum.KeyCode.End,Enum.KeyCode.Tab,Enum.KeyCode.Space,
Enum.KeyCode.Return,Enum.KeyCode.ButtonA}do navigationKeys[key]=true end local
MAX_TRACKED=1000 local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_4,decorate:Decorator__DARKLUA_TYPE_6?):
Handle__DARKLUA_TYPE_5 local pitch=if o.Compact then 32 else 40 local height=
math.max(pitch,(if type(o.Height)=='number'then o.Height else 320)-32)local s=UI
.row(parent,'DataGrid',0)s.host.Size=UDim2.new(1,0,0,height+32)local header=UI.
frame(s,s.host,'Headers',UDim2.new(1,0,0,32))header.ClipsDescendants=true local
strip=UI.frame(s,header,'Columns',UDim2.new())local empty=UI.frame(s,s.host,
'EmptyState',UDim2.new(1,0,0,height))empty.Position=UDim2.fromOffset(0,32)local
setEmpty:(string?,string?)->()do local stack=UI.list(s,empty,4)stack.
HorizontalAlignment=Enum.HorizontalAlignment.Center stack.VerticalAlignment=Enum
.VerticalAlignment.Center local icon=UI.icon(s,empty,o.EmptyIcon,0,0,function(p)
return p.TextSecondary end,32)if icon then icon.LayoutOrder=1 end local title=UI
.label(s,empty,'',false,'EmptyTitle')title.LayoutOrder=2 title.FontFace=Theme.
Typography.SemiBoldFace title.TextXAlignment=Enum.TextXAlignment.Center title.
Size=UDim2.new(1,-24,0,22)local text=UI.label(s,empty,'',true,'EmptyText')text.
LayoutOrder=3 text.TextXAlignment=Enum.TextXAlignment.Center text.TextWrapped=
true text.TextTruncate=Enum.TextTruncate.None text.AutomaticSize=Enum.
AutomaticSize.Y text.Size=UDim2.new(1,-24,0,18)Flux.create(s.owner,
'UISizeConstraint',text,function(c:UISizeConstraint)c.MaxSize=Vector2.new(360,
10000)end)setEmpty=function(heading:string?,message:string?)title.Text=heading
or''title.Visible=title.Text~=''text.Text=message or(if title.Visible then''else
'No items')text.Visible=text.Text~=''end setEmpty(o.EmptyTitle,o.EmptyText or
'No items')end local bar=UI.frame(s,s.host,'Loading',UDim2.new(1,0,0,3))bar.
ZIndex=5 bar.ClipsDescendants=true local fill=UI.frame(s,bar,'Progress',UDim2.
fromScale(0.35,1))fill.BackgroundTransparency=0 UI.paint(s,function(p)fill.
BackgroundColor3=p.AccentFillDefault end)UI.round(s,fill,'Pill')local rule=UI.
frame(s,header,'HeaderRule',UDim2.new())rule.AnchorPoint=Vector2.new(0,1)rule.
Position=UDim2.fromScale(0,1)rule.BackgroundTransparency=0 UI.paint(s,function(p
)rule.BackgroundColor3=p.Divider rule.Size=UDim2.fromScale(1,Theme.StrokeWidth/s
.ctx.scale()/32)end)local loading,setLoading=Flux.signal(o.Loading==true)local
anim:Tween?=nil local function stop()if anim then anim:Cancel()anim:Destroy()
anim=nil end end s.owner:Give(stop)local items:{Row__DARKLUA_TYPE__}=o.Items or{
}local source=o.DataSource local count=0 local order:{number}={}local groups:{[
number]:string}={}local collapsed:{[string]:boolean}={}local refresh:(boolean?
)->()local sortId,direction='','None'::Direction__DARKLUA_TYPE_2 local function
get(i:number):Row__DARKLUA_TYPE__ local group=groups[i]if group then return{
Group=group,Expanded=not collapsed[group]}end return if source then source:Get(i
)else items[order[i]or i]end local function enabled(i:number):boolean return
groups[i]==nil and i%1==0 and i>=1 and i<=count and(not o.Disabled or not o.
Disabled(i,get(i)))end local widths:{[string]:number}={}local endColumn,
setEndColumn=Flux.signal('')local manual:{[string]:number}={}local headers:{
TextButton}={}local headings:{TextLabel}={}local arrows:{GuiObject}={}local
hidden:{[string]:boolean}={}local sequence:{number}={}for j,c in o.Columns do
hidden[c.Id]=c.Hidden==true or nil sequence[j]=j end local selected,set=Flux.
signal({}::{[number]:boolean})local anchor,cursor=1,1 local extended=o.
SelectionMode=='Extended'local remembered:{[number]:Key__DARKLUA_TYPE_0}={}local
function remember()table.clear(remembered)local keyOf=o.Key if not keyOf then
return end local tracked=0 for i in selected()do tracked+=1 if tracked>
MAX_TRACKED then table.clear(remembered)return end local key=keyOf(get(i))if key
~=nil then remembered[i]=key end end end local function read():{number}local
result:{number}={}for i in selected()do table.insert(result,i)end table.sort(
result)return result end local function commit(nextSet:{[number]:boolean})if s.
owner:IsDestroyed()then return end local old=selected()local changed=false for i
in old do if not nextSet[i]then changed=true break end end if not changed then
for i in nextSet do if not old[i]then changed=true break end end end if not
changed then return end set(nextSet)remember()if o.SelectionChanged then o.
SelectionChanged(read())end end local function selectRow(i:number,ctrl:boolean,
shift:boolean)if not enabled(i)then return end cursor=i local result=if extended
and ctrl then table.clone(selected())else{}if extended and shift then for j=math
.min(i,anchor),math.max(i,anchor)do if enabled(j)then result[j]=true end end
else anchor=i if result[i]then result[i]=nil else result[i]=true end end commit(
result)end local function control():boolean return input:IsKeyDown(Enum.KeyCode.
LeftControl)or input:IsKeyDown(Enum.KeyCode.RightControl)end local function
shift():boolean return input:IsKeyDown(Enum.KeyCode.LeftShift)or input:
IsKeyDown(Enum.KeyCode.RightShift)end local function invoke(i:number)if o.
RowInvoked and enabled(i)then o.RowInvoked(i,get(i))end end local frozen=math.
clamp(math.floor(o.FrozenColumns or 0),0,math.max(0,#o.Columns-1))local
frozenWidth=0 local offset=0 local layers:{[Frame]:Frame}={}local function layer
(sub:Scope__DARKLUA_TYPE_E,host:GuiObject):(GuiObject,GuiObject)if frozen==0
then return host,host end local fixed=UI.frame(sub,host,'Frozen',UDim2.new())
local clip=UI.frame(sub,host,'MovingClip',UDim2.new())clip.ClipsDescendants=true
local moving=UI.frame(sub,clip,'Moving',UDim2.fromScale(1,1))layers[fixed]=
moving sub.owner:Give(function()layers[fixed]=nil end)return fixed,moving end
local function alignLayers()for fixed,moving in layers do fixed.Position=UDim2.
fromOffset(if frozenWidth>0 then offset else 0,0)fixed.Size=UDim2.new(0,
frozenWidth,1,0)local clip=moving.Parent::Frame clip.Position=UDim2.fromOffset(
offset+frozenWidth,0)clip.Size=UDim2.new(1,-frozenWidth,1,0)moving.Position=
UDim2.fromOffset(-offset-frozenWidth,0)end end local pinnedHeaders,movingHeaders
=layer(s,strip)local mounted:{[number]:{TextLabel}}={}local editor:
Scope__DARKLUA_TYPE_E?=nil local function cancelEdit()if editor then local old=
editor editor=nil old.owner:Destroy()end end local beginEdit:(unknown,number,
string)->boolean local function expand(_:unknown,name:string,open:boolean)if s.
owner:IsDestroyed()then return end collapsed[name]=not open commit({})refresh(
true)end local selecting:number?=nil local dragged=false local lastColumn=1
local last,time=0,0 local viewport:ScrollingFrame local rowFocus:Frame?=nil
local keyboard=false local function holdSelection()if s.owner:IsDestroyed()then
return end local sideways=if o.GroupBy or o.RowExpand then viewport else nil
viewport.NextSelectionUp=if cursor>1 and count>0 then viewport else nil::any
viewport.NextSelectionDown=if cursor<count then viewport else nil::any viewport.
NextSelectionLeft=sideways::any viewport.NextSelectionRight=sideways::any end
local function placeFocus()local ring=rowFocus if not ring then return end ring.
Visible=keyboard and gui.SelectedObject==viewport and count>0 if ring.Visible
then ring.Position=UDim2.fromOffset(offset+1,(cursor-1)*pitch+1)ring.Size=UDim2.
fromOffset(math.floor(viewport.AbsoluteSize.X/s.ctx.scale())-2,pitch-2)end end
local function focusPointer()keyboard=false s.ctx.pointerFocus=viewport gui.
SelectedObject=viewport placeFocus()task.defer(holdSelection)end local window=
Virtual.new(s,s.host,height,pitch,function(sub,frame)local row,select=UI.
ghostButton(sub,frame,'GridRow',UDim2.fromScale(1,1))row.Selectable=false local
selection=UI.rowSelection(sub,row,select)local bindDecoration=if decorate then
decorate(sub,row)else nil if o.Dividers then UI.cardDivider(sub,frame,
'RowDivider')end local fixed,moving=layer(sub,row)local groupTitle:TextLabel?=
nil local groupArrow:Frame?=nil if o.GroupBy then groupTitle=UI.label(sub,row,''
,false,'GroupTitle')groupTitle.FontFace=Theme.Typography.SemiBoldFace groupTitle
.Size=UDim2.new(1,-44,1,0)groupTitle.Position=UDim2.fromOffset(36,0)groupArrow=
UI.glyph(sub,row,'chevronRight',13,math.round((pitch-12)/2),nil,12)end local
cells:{TextLabel}={}local tones:{[number]:Tone__DARKLUA_TYPE_C}={}local glyphs:{
[number]:{scope:Scope__DARKLUA_TYPE_E,key:string,icon:GuiObject?}}={}for j,c in
o.Columns do local cell=UI.label(sub,if j<=frozen then fixed else moving,'',
false,c.Id)cell.TextXAlignment=c.Align or Enum.TextXAlignment.Left cell.
TextTruncate=Enum.TextTruncate.AtEnd if o.CellTooltip then UI.tooltip(sub,cell,
function()return if cell.TextFits then''else cell.Text end)end cells[j]=cell end
local index=0 local disabled=false sub.owner:Give(function()if mounted[index]==
cells then mounted[index]=nil end end)if extended and o.DragSelect~=false then
sub.owner:Give(row.MouseButton1Down:Connect(function()dragged=false if enabled(
index)and not control()and not shift()then selecting=index end end))sub.owner:
Give(row.MouseEnter:Connect(function()local start=selecting if start and
enabled(index)and(index~=start or dragged)then anchor=start dragged=true
focusPointer()selectRow(index,false,true)end end))end local function paint(snap:
boolean)local p=UI.palette(s)selection(selected()[index]==true,o.AlternatingRows
==true and index%2==0,snap)for j,cell in cells do cell.TextColor3=if disabled
then p.TextDisabled else UI.toneColor(p,tones[j])end end Flux.effect(sub.owner,
function()paint(false)end)sub.owner:Give(row.Activated:Connect(function(event)if
dragged and event and event.UserInputType==Enum.UserInputType.MouseButton1 then
dragged=false return end local group=groups[index]if group then cursor=index
focusPointer()expand(nil,group,collapsed[group]==true)return end if disabled
then return end focusPointer()selectRow(index,control(),shift())if o.RowClicked
then o.RowClicked(index,get(index))end local now=os.clock()local col=1 if event
and event.Position then local x=(event.Position.X-viewport.AbsolutePosition.X)/s
.ctx.scale()if x>=frozenWidth then x+=offset end for _,j in sequence do x-=
widths[o.Columns[j].Id]if x<0 then col=j break end end end if o.CellClicked and
o.Columns[col]then o.CellClicked(index,get(index),o.Columns[col].Id)end if last
==index and lastColumn==col and now-time<0.4 then if not o.Columns[col]or not
beginEdit(nil,index,o.Columns[col].Id)then invoke(index)end last=0 else
lastColumn=col last=index time=now end end))sub.owner:Give(row.InputBegan:
Connect(function(event)if groups[index]or disabled or event.UserInputType~=Enum.
UserInputType.MouseButton2 then return end local pos=Vector2.new(event.Position.
X,event.Position.Y)if o.RowContextRequested then o.RowContextRequested(index,pos
)end if o.RowMenu then Actions.menuFlyout(sub,{Position=pos,Items=o.RowMenu(
index,get(index))})end end))return function(i:number)if editor and table.find(
cells,editor.host::TextLabel)then cancelEdit()end if mounted[index]==cells then
mounted[index]=nil end index=i mounted[index]=cells local data=get(i)local group
=groups[i]if groupTitle and groupArrow then row.Selectable=group~=nil groupTitle
.Visible=group~=nil groupArrow.Visible=group~=nil groupTitle.Text=group or''
groupArrow.Rotation=if group and not collapsed[group]then 90 else 0 for j,cell
in cells do cell.Visible=group==nil local glyph=glyphs[j]if glyph and glyph.icon
then glyph.icon.Visible=group==nil end end end disabled=group==nil and o.
Disabled~=nil and o.Disabled(i,data)row.Interactable=not disabled if
bindDecoration then bindDecoration(data)end if group then paint(true)return end
local x=0 for _,j in sequence do local c=o.Columns[j]local cell=cells[j]local w=
widths[c.Id]local value=data[c.Id]local shown=not hidden[c.Id]local tone=if c.
Tone then c.Tone(value,data)else nil tones[j]=tone::Tone__DARKLUA_TYPE_C local
inset=0 if c.Icon then local name=if shown then c.Icon(value,data)else nil local
key=(name or'')..'/'..(tone or'')local glyph=glyphs[j]if not glyph or glyph.key
~=key then if glyph then glyph.scope.owner:Destroy()end local scope=UI.child(sub
,cell.Parent::GuiObject)glyph={scope=scope,key=key,icon=UI.icon(scope,scope.host
,name,0,0,function(p)return UI.toneColor(p,tone or'Secondary')end,16)}glyphs[j]=
glyph end if glyph.icon then glyph.icon.Visible=true glyph.icon.Position=UDim2.
fromOffset(x+12,(pitch-16)/2)inset=24 end end cell.Visible=shown cell.Position=
UDim2.fromOffset(x+12+inset,0)cell.Size=UDim2.fromOffset(math.max(0,w-24-inset),
pitch)cell.Text=if c.Format then c.Format(value)elseif value==nil then''else
tostring(value)if c.Render then c.Render(cell,value,data)end x+=w end paint(true
)end end)viewport=window.view beginEdit=function(_:unknown,i:number,id:string)if
s.owner:IsDestroyed()or not enabled(i)then return false end for j,c in o.Columns
do local save=c.CommitEdit if c.Id~=id or not save then continue end cancelEdit(
)window.scroll(i)local cell=mounted[i][j]if j>frozen or frozenWidth==0 then
local x=cell.Position.X.Offset-12 local visible=viewport.AbsoluteSize.X/s.ctx.
scale()local target=math.max(0,math.min(x-frozenWidth,math.max(offset,x+widths[
id]-visible)))viewport.CanvasPosition=Vector2.new(target,viewport.CanvasPosition
.Y)end local data=get(i)local sub=UI.child(s,cell)editor=sub local box,shell=UI.
field(sub,cell,c.Header,8,false,'CellEditor')shell.ZIndex=8 shell.Position=UDim2
.fromOffset(-10,1)shell.Size=UDim2.new(1,20,1,-2)box.Text=if data[id]==nil then
''else tostring(data[id])sub.owner:Give(input.InputBegan:Connect(function(e)if e
.KeyCode==Enum.KeyCode.Escape then cancelEdit()end end))sub.owner:Give(box.
FocusLost:Connect(function(enter)if sub.owner:IsDestroyed()then return end local
value=box.Text cancelEdit()if enter then save(data,value,i)refresh(true)end end)
)box:CaptureFocus()return true end return false end viewport.Selectable=true
viewport.Position=UDim2.fromOffset(0,32)viewport.SelectionImageObject=UI.frame(s
,viewport,'NoFocusOutline',UDim2.new())do local ring=UI.frame(s,viewport,
'RowFocus',UDim2.new())ring.ZIndex=6 ring.Visible=false UI.round(s,ring,Theme.
Radius.Control)local stroke=UI.hairline(s.owner,ring,s.ctx.scale)UI.paint(s,
function(p)stroke.Color=p.TextPrimary stroke.Thickness=2/s.ctx.scale()end)
rowFocus=ring end s.owner:Give(gui:GetPropertyChangedSignal('SelectedObject'):
Connect(function()placeFocus()if gui.SelectedObject==viewport then task.defer(
holdSelection)end end))local function pin()offset=viewport.CanvasPosition.X/s.
ctx.scale()strip.Position=UDim2.fromOffset(-offset,0)alignLayers()placeFocus()
end s.owner:Give(viewport:GetPropertyChangedSignal('CanvasPosition'):Connect(pin
))local budget=false local extentOnly=false local function layout()if s.owner:
IsDestroyed()then return end cancelEdit()local available=math.floor(header.
AbsoluteSize.X/s.ctx.scale())local viewportWidth=available local stars=0 local
samples:{Row__DARKLUA_TYPE__}={}local function measure(c:Column__DARKLUA_TYPE_3)
:number local w=UI.textWidth(c.Header)+42 local extra=if c.Icon then 48 else 24
for i=1,math.min(count,o.AutoSizeSample or 32)do if groups[i]then continue end
local data=samples[i]or get(i)samples[i]=data local v=data[c.Id]w=math.max(w,UI.
textWidth(if c.Format then c.Format(v)elseif v==nil then''else tostring(v))+
extra)end return w end for _,c in o.Columns do if hidden[c.Id]then widths[c.Id]=
0 continue end local w=manual[c.Id]or c.Width or'*'local min=math.max(28,c.
MinWidth or 48)if type(w)=='number'then widths[c.Id]=math.max(min,w)elseif
string.lower(w)=='auto'then if not extentOnly or not widths[c.Id]then widths[c.
Id]=math.max(min,measure(c))end else widths[c.Id]=min stars+=1 end available-=
widths[c.Id]end local x=0 local last=''for position,j in sequence do local c=o.
Columns[j]if not hidden[c.Id]then last=c.Id end if not hidden[c.Id]and not
manual[c.Id]and(c.Width==nil or(type(c.Width)=='string'and string.lower(c.Width)
~='auto'))then local extra=math.floor(math.max(available,0)/math.max(1,stars))
widths[c.Id]+=extra available-=extra stars-=1 end headers[j].Visible=not hidden[
c.Id]headers[j].Position=UDim2.fromOffset(x,0)headers[j].Size=UDim2.fromOffset(
widths[c.Id],32)arrows[j].Visible=sortId==c.Id and direction~='None'headings[j].
Size=UDim2.new(1,if arrows[j].Visible then-40 else-24,1,0)arrows[j].Rotation=if
direction=='Ascending'then 180 else 0 headings[j].TextColor3=if arrows[j].
Visible then UI.palette(s).TextPrimary else UI.palette(s).TextSecondary x+=
widths[c.Id]if position==frozen then frozenWidth=if x+72<=viewportWidth then x
else 0 end end setEndColumn(last)strip.Size=UDim2.fromOffset(x,32)empty.Visible=
count==0 and not loading()window.refresh(count,if x>viewportWidth then x else
nil,extentOnly,budget)pin()budget=false extentOnly=false end refresh=function(
force:boolean?)if s.owner:IsDestroyed()then return end local previous=count
count=if source then source:Count()else#items if count~=previous then task.
defer(holdSelection)end extentOnly=source~=nil and not force and previous>0 and
previous~=count table.clear(order)if not source and o.ClientSort and direction~=
'None'then for i=1,count do order[i]=i end table.sort(order,function(a,b)local x
,y=items[a][sortId],items[b][sortId]if direction=='Descending'then x,y=y,x end
if type(x)=='number'and type(y)=='number'then return x<y end if type(x)~=type(y)
then return type(x)<type(y)end return tostring(x)<tostring(y)end)end local
groupBy=o.GroupBy if groupBy then assert(not source,
'GroupBy requires array Items')local buckets:{[string]:{number}}={}local keys:{
string}={}for i=1,count do local original=order[i]or i local key=groupBy(items[
original])if not buckets[key]then buckets[key]={}table.insert(keys,key)end table
.insert(buckets[key],original)end table.clear(groups)table.clear(order)count=0
for _,key in keys do count+=1 groups[count]=key if not collapsed[key]then for _,
idx in buckets[key]do count+=1 order[count]=idx end end end end if o.Key and not
extentOnly and next(remembered)then local moved:{[number]:boolean}={}local
cursorKey,anchorKey=remembered[cursor],remembered[anchor]local wanted:{[
Key__DARKLUA_TYPE_0]:boolean?}={}local missing=0 for _,key in remembered do
wanted[key]=true missing+=1 end local function place(i:number,key:
Key__DARKLUA_TYPE_0)wanted[key]=nil missing-=1 moved[i]=true if key==cursorKey
then cursor=i end if key==anchorKey then anchor=i end end local find=if source
then source.IndexOf else nil if source and find then for _,key in table.clone(
remembered)do local i=find(source,key)if i and i>=1 and i<=count then place(i,
key)end end elseif source then for i,key in table.clone(remembered)do if i<=
count and o.Key(get(i))==key then place(i,key)end end else for i=1,count do if
missing==0 then break end if not groups[i]then local key=o.Key(get(i))if key~=
nil and wanted[key]then place(i,key)end end end end if missing==0 then set(moved
)remember()else commit(moved)end end cursor=math.clamp(cursor,1,math.max(count,1
))anchor=math.min(anchor,math.max(count,1))local trimmed:{[number]:boolean}?=nil
for i in selected()do if i>count or groups[i]or(o.Disabled and not extentOnly
and not enabled(i))then trimmed=trimmed or table.clone(selected())trimmed[i]=nil
end end if trimmed then commit(trimmed)end layout()end local function setSort(_:
unknown,id:string,order:Direction__DARKLUA_TYPE_2)if s.owner:IsDestroyed()or(
sortId==id and direction==order)then return end for _,c in o.Columns do if c.Id
==id and c.Sortable~=false then direction=order sortId=id local changed=o.
SortChanged if changed then changed(id,direction)end refresh(true)return end end
end local function sort(_:unknown,id:string)setSort(nil,id,if sortId~=id or
direction=='None'then'Ascending'elseif direction=='Ascending'then'Descending'
else'None')end local function resize(_:unknown,id:string,w:number)manual[id]=
math.round(w)layout()end local function fit(_:unknown,id:string)for j,c in o.
Columns do if c.Id~=id or hidden[id]then continue end local w=UI.textWidth(c.
Header)+42 for i,cells in mounted do if not groups[i]then w=math.max(w,UI.
textWidth(cells[j].Text)+(if c.Icon then 50 else 26))end end resize(nil,id,math.
min(w,600))return end end local function visibleColumns():number local n=0 for _
,c in o.Columns do if not hidden[c.Id]then n+=1 end end return n end local
function setVisible(_:unknown,id:string,visible:boolean)if s.owner:IsDestroyed()
or(hidden[id]==nil)==visible or(not visible and visibleColumns()<=1)then return
end hidden[id]=if visible then nil else true layout()end local function
copySelection(_:unknown):string local lines:{string}={}for _,i in read()do local
data=get(i)local fields:{string}={}for _,j in sequence do local c=o.Columns[j]if
not hidden[c.Id]then local v=data[c.Id]table.insert(fields,if c.Format then c.
Format(v)elseif v==nil then''else tostring(v))end end table.insert(lines,table.
concat(fields,'\t'))end local text=table.concat(lines,'\n')if o.Copy and#lines>0
then o.Copy(text)end return text end local function columnOrder():{string}local
ids:{string}={}for i,j in sequence do ids[i]=o.Columns[j].Id end return ids end
local function arrange(nextSequence:{number})local changed=false for i,j in
nextSequence do changed=changed or sequence[i]~=j end if not changed or s.owner:
IsDestroyed()then return end sequence=nextSequence layout()if o.ColumnsReordered
then o.ColumnsReordered(columnOrder())end end local function sameRegion(a:number
,b:number):boolean return(a<=frozen)==(b<=frozen)end local function moveColumn(j
:number,before:number?)if before==j then return end local nextSequence=table.
clone(sequence)table.remove(nextSequence,table.find(nextSequence,j)::number)
local at=if before then table.find(nextSequence,before)else nil table.insert(
nextSequence,at or(if j<=frozen then frozen else#nextSequence+1),j)arrange(
nextSequence)end local function setColumnOrder(_:unknown,ids:{string})local
nextSequence:{number}={}local placed:{[number]:boolean}={}local function place(j
:number)if not placed[j]then placed[j]=true table.insert(nextSequence,j)end end
for _,fixed in{true,false}do for _,id in ids do for j,c in o.Columns do if c.Id
==id and(j<=frozen)==fixed then place(j)end end end for _,j in sequence do if(j
<=frozen)==fixed then place(j)end end end arrange(nextSequence)end local
function neighbour(j:number,step:number):number?local i=(table.find(sequence,j)
::number)+step while sequence[i]and sameRegion(sequence[i],j)do if not hidden[o.
Columns[sequence[i] ].Id]then return sequence[i]end i+=step end return nil end
local function movable(j:number):boolean return o.ReorderColumns~=false and o.
Columns[j].Reorderable~=false end local reorder=Reorder.new(s)local function
dragColumn(j:number,start:Vector2):Drag__DARKLUA_TYPE_X?local c=o.Columns[j]
local fixed=j<=frozen local grab=start-headers[j].AbsolutePosition local ghost=
Reorder.preview(s,c.Header,Vector2.new(widths[c.Id],32))local target:number?=nil
headings[j].TextTransparency=0.6 return{Scroll=if fixed and frozenWidth>0 then
nil else viewport,Horizontal=true,Inset=frozenWidth,Move=function(at:Vector2)
local factor=s.ctx.scale()ghost.follow(Vector2.new(at.X-grab.X,header.
AbsolutePosition.Y))local x=(at.X-header.AbsolutePosition.X)/factor local left,
edge=0,0 target=nil for _,other in sequence do local width=widths[o.Columns[
other].Id]if sameRegion(other,j)and width>0 then local drawn=if other<=frozen
and frozenWidth>0 then left else left-offset if x<drawn+width/2 then target,edge
=other,drawn break end edge=drawn+width end left+=width end local limit=math.
max(1,header.AbsoluteSize.X/factor-1)local line=math.clamp(edge,1,limit)-1 ghost
.mark(header.AbsolutePosition+Vector2.new(line*factor,0),Vector2.new(2,32))end,
Finish=function(apply:boolean)ghost.destroy()headings[j].TextTransparency=0 if
apply then moveColumn(j,target)end end}end local function headerMenu(j:number,
position:Vector2)local c=o.Columns[j]local items:{MenuItem__DARKLUA_TYPE_M}={}if
c.Sortable~=false then local current:Direction__DARKLUA_TYPE_2=if sortId==c.Id
then direction else'None'for _,order in{'Ascending','Descending'}::{
Direction__DARKLUA_TYPE_2}do table.insert(items,{Title='Sort '..string.lower(
order),Checked=current==order,Callback=function()setSort(nil,c.Id,order)end})end
table.insert(items,{Title='Clear sort',Disabled=current=='None',Callback=
function()setSort(nil,c.Id,'None')end})table.insert(items,{Separator=true})end
if c.Resizable~=false then table.insert(items,{Title='Size to fit',Callback=
function()fit(nil,c.Id)end})end if movable(j)then local before,after=neighbour(j
,-1),neighbour(j,1)table.insert(items,{Title='Move left',Disabled=before==nil,
Callback=function()moveColumn(j,before)end})table.insert(items,{Title=
'Move right',Disabled=after==nil,Callback=function()local beyond=sequence[(table
.find(sequence,after::number)::number)+1]moveColumn(j,if beyond and sameRegion(
beyond,j)then beyond else nil)end})end table.insert(items,{Title='Hide column',
Disabled=visibleColumns()<=1,Callback=function()setVisible(nil,c.Id,false)end})
local columns:{MenuItem__DARKLUA_TYPE_M}={}for _,index in sequence do local
column=o.Columns[index]table.insert(columns,{Title=column.Header,Toggle=true,
Checked=not hidden[column.Id],CheckedChanged=function(on:boolean)setVisible(nil,
column.Id,on)end})end table.insert(items,{Title='Columns',Items=columns})Actions
.menuFlyout(s,{Position=position,Items=items,AlignLeft=true})end local gripId,
gripTime='',0 local drag:{id:string,x:number,width:number,event:InputObject}?=
nil for j,c in o.Columns do local button=UI.ghostButton(s,if j<=frozen then
pinnedHeaders else movingHeaders,'Header_'..c.Id,UDim2.new())headers[j]=button
local label=UI.label(s,button,c.Header,false)headings[j]=label UI.paint(s,
function(p)label.TextColor3=p.TextSecondary end)label.TextXAlignment=c.Align or
Enum.TextXAlignment.Left button.Selectable=c.Sortable~=false label.Position=
UDim2.fromOffset(12,0)label.Size=UDim2.new(1,-24,1,0)local arrow=UI.glyph(s,
button,'down',0,0,function(p)return p.TextSecondary end,12)arrow.Position=UDim2.
new(1,-24,0,10)arrows[j]=arrow s.owner:Give(button.Activated:Connect(function(
event)if not reorder.suppressed(event)then sort(nil,c.Id)end end))if o.
HeaderMenu~=false then s.owner:Give(button.InputBegan:Connect(function(e)if e.
UserInputType==Enum.UserInputType.MouseButton2 then headerMenu(j,Vector2.new(e.
Position.X,e.Position.Y))end end))end if movable(j)then s.owner:Give(button.
InputBegan:Connect(function(e)local edge=button.AbsolutePosition.X+button.
AbsoluteSize.X-9*s.ctx.scale()if c.Resizable==false or e.Position.X<edge then
reorder.press(e,button,function(start)return dragColumn(j,start)end)end end))end
if c.Resizable~=false then local grip=UI.ghostButton(s,button,'Resize_'..c.Id,
UDim2.new(0,9,1,0))grip.Selectable=false UI.resizeHint(s,grip,false)grip.
Position=UDim2.new(1,-9,0,0)grip.ZIndex=3 local line=UI.frame(s,grip,'Edge',
UDim2.new(1/9,0,0,16))local highlight=UI.tween(s,line)local over=false local
function paintEdge()local p=UI.palette(s)local f=s.ctx.scale()local thickness=if
over then math.max(2,math.round(2*f))else 1 line.BackgroundTransparency=if over
or endColumn()~=c.Id then 0 else 1 highlight({BackgroundColor3=if over then p.
AccentFillDefault else p.Divider,Size=UDim2.new(thickness/f/9,0,0,if over then
24 else 16)},Theme.Motion.Hover)end line.AnchorPoint=Vector2.new(0,0.5)line.
Position=UDim2.new(0,4,0.5,0)Flux.effect(s.owner,paintEdge)s.owner:Give(grip.
MouseEnter:Connect(function()over=true paintEdge()end))s.owner:Give(grip.
MouseLeave:Connect(function()over=false paintEdge()end))s.owner:Give(grip.
InputBegan:Connect(function(e)if e.UserInputType==Enum.UserInputType.
MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then local now=os.
clock()if gripId==c.Id and now-gripTime<0.4 then gripId=''drag=nil fit(nil,c.Id)
return end gripId,gripTime=c.Id,now drag={id=c.Id,x=e.Position.X,width=widths[c.
Id],event=e}end end))end end s.owner:Give(input.WindowFocusReleased:Connect(
function()drag=nil selecting=nil dragged=false end))s.owner:Give(input.
InputChanged:Connect(function(e)local d=drag if d and(d.event==e or(d.event.
UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==Enum.
UserInputType.MouseMovement))then resize(nil,d.id,d.width+(e.Position.X-d.x)/s.
ctx.scale())end end))s.owner:Give(input.InputEnded:Connect(function(e)if e.
UserInputType==Enum.UserInputType.MouseButton1 then selecting=nil end if drag
and(e==drag.event or e.UserInputType==Enum.UserInputType.MouseButton1)then drag=
nil end end))Flux.effect(s.owner,function()local p=UI.palette(s)for j,heading in
headings do heading.TextColor3=if arrows[j].Visible then p.TextPrimary else p.
TextSecondary end end)s.owner:Give(input.InputBegan:Connect(function(e)if e.
UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.
UserInputType.Touch then keyboard=false placeFocus()elseif navigationKeys[e.
KeyCode]then keyboard=true if s.ctx.pointerFocus==viewport then s.ctx.
pointerFocus=nil end placeFocus()end if gui.SelectedObject~=viewport or s.ctx.
popup or input:GetFocusedTextBox()or not s.ctx.canUseShortcuts()then return end
local k=e.KeyCode local K=Enum.KeyCode local target=cursor local page=math.
floor(height/pitch)if k==K.C and control()then copySelection(nil)return elseif k
==K.A and control()and extended then local all={}for i=1,count do if enabled(i)
then all[i]=true end end commit(all)return elseif o.GroupBy and(k==K.Left or k==
K.DPadLeft or k==K.Right or k==K.DPadRight)then local i=cursor while i>0 and not
groups[i]do i-=1 end if i>0 then local open=k==K.Right or k==K.DPadRight local
name=groups[i]if(collapsed[name]==true)==open then cursor=i expand(nil,name,open
)window.scroll(i)end end return elseif o.RowExpand and(k==K.Left or k==K.
DPadLeft or k==K.Right or k==K.DPadRight)then if cursor<=count then o.RowExpand(
cursor,get(cursor),k==K.Right or k==K.DPadRight)end return elseif k==K.F2 then
for _,j in sequence do local c=o.Columns[j]if c.CommitEdit then beginEdit(nil,
cursor,c.Id)break end end return elseif k==K.Return or k==K.ButtonA then local
name=groups[cursor]if name then expand(nil,name,collapsed[name]==true)else
invoke(cursor)end return elseif k==K.Space then selectRow(cursor,extended,shift(
))return elseif k==K.Up or k==K.DPadUp then target-=1 elseif k==K.Down or k==K.
DPadDown then target+=1 elseif k==K.PageUp then target-=page elseif k==K.
PageDown then target+=page elseif k==K.Home then target=1 elseif k==K.End then
target=count else return end local step=if k==K.Home then 1 elseif k==K.End or
target<cursor then-1 else 1 target=math.clamp(target,1,math.max(1,count))while
target>=1 and target<=count and not enabled(target)do target+=step end if target
>=1 and target<=count then cursor=target window.scroll(target)if not control()or
shift()then selectRow(target,control(),shift())end placeFocus()task.defer(
holdSelection)end end))s.owner:Give(function()if s.ctx.pointerFocus==viewport
then s.ctx.pointerFocus=nil end if gui.SelectedObject==viewport then gui.
SelectedObject=nil end end)s.owner:Give(header:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(layout))Flux.effect(s.owner,function()stop()bar.Visible=
loading()empty.Visible=count==0 and not bar.Visible fill.Position=UDim2.
fromScale(0.325,0)if loading()and(not s.ctx.continuousMotion or s.ctx.
continuousMotion())then fill.Position=UDim2.fromScale(-0.35,0)local t=game:
GetService('TweenService'):Create(fill,TweenInfo.new(1.4,Enum.EasingStyle.Linear
,Enum.EasingDirection.Out,-1),{Position=UDim2.fromScale(1,0)})anim=t t:Play()end
end)refresh()if o.Height=='Fill'then UI.fillHeight(s,o.MinHeight,function(total)
height=math.max(pitch,total-32)s.host.Size=UDim2.new(1,0,0,height+32)empty.Size=
UDim2.new(1,0,0,height)window.resize(height)end)end local function assign(_:
unknown,list:{number})if s.owner:IsDestroyed()then return end local result={}for
_,i in list do if enabled(i)then result[i]=true cursor=i anchor=i if not
extended then break end end end commit(result)end local config,id=o.Config,o.Id
if config and id then config:Register(id,{GetValue=function(_)return read()end,
SetValue=assign})s.owner:Give(function()config:Unregister(id)end)end return{
BeginEdit=beginEdit,SetGroupExpanded=expand,GetSelected=function(_)return read()
end,SetSelected=assign,ScrollIntoView=function(_,i)window.scroll(i)end,
SetLoading=function(_,v)setLoading(v)end,SetEmpty=function(_,title,message)if
not s.owner:IsDestroyed()then setEmpty(title,message)end end,Refresh=function(_,
force)budget=true refresh(force)end,Sort=sort,SetSort=setSort,GetSort=function(_
)return if direction=='None'then nil else sortId,direction end,SetColumnVisible=
setVisible,IsColumnVisible=function(_,key)return hidden[key]==nil end,FitColumn=
fit,GetColumnOrder=function(_)return columnOrder()end,SetColumnOrder=
setColumnOrder,CopySelection=copySelection,GetRow=function(_,i)return get(i)end,
SetColumnWidth=resize,GetColumnWidth=function(_,key)return widths[key]end,
Destroy=function(_)s.owner:Destroy()end}end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.o():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.o if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.o=v end return v.c end end do local function
__modImpl()local Actions=__DARKLUA_BUNDLE_MODULES.k()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Grid=
__DARKLUA_BUNDLE_MODULES.o()local typeIcons:{[string]:string}={string='text',
number='number',boolean='checkbox',table='braces',['function']='code',thread=
'code',Instance='cube',userdata='cube',EnumItem='tag',['nil']=''}local INDENT=12
local function new(s:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_8):
Handle__DARKLUA_TYPE_9 local properties=o.Properties local collapsed:{[string]:
boolean}={}local rows:{Row__DARKLUA_TYPE__}={}local filter=''local nested:{[
string]:boolean}={}local grid:Handle__DARKLUA_TYPE_5 local function value(p:
Property__DARKLUA_TYPE_7):string return if p.Format then p.Format(p.Value)else
tostring(p.Value)end local function property(row:Row__DARKLUA_TYPE__):
Property__DARKLUA_TYPE_7?return if type(row.Index)=='number'then properties[row.
Index]else nil end local function toggleNode(row:Row__DARKLUA_TYPE__,open:
boolean?)local p=property(row)if p and p.Expanded~=nil and o.Toggled and p.
Expanded~=open then o.Toggled(p,not p.Expanded)end end local glyphs=o.TypeGlyphs
~=false local function indent(row:Row__DARKLUA_TYPE__):number local depth=if
type(row.Depth)=='number'then row.Depth else 0 return 10+depth*INDENT+(if row.
Nested then 22 else 0)end local function decorate(sub:Scope__DARKLUA_TYPE_E,row:
TextButton)local rule=UI.cardDivider(sub,sub.host::Frame,'CategoryRule')local
arrow=UI.glyph(sub,row,'down',0,0,function(p)return p.TextSecondary end,12)arrow
.Name='CategoryChevron'arrow.Position=UDim2.new(1,-25,0.5,-6)local turn,cancel=
UI.tween(sub,arrow)local toggle=UI.ghostButton(sub,row,'ExpandProperty',UDim2.
fromOffset(22,22))toggle.ZIndex=2 toggle.Selectable=false local branch=UI.glyph(
sub,toggle,'chevronRight',5,5,function(p)return p.TextSecondary end,12)local
spin,stopSpin=UI.tween(sub,branch)local letter=UI.label(sub,row,'',true,
'PropertyType')letter.Size=UDim2.new(0,16,1,0)letter.TextXAlignment=Enum.
TextXAlignment.Center letter.FontFace=Theme.Typography.MediumFace local
iconScope=UI.child(sub,row)local icon:GuiObject?=nil local shownIcon=''local
current:Row__DARKLUA_TYPE__={}local previous:unknown=nil local expanded=false
sub.owner:Give(toggle.Activated:Connect(function()toggleNode(current)end))return
function(data:Row__DARKLUA_TYPE__)current=data local group=if type(data.Group)==
'string'then data.Group else nil local open=data.Expanded==true local isBranch=
group==nil and data.Expanded~=nil arrow.Visible=group~=nil rule.Visible=group~=
nil and data.First~=true toggle.Visible=isBranch local x=indent(data)toggle.
Position=UDim2.fromOffset(x-22,5)letter.Visible=group==nil letter.Text=if type(
data.Glyph)=='string'then data.Glyph else''letter.Position=UDim2.fromOffset(x,0)
local name=if group==nil and type(data.Icon)=='string'then data.Icon else''if
name~=shownIcon then iconScope.owner:Destroy()iconScope=UI.child(sub,row)
shownIcon=name icon=UI.icon(iconScope,row,name,0,0,function(p)return p.
TextSecondary end,14)end if icon then icon.Position=UDim2.fromOffset(x+1,9)end
local identity:unknown=group or data.Key or data.Index if previous~=identity
then cancel()stopSpin()arrow.Rotation=if open then 180 else 0 branch.Rotation=if
open then 90 else 0 elseif open~=expanded then if group then turn({Rotation=if
open then 180 else 0},Theme.Motion.Control)else spin({Rotation=if open then 90
else 0},Theme.Motion.Control)end end previous,expanded=identity,open end end
local function copy(_:unknown,i:number)if o.Copy and properties[i]then o.Copy(
value(properties[i]))end end local function matches(p:Property__DARKLUA_TYPE_7):
boolean return filter==''or string.find(string.lower(p.Name),filter,1,true)~=nil
or string.find(string.lower(value(p)),filter,1,true)~=nil end local function
build()table.clear(rows)table.clear(nested)local groups:{[string]:{number}}={}
local order:{string}={}for i,p in properties do if not matches(p)then continue
end local key=p.Category or''nested[key]=nested[key]or p.Expanded~=nil if not
groups[key]then groups[key]={}table.insert(order,key)end table.insert(groups[key
],i)end for _,key in order do local open=filter~=''or not collapsed[key]if key~=
''then rows[#rows+1]={Name=key,Group=key,Expanded=open,First=#rows==0}end if
open then for _,i in groups[key]do local p=properties[i]rows[#rows+1]={Name=p.
Name,Glyph=p.Glyph,Icon=if glyphs and not p.Glyph then typeIcons[p.Type or
typeof(p.Value)]or(if p.Type then'cube'else'braces')else nil,Value=value(p),
Index=i,Key=if p.Id then key..'\0'..p.Id else nil,Depth=p.Depth or 0,Nested=
nested[key],Expanded=p.Expanded,Tone=p.Tone or(if p.Invoked then'Accent'else nil
)}end end end end local function release()local index=grid:GetSelected()[1]if
index and grid:GetRow(index).Key==nil then grid:SetSelected({})end end local
function expand(_:unknown,key:string,open:boolean)release()collapsed[key]=not
open build()grid:Refresh()end local function toggleGroup(row:Row__DARKLUA_TYPE__
,open:boolean?)local key=row.Group if type(key)=='string'and filter==''and(open
==nil or collapsed[key]==open)then expand(nil,key,collapsed[key]==true)end end
local function invoke(row:Row__DARKLUA_TYPE__)local p=property(row)if not p then
return end if p.Invoked then p.Invoked()elseif p.Expanded~=nil then toggleNode(
row)else copy(nil,row.Index::number)end end build()grid=Grid.new(s,{Height=o.
Height,MinHeight=o.MinHeight,Items=rows,Compact=true,CellTooltip=true,HeaderMenu
=false,ReorderColumns=false,EmptyText=o.EmptyText or'No properties',EmptyTitle=o
.EmptyTitle,EmptyIcon=o.EmptyIcon,Key=function(row)return if type(row.Key)==
'string'then row.Key else nil end,Columns={{Id='Name',Header='Property',MinWidth
=128,Sortable=false,Render=function(cell,_,row)if row.Group then cell.Size=UDim2
.new(1,-48,1,0)else local x=indent(row)+(if row.Icon or row.Glyph then 22 else 2
)local right=cell.Position.X.Offset+cell.Size.X.Offset cell.Position=UDim2.
fromOffset(x,0)cell.Size=UDim2.fromOffset(math.max(0,right-x+4),32)end cell.
FontFace=if row.Group then Theme.Typography.SemiBoldFace else Theme.Typography.
BodyFace end},{Id='Value',Header='Value',MinWidth=100,Sortable=false,Tone=
function(_,row)return row.Tone::Tone__DARKLUA_TYPE_C?end}},Copy=function()local
index=grid:GetSelected()[1]local row=if index then grid:GetRow(index)else nil if
row and type(row.Index)=='number'then copy(nil,row.Index)end end,RowClicked=
function(_,row)toggleGroup(row)end,CellClicked=function(_,row,id)local p=
property(row)if id=='Value'and p and p.Invoked then p.Invoked()end end,RowExpand
=function(_,row,open)if row.Group then toggleGroup(row,open)else toggleNode(row,
open)end end,RowInvoked=function(_,row)if row.Group then toggleGroup(row)else
invoke(row)end end,RowMenu=function(_,row)local p=property(row)if not p then
return{{Title=if row.Expanded then'Collapse category'else'Expand category',
Callback=function()toggleGroup(row)end}}end local items:{
MenuItem__DARKLUA_TYPE_M}={}if p.Invoked then table.insert(items,{Title='Open',
Icon='open',Callback=p.Invoked})end table.insert(items,{Title='Copy value',Icon=
'copy',Disabled=o.Copy==nil,Callback=function()copy(nil,row.Index::number)end})
table.insert(items,{Title='Copy name',Disabled=o.Copy==nil,Callback=function()if
o.Copy then o.Copy(p.Name)end end})local extra=if o.PropertyMenu then o.
PropertyMenu(p)else{}if#extra>0 then table.insert(items,{Separator=true})for _,
item in extra do table.insert(items,item)end end return items end},decorate)
return{SetProperties=function(_,v,reset)release()properties=v build()grid:
Refresh()if reset then grid:ScrollIntoView(1)end end,SetExpanded=expand,
SetFilter=function(_,text)local nextFilter=string.lower(text)if nextFilter~=
filter then release()filter=nextFilter build()grid:Refresh()grid:ScrollIntoView(
1)end end,CopyValue=copy,Destroy=function(_)grid:Destroy()end}end return table.
freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.p():typeof(__modImpl())
local v=__DARKLUA_BUNDLE_MODULES.cache.p if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.p=v end return v.c end end do local function
__modImpl()local PropertyGrid=__DARKLUA_BUNDLE_MODULES.p()local DataGrid=
__DARKLUA_BUNDLE_MODULES.o()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Config=
__DARKLUA_BUNDLE_MODULES.b()local input=game:GetService('UserInputService')local
gui=game:GetService('GuiService')local function attach(s:Scope__DARKLUA_TYPE_E,
host:Frame,o:Options__DARKLUA_TYPE_aa,apply:(number)->(),inside:Frame?)local
horizontal=o.Horizontal==true local trailing=o.SecondSize~=nil local direction=
if trailing then-1 else 1 local initial=o.SecondSize or o.Size or 176 local
wanted,size=initial,initial local hit=UI.ghostButton(s,inside or host,'Splitter'
,if horizontal then UDim2.new(1,0,0,10)else UDim2.new(0,10,1,0))hit.ZIndex=6 UI.
resizeHint(s,hit,horizontal)local edge=UI.frame(s,hit,'Grip',if horizontal then
UDim2.new(1,0,0,2)else UDim2.new(0,2,1,0))edge.AnchorPoint=Vector2.new(0.5,0.5)
edge.Position=UDim2.fromScale(0.5,0.5)edge.BackgroundTransparency=0 local active
:InputObject?=nil local hover=false local start,base,time=0,0,-1 local animate=
UI.tween(s,edge)local function paint()local p=UI.palette(s)local thickness=if
active then 3 elseif hover then 2 else Theme.StrokeWidth animate({Size=if
horizontal then UDim2.new(1,0,0,thickness)else UDim2.new(0,thickness,1,0),
BackgroundColor3=if active then p.AccentFillPressed elseif hover then p.
AccentFillDefault else p.Divider},Theme.Motion.Hover)end local function update()
if s.owner:IsDestroyed()then return end local span=(if horizontal then host.
AbsoluteSize.Y else host.AbsoluteSize.X)/s.ctx.scale()local limit=math.max(0,
math.min(o.Max or math.huge,if span>0 then span-(o.SecondMin or 48)else math.
huge))local target=if not trailing then wanted elseif span>0 then span-wanted
else o.Size or 176 local first=math.clamp(math.round(target),math.min(o.Min or
48,limit),limit)local value=if not trailing then first elseif span>0 then math.
round(span)-first else size local changed=size~=value size=value hit.Position=if
inside then UDim2.new(1,-10,0,0)elseif horizontal then UDim2.fromOffset(0,first-
5)else UDim2.fromOffset(first-5,0)apply(first)if changed and o.Resized then o.
Resized(size)end end local function set(v:number)wanted=v update()end local
function axis(e:InputObject):number return if horizontal then e.Position.Y else
e.Position.X end local function finish()active=nil paint()end s.owner:Give(hit.
MouseEnter:Connect(function()hover=true paint()end))s.owner:Give(hit.MouseLeave:
Connect(function()hover=false paint()end))s.owner:Give(hit.InputBegan:Connect(
function(e)if e.UserInputType~=Enum.UserInputType.MouseButton1 and e.
UserInputType~=Enum.UserInputType.Touch then return end local now=os.clock()if
now-time<0.4 then time=-1 set(initial)return end time=now active=e start=axis(e)
base=size paint()end))s.owner:Give(input.InputChanged:Connect(function(e)if
active and(active==e or(active.UserInputType==Enum.UserInputType.MouseButton1
and e.UserInputType==Enum.UserInputType.MouseMovement))then set(base+direction*(
axis(e)-start)/s.ctx.scale())end end))s.owner:Give(input.InputEnded:Connect(
function(e)if active and(e==active or e.UserInputType==Enum.UserInputType.
MouseButton1)then finish()end end))s.owner:Give(input.WindowFocusReleased:
Connect(finish))s.owner:Give(input.InputBegan:Connect(function(e)if gui.
SelectedObject~=hit or s.ctx.popup or not s.ctx.canUseShortcuts()or input:
GetFocusedTextBox()then return end local k=e.KeyCode local K=Enum.KeyCode if k==
(if horizontal then K.Up else K.Left)or k==(if horizontal then K.DPadUp else K.
DPadLeft)then set(size-8*direction)elseif k==(if horizontal then K.Down else K.
Right)or k==(if horizontal then K.DPadDown else K.DPadRight)then set(size+8*
direction)end end))s.owner:Give(host:GetPropertyChangedSignal('AbsoluteSize'):
Connect(update))Flux.effect(s.owner,paint)update()return set,function():number
return size end end local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_aa):(Handle__DARKLUA_TYPE_ab,(Frame)->
Scope__DARKLUA_TYPE_E)local s=UI.row(parent,'Split',0)s.host.Size=UDim2.new(1,0,
0,if type(o.Height)=='number'then o.Height else 300)if o.Height=='Fill'then UI.
fillHeight(s,o.MinHeight,function(height)s.host.Size=UDim2.new(1,0,0,height)end)
end local a=UI.frame(s,s.host,'First',UDim2.new())local b=UI.frame(s,s.host,
'Second',UDim2.new())a.ClipsDescendants=true b.ClipsDescendants=true local
scopes:{[Frame]:Scope__DARKLUA_TYPE_E}={}local function paneScope(pane:Frame):
Scope__DARKLUA_TYPE_E assert(pane==a or pane==b,
'Expected the First or Second pane of this splitter')local existing=scopes[pane]
if existing and not existing.owner:IsDestroyed()then return existing end local
scope=UI.child(s,pane)scope.dividers={}scope.page={view=pane,list=UI.list(scope,
pane,0),inset=function()return 0 end,minimum=96}scopes[pane]=scope return scope
end local set,get=attach(s,s.host::Frame,o,function(v)a.Size=if o.Horizontal
then UDim2.new(1,0,0,v-5)else UDim2.new(0,v-5,1,0)b.Position=if o.Horizontal
then UDim2.fromOffset(0,v+5)else UDim2.fromOffset(v+5,0)b.Size=if o.Horizontal
then UDim2.new(1,0,1,-v-5)else UDim2.new(1,-v-5,1,0)end,nil)local config,id=o.
Config,o.Id if config and id then config:Register(id,{GetValue=function(_)return
get()end,SetValue=function(_,v)if type(v)=='number'then set(v)end end})s.owner:
Give(function()config:Unregister(id)end)end return{AddDataGrid=function(_,pane,o
)return DataGrid.new(paneScope(pane),o)end,AddPropertyGrid=function(_,pane,o)
return PropertyGrid.new(paneScope(pane),o)end,First=a,Second=b,SetSize=function(
_,v)set(v)end,GetSize=function(_)return get()end,Reset=function(_)set(o.
SecondSize or o.Size or 176)end,Destroy=function(_)s.owner:Destroy()end},
paneScope end return table.freeze({new=new,attach=attach})end function
__DARKLUA_BUNDLE_MODULES.q():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.q=v end
return v.c end end do local function __modImpl()local input=game:GetService(
'UserInputService')local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Layout=
__DARKLUA_BUNDLE_MODULES.f()local function attach(s:Scope__DARKLUA_TYPE_E,box:
TextBox,shell:Frame,o:Source__DARKLUA_TYPE_ad)local value=o.Default or''box.Text
=value local overlay=UI.frame(s,s.ctx.view,'SuggestOverlay',UDim2.fromScale(1,1)
)overlay.Visible=false overlay.ZIndex=94 local suggestionsPanel=UI.frame(s,
overlay,'Suggestions',UDim2.fromOffset(220,44))suggestionsPanel.ZIndex=2 local
panelStroke=UI.surface(s,suggestionsPanel,Theme.Radius.Surface)UI.shadow(s,
overlay,suggestionsPanel,Theme.Radius.Surface,1)local scroll=UI.scroll(s,
suggestionsPanel)scroll.Position=UDim2.fromOffset(5,5)scroll.Size=UDim2.new(1,-
10,1,-10)UI.paint(s,function(p)UI.paintFlyout(p,suggestionsPanel,panelStroke)end
)local openSig,setOpen=Flux.signal(false)local matchesSig,setMatches=Flux.
signal({}::{string})local rowOwner=s.owner:Fork()local hideToken:thread?=nil
local suppressChange=false local function cancelHide()if hideToken then task.
cancel(hideToken)hideToken=nil end end s.owner:Give(cancelHide)local function
place()if not overlay.Visible then return end local f=s.ctx.scale()local
hostSize=s.ctx.view.AbsoluteSize/f local pos=(shell.AbsolutePosition-s.ctx.view.
AbsolutePosition)/f local w=math.max(160,math.round(shell.AbsoluteSize.X/f))
local count=math.max(1,#matchesSig())local h=math.min(count*36+6,374,math.max(42
,hostSize.Y-16))local y=pos.Y+shell.AbsoluteSize.Y/f+4 if y+h>hostSize.Y-8 and
pos.Y-h-4>=8 then y=pos.Y-h-4 end local x=math.clamp(pos.X,8,math.max(8,hostSize
.X-w-8))y=math.clamp(y,8,math.max(8,hostSize.Y-h-8))suggestionsPanel.Size=Layout
.pixels(Vector2.new(w,h),s.ctx.view.AbsoluteSize,f)suggestionsPanel.Position=
Layout.pixels(Vector2.new(x,y),s.ctx.view.AbsoluteSize,f)end local function
commit(text:string,submit:boolean)local changed=text~=value value=text if
changed and o.Callback then o.Callback(text)end if submit and o.QuerySubmitted
then o.QuerySubmitted(text)end end local function pick(item:string)if not
openSig()then return end cancelHide()setOpen(false)suppressChange=true box.Text=
item suppressChange=false commit(item,true)end local function computeMatches(
query:string):{string}local needle=string.lower(query)local list:{string}={}for
_,item in o.Items()do if needle==''or string.find(string.lower(item),needle,1,
true)~=nil then table.insert(list,item)end end return list end local marks:{(
boolean,boolean?)->()}={}local highlighted=0 local function highlight(index:
number)highlighted=index for i,mark in marks do mark(i==index)end if index>0
then local f=s.ctx.scale()local top,height=(index-1)*36*f,scroll.AbsoluteSize.Y
local y=scroll.CanvasPosition.Y if top<y or top+32*f>y+height then scroll.
CanvasPosition=Vector2.new(0,math.max(0,if top<y then top else top+32*f-height))
end end end local function rebuildRows(list:{string})rowOwner:Destroy()rowOwner=
s.owner:Fork()table.clear(marks)highlighted=0 scroll.CanvasPosition=Vector2.zero
local sub:Scope__DARKLUA_TYPE_E={owner=rowOwner,ctx=s.ctx,host=scroll}if#list==0
then local empty=UI.label(sub,scroll,'No results found',true,'NoResults')empty.
Size=UDim2.new(1,0,0,32)UI.padText(sub,empty,10,10)return end for i,item in list
do local row,select=UI.ghostButton(sub,scroll,'Suggest_'..item,UDim2.new(1,0,0,
32))row.LayoutOrder=i marks[i]=select local lbl=UI.label(sub,row,item,false)lbl.
Position=UDim2.fromOffset(10,0)lbl.Size=UDim2.new(1,-20,1,0)rowOwner:Give(row.
MouseButton1Down:Connect(function()pick(item)end))rowOwner:Give(row.Activated:
Connect(function()pick(item)end))end end Flux.effect(s.owner,function()local
list=matchesSig()local vis=openSig()and(#list>0 or(o.ShowEmpty==true and box.
Text~=''))overlay.Visible=vis if vis then rebuildRows(list)place()end end)s.
owner:Give(shell:GetPropertyChangedSignal('AbsolutePosition'):Connect(place))s.
owner:Give(shell:GetPropertyChangedSignal('AbsoluteSize'):Connect(place))s.owner
:Give(s.ctx.view:GetPropertyChangedSignal('AbsoluteSize'):Connect(place))s.owner
:Give(box.Focused:Connect(function()cancelHide()if o.OpenOnType then return end
setMatches(computeMatches(box.Text))setOpen(true)end))s.owner:Give(box:
GetPropertyChangedSignal('Text'):Connect(function()if suppressChange then return
end local text=box.Text commit(text,false)setMatches(computeMatches(text))if box
:IsFocused()then setOpen(true)end end))s.owner:Give(box.FocusLost:Connect(
function(enterPressed:boolean)if enterPressed then cancelHide()local choice=
matchesSig()[highlighted]if openSig()and choice then pick(choice)return end
setOpen(false)commit(box.Text,true)return end cancelHide()hideToken=task.delay(
0.12,function()hideToken=nil if not s.owner:IsDestroyed()and not box:IsFocused()
then setOpen(false)end end)end))s.owner:Give(input.InputBegan:Connect(function(
key)if not overlay.Visible then return end if key.KeyCode==Enum.KeyCode.Escape
then cancelHide()setOpen(false)elseif key.KeyCode==Enum.KeyCode.Down or key.
KeyCode==Enum.KeyCode.Up then local count=#matchesSig()if count>0 and box:
IsFocused()then local step=if key.KeyCode==Enum.KeyCode.Down then 1 else-1
highlight(if highlighted==0 then(if step>0 then 1 else count)else(highlighted-1+
step)%count+1)end end end))return{GetValue=function(_:unknown)return value end,
SetValue=function(_,text:string)suppressChange=true box.Text=text suppressChange
=false commit(text,false)end,Refresh=function(_:unknown)setMatches(
computeMatches(box.Text))end}end local function new(parent:Scope__DARKLUA_TYPE_E
,o:Options__DARKLUA_TYPE_ac)local s=UI.row(parent,o.Title,60,o.Icon,o.
Description)local box,shell=UI.field(s,s.host,o.Placeholder or'Search',nil,true,
nil,'search')UI.trailing(s,shell)local items=table.clone(o.Suggestions)local
list=attach(s,box,shell,{Items=function()return items end,Default=o.Default,
Callback=o.Callback,QuerySubmitted=o.QuerySubmitted})return{GetValue=list.
GetValue,SetValue=list.SetValue,SetSuggestions=function(_,nextItems:{string})
items=table.clone(nextItems)list:Refresh()end,Destroy=function(_:unknown)s.owner
:Destroy()end}end return table.freeze({new=new,attach=attach})end function
__DARKLUA_BUNDLE_MODULES.r():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.r if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.r=v end
return v.c end end do local function __modImpl()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local create=Flux.create local function switch(s:
Scope__DARKLUA_TYPE_E,name:string,o:SwitchOptions__DARKLUA_TYPE_af,inset:number)
local b=create(s.owner,'TextButton',s.host,function(v:TextButton)v.Name=name v.
Text=''v.AutoButtonColor=false v.BackgroundTransparency=1 v.Size=UDim2.
fromScale(1,1)end)UI.focusRing(s,b,Theme.Radius.Control)local track=UI.frame(s,b
,'Switch',UDim2.fromOffset(40,20))track.AnchorPoint=Vector2.new(0,0.5)UI.round(s
,track,'Pill')local trackStroke=UI.hairline(s.owner,track,s.ctx.scale)local
thumb=UI.frame(s,track,'Thumb',UDim2.fromOffset(12,12))thumb.
BackgroundTransparency=0 thumb.AnchorPoint=Vector2.new(0.5,0.5)UI.round(s,thumb,
'Pill')local read,setValue=Flux.signal(o.Default==true)local move,cancelMove=UI.
tween(s,thumb)local travel=UI.transition(s.owner,if read()then 1 else 0,function
(t)thumb.Position=UDim2.new(0,10+math.round(20*t),0.5,0)end,true,s.ctx.motion)
local tint,cancelTint=UI.tween(s,track)local hover,down=false,false UI.
onDisabled(s,function()hover,down=false,false end)local state=UI.label(s,b,'',
false)state.TextXAlignment=Enum.TextXAlignment.Right state.Size=UDim2.
fromOffset(36,20)state.AnchorPoint=Vector2.new(0,0.5)local function align(scale:
number,offset:number)track.Position=UDim2.new(1,-inset-40,scale,offset)state.
Position=UDim2.new(1,-inset-88,scale,offset)end align(0.5,0)local lastPalette:
typeof(Theme.Dark)?=nil local function paint(snap:boolean?)local value=read()
state.Text=if value then'On'else'Off'local p=UI.palette(s)local thumbGoal={Size=
if down then UDim2.fromOffset(17,14)elseif hover then UDim2.fromOffset(14,14)
else UDim2.fromOffset(12,12),BackgroundColor3=if value then p.TextOnAccent else
p.TextSecondary}local trackColor=if value then(if down then p.AccentFillPressed
elseif hover then p.AccentFillHover else p.AccentFillDefault)else(if down then p
.ControlAltPressed elseif hover then p.ControlAltHover else p.ControlAlt)local
trackTrans=0 trackStroke.Color=p.StrokeStrong local hollow=p.AccentFillDefault==
p.CardFillDefault trackStroke.Transparency=if value and not hollow then 1 else 0
local goal=if value then(if down then 0.9 else 1)else(if down then 0.1 else 0)
travel(goal,if snap then 0 elseif down then Theme.Motion.Press else Theme.Motion
.Control)if snap then cancelMove()cancelTint()thumb.Size=thumbGoal.Size thumb.
BackgroundColor3=thumbGoal.BackgroundColor3 track.BackgroundColor3=trackColor
track.BackgroundTransparency=trackTrans else local duration=if down then Theme.
Motion.Press else Theme.Motion.Control move(thumbGoal,duration)tint({
BackgroundColor3=trackColor,BackgroundTransparency=trackTrans},duration)end end
UI.paint(s,function(p)local snap=lastPalette~=p lastPalette=p paint(snap)end)
local function set(nextValue:boolean)if s.owner:IsDestroyed()or nextValue==read(
)then return end setValue(nextValue)if o.Callback then o.Callback(nextValue)end
end s.owner:Give(b.Activated:Connect(function()set(not read())end))s.owner:Give(
b.MouseEnter:Connect(function()hover=true paint()end))s.owner:Give(b.MouseLeave:
Connect(function()hover,down=false,false paint()end))s.owner:Give(b.
MouseButton1Down:Connect(function()down=true paint()end))s.owner:Give(b.
MouseButton1Up:Connect(function()down=false paint()end))return{button=b,state=
state,align=align,read=read,set=set}end local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_ae)local s=UI.row(parent,o.Title,
56,o.Icon,o.Description,true)local control=switch(s,'Toggle',o,16)local hasDesc=
o.Description~=nil and o.Description~=''local function alignInline()local w=s.
host.AbsoluteSize.X/s.ctx.scale()if hasDesc and w>0 and w<350 then control.
align(0,29)else control.align(0.5,0)end end alignInline()s.owner:Give(s.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(alignInline))return{SetValue=
function(_,v:boolean)control.set(v)end,GetValue=function(_self:unknown)return
control.read()end,Destroy=function(_self:unknown)s.owner:Destroy()end}end local
PAD=8 local TEXT_WIDTH=480 local function room(width:number):number return if
width<TEXT_WIDTH then 56 else 104 end local function beside(s:
Scope__DARKLUA_TYPE_E,o:SwitchOptions__DARKLUA_TYPE_af)local control=switch(s,
'RowSwitch',o,PAD)local button=control.button local function place()local w=s.
host.AbsoluteSize.X/s.ctx.scale()local text=w>=TEXT_WIDTH control.state.Visible=
text button.Size=UDim2.fromOffset(if text then 104 else 56,UI.controlHeight()+4)
button.AnchorPoint=Vector2.new(1,0.5)button.Position=UDim2.new(1,PAD-16,if w<350
then 0 else 0.5,if w<350 then 20 else 0)end Flux.effect(s.owner,place)s.owner:
Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):Connect(place))return
control end local function withSwitch<T>(handle:T,control:{read:()->boolean,set:
(boolean)->()}?)local h:any=handle h.IsOn=function(_:unknown):boolean return
control==nil or control.read()end h.SetOn=function(_:unknown,on:boolean)if
control then control.set(on)end end return h::T&{IsOn:(self:any)->boolean,SetOn:
(self:any,on:boolean)->()}end return table.freeze({new=new,room=room,beside=
beside,withSwitch=withSwitch})end function __DARKLUA_BUNDLE_MODULES.s():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.s if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.s=v end return v.c end end do local
function __modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local UI=
__DARKLUA_BUNDLE_MODULES.i()local AutoSuggest=__DARKLUA_BUNDLE_MODULES.r()local
Toggle=__DARKLUA_BUNDLE_MODULES.s()local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_ai,mount:Frame?)local options:
SwitchOptions__DARKLUA_TYPE_af?=if mount then nil else o.Switch local beside=if
options then Toggle.room else nil local s=if mount then UI.child(parent,mount)
else UI.row(parent,o.Title,60,o.Icon,o.Description,nil,nil,nil,beside)local
control=if options then Toggle.beside(s,options)else nil local editable=o.Multi
~=true and(o::any).Editable==true local b:TextButton local anchor:GuiObject
local box:TextBox?=nil local arrow:Frame if editable then local field,shell=UI.
field(s,s.host,(o::any).Placeholder or'Choose or type')box,anchor=field,shell if
mount then shell.Size=UDim2.fromScale(1,1)else UI.trailing(s,shell,nil,nil,
beside)end field.Size=UDim2.new(1,-36,1,0)b=UI.ghostButton(s,shell,'Choose',
UDim2.fromOffset(30,24))b.AnchorPoint=Vector2.new(1,0.5)b.Position=UDim2.new(1,-
4,0.5,0)b.ZIndex=2 arrow=UI.glyph(s,b,'down',9,6,function(p)return p.
TextSecondary end,12)else b=UI.button(s,s.host,'Choose',false,12,38,nil,nil,if
control then control.read else nil)anchor=b if mount then b.Size=UDim2.
fromScale(1,1)else UI.trailing(s,b,nil,nil,beside)end b.TextXAlignment=Enum.
TextXAlignment.Left arrow=UI.glyph(s,b,'down',0,0,function(p)return p.
TextSecondary end,12)arrow.AnchorPoint=Vector2.new(0,0.5)arrow.Position=UDim2.
new(1,12,0.5,0)end UI.pressChevron(s,b,arrow)local items=table.clone(o.Values)
local suggestions:any=nil local read,write=Flux.signal({}::{string})local
function updateButtonText()local selected=read()if editable then if suggestions
then suggestions:SetValue(selected[1]or'')end return end if#selected==0 then b.
Text=o.Placeholder or'Choose'return end local joined=table.concat(selected,', ')
if o.Multi and#selected>1 then local avail=math.max(1,b.Size.X.Offset-50)local
measured=UI.measure(joined,b.TextSize,b.FontFace,Vector2.new(10000,32))if
measured.X>avail then b.Text=string.format('%d selected',#selected)return end
end b.Text=joined end Flux.effect(s.owner,updateButtonText)if o.Multi then s.
owner:Give(b:GetPropertyChangedSignal('Size'):Connect(updateButtonText))end
local function apply(v:string|{string},silent:boolean?)local nextValues:{string}
={}local values=if type(v)=='string'then{v}else v for _,item in values do if(
table.find(items,item)or(editable and item~=''))and not table.find(nextValues,
item)then table.insert(nextValues,item)if not o.Multi then break end end end if
not o.Multi and#nextValues==0 and not silent then return end local selected=
read()local same=#nextValues==#selected for i,item in nextValues do if selected[
i]~=item then same=false end end if not same then write(nextValues)end if not
silent and not same then if o.Multi==true then if o.Callback then o.Callback(
table.clone(nextValues))end else if o.Callback then o.Callback(nextValues[1])end
end end end apply(o.Default or{},true)if box then local field=box local pending:
thread?=nil local function cancel()if pending then task.cancel(pending)pending=
nil end end s.owner:Give(cancel)local function submit(text:string)cancel()local
typed=string.match(text,'^%s*(.-)%s*$')or''for _,item in items do if string.
lower(item)==string.lower(typed)then typed=item break end end if typed~=''then
apply(typed)end suggestions:SetValue(read()[1]or'')end suggestions=AutoSuggest.
attach(s,field,anchor::Frame,{Items=function()return items end,Default=read()[1]
,OpenOnType=true,QuerySubmitted=submit})s.owner:Give(field.Focused:Connect(
cancel))s.owner:Give(field.FocusLost:Connect(function(enter)if enter then return
end cancel()pending=task.delay(0.15,function()pending=nil if not s.owner:
IsDestroyed()and not field:IsFocused()then submit(field.Text)end end)end))end s.
owner:Give(b.Activated:Connect(function()local offset=if o.Search then 40 else 0
local popWidth=math.max(180,math.round(anchor.AbsoluteSize.X/s.ctx.scale()))
local listHeight=math.clamp(#items*36-4,32,494)local current=table.find(items,
read()[1]or'')local content=#items*36-4 local middle=((current or 1)-1)*36+16
local scrolled=math.clamp(middle-listHeight/2,0,math.max(0,content-listHeight))
local pop=UI.popup(s,anchor,popWidth,10+offset+listHeight,{pad=5,cover=if o.
Multi or o.Search or editable then nil else 5+middle-scrolled})if pop.owner:
IsDestroyed()then return end local scroll=UI.scroll(pop,pop.host)scroll.Position
=UDim2.fromOffset(0,offset)scroll.Size=UDim2.new(1,0,1,-offset)local rows:{
TextButton}={}local filter,setFilter=Flux.signal('')local empty=UI.label(pop,
scroll,'No matches',true)empty.Size=UDim2.new(1,0,0,32)empty.TextXAlignment=Enum
.TextXAlignment.Center local function update()local query=filter()local found=
false for i,row in rows do row.Visible=string.find(string.lower(items[i]),query,
1,true)~=nil found=found or row.Visible end empty.Visible=not found end for i,
item in items do local row,select=UI.ghostButton(pop,scroll,item,UDim2.new(1,0,0
,32))row.LayoutOrder=i rows[i]=row local hover,down=UI.pointer(pop,row)local
function chosen():boolean return table.find(read(),item)~=nil end local mark:((
boolean,boolean,boolean)->())?=nil if o.Multi then local check=UI.checkBox(pop,
row,'CheckBox',3,chosen,hover,down)check.AnchorPoint=Vector2.new(0,0.5)check.
Position=UDim2.new(0,9,0.5,0)else mark=UI.rowSelection(pop,row,select)end local
label=UI.label(pop,row,item,false)local left=if o.Multi then 40 else 12 label.
Position=UDim2.fromOffset(left,0)label.Size=UDim2.new(1,-left-10,1,0)UI.paint(
pop,function(p)label.TextColor3=if down()then p.TextSecondary else p.TextPrimary
if mark then mark(chosen(),false,true)else select(chosen(),true)end end)if item
==read()[1]then pop.initialSelection=row end pop.owner:Give(row.Activated:
Connect(function()if o.Multi then local values=table.clone(read())local index=
table.find(values,item)if index then table.remove(values,index)else table.
insert(values,item)end apply(values)else pop.owner:Destroy()apply(item)end end))
end if current and content>listHeight then local revealed=false pop.owner:Give(
scroll:GetPropertyChangedSignal('AbsoluteCanvasSize'):Connect(function()if not
revealed and scroll.AbsoluteCanvasSize.Y>scroll.AbsoluteSize.Y then revealed=
true scroll.CanvasPosition=Vector2.new(0,scrolled*s.ctx.scale())end end))end if
o.Search then local search=UI.field(pop,pop.host,'Search',nil,true,nil,'search')
pop.owner:Give(search:GetPropertyChangedSignal('Text'):Connect(function()
setFilter(string.lower(search.Text))scroll.CanvasPosition=Vector2.zero end))end
Flux.effect(pop.owner,update)end))return Toggle.withSwitch({SetValue=function(_,
v:string|{string})apply(v)end,GetValue=function(_self:unknown)return if o.Multi
then table.clone(read())else read()[1]end,SetValues=function(_,nextValues:{
string},preserveSelection:boolean?)if s.owner:IsDestroyed()then return end if s.
ctx.popupAnchor==anchor then UI.dismiss(s.ctx)end items=table.clone(nextValues)
local prev=read()local filtered:{string}={}if preserveSelection~=false then for
_,item in prev do if(editable or table.find(items,item))and not table.find(
filtered,item)then table.insert(filtered,item)end end end local same=#filtered==
#prev if same then for i,item in filtered do if prev[i]~=item then same=false
break end end end if not same then write(filtered)if o.Multi==true then if o.
Callback then o.Callback(table.clone(filtered))end elseif o.Callback then o.
Callback(filtered[1])end end end,GetValues=function(_self:unknown):{string}
return table.clone(items)end,Destroy=function(_self:unknown)s.owner:Destroy()end
},control),b end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.t():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.t if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.t=v end
return v.c end end do local function __modImpl()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local UI=__DARKLUA_BUNDLE_MODULES.i()local Dropdown=
__DARKLUA_BUNDLE_MODULES.t()local GAP,PAD=8,12 local function textBox(s:
Scope__DARKLUA_TYPE_E,entry:Entry__DARKLUA_TYPE_an,item:Item__DARKLUA_TYPE_ak)
local search=item.Kind=='Search'local iconName=item.Icon or(if search then
'search'else'')local box,shell=UI.field(s,entry.frame,item.Placeholder or item.
Title or'',if iconName~=''then 34 else 10,true)shell.Size=UDim2.fromScale(1,1)
box.Name='ToolbarText'box.TextTruncate=Enum.TextTruncate.AtEnd local enabled,
setEnabled=Flux.signal(item.Disabled~=true)local icon=UI.icon(s,shell,iconName,
10,8,function(p)return if enabled()then p.TextSecondary else p.TextDisabled end,
16)if icon then icon.ZIndex=2 end Flux.effect(s.owner,function()local on=
enabled()box.TextEditable=on box.Interactable=on end)box.Text=item.Text or''s.
owner:Give(box:GetPropertyChangedSignal('Text'):Connect(function()if item.
Changed then item.Changed(box.Text)end end))s.owner:Give(box.FocusLost:Connect(
function(enter)if enter and item.Submitted then item.Submitted(box.Text)end end)
)if item.Tooltip then UI.tooltip(s,shell,item.Tooltip)end entry.getText=function
()return box.Text end entry.setText=function(value)box.Text=value end entry.
focus=function()box:CaptureFocus()end entry.isEnabled,entry.setEnabled=enabled,
setEnabled end local function dropdown(s:Scope__DARKLUA_TYPE_E,entry:
Entry__DARKLUA_TYPE_an,item:Item__DARKLUA_TYPE_ak)local values=item.Values or{}
local options:Single__DARKLUA_TYPE_ag={Title=item.Title or'Choose',Values=values
,Default=item.Text or values[1],Callback=item.Changed}local field,button=
Dropdown.new(s,options,entry.frame)local tip=item.Tooltip or item.Title if tip
then UI.tooltip(s,entry.frame,tip)end entry.getText=function()local value=field:
GetValue()return if type(value)=='string'then value else''end entry.setText=
function(value)field:SetValue(value)end entry.setValues=function(list)field:
SetValues(list)end local enabled=item.Disabled~=true button.Interactable=enabled
entry.isEnabled=function()return enabled end entry.setEnabled=function(on)
enabled=on button.Interactable=on end end local function filledButton(s:
Scope__DARKLUA_TYPE_E,entry:Entry__DARKLUA_TYPE_an,item:Item__DARKLUA_TYPE_ak)
local accent=item.Style=='Accent'local title=item.Title or''local hasIcon=item.
Icon~=nil and item.Icon~=''local compact=hasIcon and item.IconOnly==true local
left=if compact then 8 elseif hasIcon then 34 else 12 local enabled,writeEnabled
=Flux.signal(item.Disabled~=true)local button=UI.button(s,entry.frame,if compact
then''else title,accent,left,if compact then 8 else 12)button.Name=title button.
Size=UDim2.fromScale(1,1)if hasIcon then button.TextXAlignment=Enum.
TextXAlignment.Left UI.icon(s,button,item.Icon,if compact then 0 else 10-left,8,
function(p)return if not enabled()then(if accent then p.TextOnAccentDisabled
else p.TextDisabled)elseif accent then p.TextOnAccent else p.TextPrimary end,16)
end entry.width=item.Width or(if compact then 32 else UI.textWidth(title)+left+
14)button.Interactable=enabled()s.owner:Give(button.Activated:Connect(function()
if item.Callback then item.Callback(button)end end))local tip=item.Tooltip or(if
compact then title else nil)if tip then UI.tooltip(s,button,tip)end entry.
isEnabled=enabled entry.setEnabled=function(on)writeEnabled(on)button.
Interactable=on button.Selectable=on end end local function command(s:
Scope__DARKLUA_TYPE_E,entry:Entry__DARKLUA_TYPE_an,item:Item__DARKLUA_TYPE_ak)
local cmd=UI.commandButton(s,entry.frame,item.Title or'Command',item.Title or'',
item.Icon,item.IconOnly,item)cmd.button.Size=UDim2.fromScale(1,1)entry.width=
item.Width or cmd.width entry.isEnabled,entry.setEnabled=cmd.isEnabled,cmd.
setEnabled local function setChecked(on:boolean)if cmd.isChecked()~=on then cmd.
setChecked(on)if item.Toggled then item.Toggled(on)end end end if item.Kind==
'Toggle'then entry.isChecked,entry.setChecked=cmd.isChecked,setChecked end s.
owner:Give(cmd.button.Activated:Connect(function()if item.Kind=='Toggle'then
setChecked(not cmd.isChecked())end if item.Callback then item.Callback(cmd.
button)end end))end local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_al):Handle__DARKLUA_TYPE_am assert(#o.Items>0,
'Toolbar requires at least one item')local s=UI.row(parent,'Toolbar',0)local
entries:{Entry__DARKLUA_TYPE_an}={}local byId:{[string]:Entry__DARKLUA_TYPE_an}=
{}for _,item in o.Items do local frame=UI.frame(s,s.host,'ToolbarItem',UDim2.
new())local sub:Scope__DARKLUA_TYPE_E=UI.child(s,frame)local kind=item.Kind
local entry:Entry__DARKLUA_TYPE_an={item=item,frame=frame,width=item.Width or 0,
grow=item.Fill==true or kind=='Spacer'or((kind=='Search'or kind=='Input')and not
item.Width),visible=true}if kind=='Search'or kind=='Input'then entry.width=item.
Width or item.MinWidth or 180 textBox(sub,entry,item)elseif kind=='Dropdown'then
local widest=60 for _,value in item.Values or{}do widest=math.max(widest,UI.
textWidth(value))end entry.width=item.Width or math.max(item.MinWidth or 0,math.
min(widest+52,220))dropdown(sub,entry,item)elseif kind=='Separator'then entry.
width=1 local line=UI.frame(sub,frame,'Separator',UDim2.new(0,1,0,20))line.
AnchorPoint=Vector2.new(0,0.5)line.Position=UDim2.fromScale(0,0.5)line.
BackgroundTransparency=0 UI.paint(sub,function(p)line.BackgroundColor3=p.Divider
end)elseif kind=='Button'and item.Style~='Subtle'then filledButton(sub,entry,
item)elseif kind=='Button'or kind=='Toggle'then command(sub,entry,item)end table
.insert(entries,entry)if item.Id then assert(not byId[item.Id],
'Duplicate toolbar item '..item.Id)byId[item.Id]=entry end end local function
layout()local raw=s.host.AbsoluteSize.X/s.ctx.scale()local available=math.max(1,
(if raw>0 then raw else 600)-PAD*2)local height=UI.controlHeight()local y=10
local line:{Entry__DARKLUA_TYPE_an}={}local used=0 local function flush()local
growing=0 for _,entry in line do growing+=if entry.grow then 1 else 0 end local
spare=math.max(0,available-used)local x=PAD for i,entry in line do local width=
math.min(entry.width,available)if entry.grow then local extra=math.floor(spare/
growing)spare-=extra growing-=1 width+=extra end entry.frame.Visible=entry.item.
Kind~='Separator'or(i>1 and i<#line)entry.frame.Position=UDim2.fromOffset(x,y)
entry.frame.Size=UDim2.fromOffset(width,height)x+=width+GAP end table.clear(line
)used=0 end for _,entry in entries do if not entry.visible then entry.frame.
Visible=false continue end local width=math.min(entry.width,available)if#line>0
and used+GAP+width>available then flush()y+=height+GAP end used+=width+(if#line>
0 then GAP else 0)table.insert(line,entry)end flush()s.host.Size=UDim2.new(1,0,0
,y+height+10)end Flux.effect(s.owner,layout)s.owner:Give(s.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))local function find(id:
string):Entry__DARKLUA_TYPE_an return assert(byId[id],'Unknown toolbar item '..
id)end local function live():boolean return not s.owner:IsDestroyed()end return{
GetText=function(_,id)local get=find(id).getText return if get then get()else''
end,SetText=function(_,id,value)local set=find(id).setText if set and live()then
set(value)end end,SetValues=function(_,id,values)local set=find(id).setValues if
set and live()then set(values)end end,IsChecked=function(_,id)local get=find(id)
.isChecked return get~=nil and get()end,SetChecked=function(_,id,on)local set=
find(id).setChecked if set and live()then set(on)end end,IsEnabled=function(_,id
)local get=find(id).isEnabled return get==nil or get()end,SetEnabled=function(_,
id,on)local entry=find(id)if entry.setEnabled and live()and(entry.isEnabled==nil
or entry.isEnabled()~=on)then entry.setEnabled(on)end end,SetItemVisible=
function(_,id,visible)local entry=find(id)if live()and entry.visible~=visible
then entry.visible=visible layout()end end,Focus=function(_,id)local focus=find(
id).focus if focus and live()then focus()end end,Destroy=function(_)s.owner:
Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.u():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.u if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.u=v end
return v.c end end do local function __modImpl()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_ao,selectable:boolean?):Handle__DARKLUA_TYPE_ap local s=UI
.row(parent,'TextBlock',0)s.host.Size=UDim2.new(1,0,0,o.Height or 40)local label
:TextBox|TextLabel if selectable or o.Selectable then label=Flux.create(s.owner,
'TextBox',s.host,function(b:TextBox)b.Name='SelectableTextBlock'b.TextEditable=
false b.ClearTextOnFocus=false b.MultiLine=true b.BackgroundTransparency=1 b.
TextXAlignment=Enum.TextXAlignment.Left b.FontFace=Theme.Typography.BodyFace b.
TextSize=Theme.Typography.BodySize end)UI.focusRing(s,label,Theme.Radius.Control
)else label=UI.label(s,s.host,'',false)end label.Text=o.Text label.TextWrapped=
true label.ClipsDescendants=true label.Position=UDim2.fromOffset(12,0)label.Size
=UDim2.new(1,if o.Copy then-60 else-24,1,0)if o.Monospace then label.Font=Enum.
Font.Code end UI.paint(s,function(p)label.TextColor3=p.TextPrimary end)local
function copy()if o.Copy then o.Copy(label.Text)end end if o.Copy then local
button=UI.ghostButton(s,s.host,'Copy',UDim2.fromOffset(32,32))button.Position=
UDim2.new(1,-40,0.5,-16)UI.tooltip(s,button,'Copy')UI.glyph(s,button,'copy',8,8,
nil,16)s.owner:Give(button.Activated:Connect(copy))end return{GetText=function(_
)return label.Text end,SetText=function(_,v)label.Text=v end,Copy=function(_)
copy()end,Destroy=function(_)s.owner:Destroy()end}end return table.freeze({new=
new})end function __DARKLUA_BUNDLE_MODULES.v():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.v if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.v=v end return v.c end end do local function
__modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local input=
game:GetService('UserInputService')local gui=game:GetService('GuiService')local
T=Enum.UserInputType local K=Enum.KeyCode local function track(s:
Scope__DARKLUA_TYPE_E,host:GuiObject,begin:()->boolean,move:(number,number)->(),
finish:(boolean)->())local pointer:InputObject?=nil local x,y=0,0 s.owner:Give(
host.InputBegan:Connect(function(e)if not pointer and(e.UserInputType==T.Touch
or e.UserInputType==T.MouseButton1)and begin()then pointer=e x=e.Position.X y=e.
Position.Y end end))s.owner:Give(input.InputChanged:Connect(function(e)local
active=pointer if active and(active==e or(active.UserInputType==T.MouseButton1
and e.UserInputType==T.MouseMovement))then move((e.Position.X-x)/s.ctx.scale(),(
e.Position.Y-y)/s.ctx.scale())end end))s.owner:Give(input.InputEnded:Connect(
function(e)local active=pointer if active and(e==active or(active.UserInputType
==T.MouseButton1 and e.UserInputType==T.MouseButton1))then pointer=nil finish(e.
UserInputState==Enum.UserInputState.Cancel)end end))s.owner:Give(input.
WindowFocusReleased:Connect(function()if pointer then pointer=nil finish(true)
end end))end local function repeatButton(parent:Scope__DARKLUA_TYPE_E,o:
RepeatOptions__DARKLUA_TYPE_aq):Handle__DARKLUA_TYPE_F local s=UI.row(parent,o.
Title,0)s.host.Size=UDim2.new(1,0,0,UI.controlHeight()+20)local button=UI.
button(s,s.host,o.Title,o.Accent==true)button.Position=UDim2.fromOffset(12,10)
button.Size=UDim2.new(1,-24,0,UI.controlHeight())local timer:thread?=nil local
held:InputObject?=nil local function stop()held=nil if timer then task.cancel(
timer)timer=nil end end local function pulse()timer=nil if not held or s.owner:
IsDestroyed()then return end if s.ctx.popup or not s.ctx.canUseShortcuts()or not
UI.visibleIn(button,s.ctx.view)then stop()return end timer=task.delay(math.max(
0.03,o.Interval or 0.08),pulse)o.Callback()end local function start(e:
InputObject)if held then return end held=e timer=task.delay(math.max(0,o.Delay
or 0.4),pulse)o.Callback()end s.owner:Give(button.InputBegan:Connect(function(e)
if e.UserInputType==T.MouseButton1 or e.UserInputType==T.Touch then start(e)end
end))s.owner:Give(input.InputBegan:Connect(function(e)if gui.SelectedObject==
button and not input:GetFocusedTextBox()and not s.ctx.popup and(e.KeyCode==K.
ButtonA or e.KeyCode==K.Space or e.KeyCode==K.Return)then start(e)end end))s.
owner:Give(input.InputEnded:Connect(function(e)local h=held if h and(e==h or(e.
UserInputType==T.MouseButton1 and h.UserInputType==T.MouseButton1)or((h.KeyCode
==K.ButtonA or h.KeyCode==K.Space or h.KeyCode==K.Return)and h.KeyCode==e.
KeyCode))then stop()end end))s.owner:Give(button.MouseLeave:Connect(stop))UI.
onDisabled(s,stop)s.owner:Give(input.WindowFocusReleased:Connect(stop))s.owner:
Give(stop)return{Destroy=function(_)s.owner:Destroy()end}end local function
swipe(parent:Scope__DARKLUA_TYPE_E,o:SwipeOptions__DARKLUA_TYPE_as):
SwipeHandle__DARKLUA_TYPE_at local s=UI.row(parent,o.Title,0)local host=s.host
host.ClipsDescendants=true host.Size=UDim2.new(1,0,0,o.Height or 56)local panel=
UI.frame(s,host,'SwipePanel',UDim2.fromScale(1,1))panel.ZIndex=2 UI.surface(s,
panel,Theme.Radius.Control)Flux.effect(s.owner,function()panel.BackgroundColor3=
UI.palette(s).FlyoutFillDefault end)local face=UI.ghostButton(s,panel,
'SwipeFace',UDim2.fromScale(1,1))local label=UI.label(s,face,o.Title,false)label
.Size=UDim2.new(1,-32,1,0)label.Position=UDim2.fromOffset(16,0)local width=104
local left,right:TextButton?=nil,nil local base,offset=0,0 local slide,stopSlide
=UI.tween(s,panel)local function show(x:number,animate:boolean)offset=math.
clamp(x,if right then-width else 0,if left then width else 0)if left then left.
Visible=offset>0 left.Selectable=left.Visible end if right then right.Visible=
offset<0 right.Selectable=right.Visible end if animate then slide({Position=
UDim2.fromOffset(offset,0)},Theme.Motion.Control)else panel.Position=UDim2.
fromOffset(offset,0)end end local function action(v:SwipeAction__DARKLUA_TYPE_ar
,isLeft:boolean):TextButton local b=UI.button(s,host,v.Title,true)b.Size=UDim2.
new(0,width-8,1,-8)b.Position=if isLeft then UDim2.fromOffset(4,4)else UDim2.
new(1,-width+4,0,4)s.owner:Give(b.Activated:Connect(function()show(0,true)v.
Callback()end))return b end if o.Left then left=action(o.Left,true)end if o.
Right then right=action(o.Right,false)end show(0,false)track(s,face,function()
stopSlide()base=panel.Position.X.Offset return true end,function(x,y)if math.
abs(x)>math.abs(y)then show(base+x,false)end end,function(cancel)show(if cancel
then base elseif math.abs(offset)<width*0.4 then 0 else math.sign(offset)*width,
true)end)s.owner:Give(input.InputBegan:Connect(function(e)if gui.SelectedObject
~=face or s.ctx.popup then return end if e.KeyCode==K.Left or e.KeyCode==K.
DPadLeft then show(width,true)elseif e.KeyCode==K.Right or e.KeyCode==K.
DPadRight then show(-width,true)elseif e.KeyCode==K.Escape then show(0,true)end
end))return{Open=function(_,side)show(if side=='Left'then width else-width,true)
end,Close=function(_)show(0,true)end,Destroy=function(_)s.owner:Destroy()end}end
local function zoom(parent:Scope__DARKLUA_TYPE_E,o:ZoomOptions__DARKLUA_TYPE_au)
:ZoomHandle__DARKLUA_TYPE_av local s=UI.row(parent,'SemanticZoom',0)s.host.Size=
UDim2.new(1,0,0,o.Height or 240)local detail=UI.frame(s,s.host,'Detail',UDim2.
new(1,0,1,-40))local overview=UI.frame(s,s.host,'Overview',detail.Size)local
toggle=UI.ghostButton(s,s.host,'ZoomToggle',UDim2.new(1,-16,0,32))toggle.
Position=UDim2.fromOffset(8,4)local label=UI.label(s,toggle,'',false)label.Size=
UDim2.new(1,-24,1,0)label.Position=UDim2.fromOffset(12,0)local out=o.ZoomedOut==
true local function set(v:boolean)if s.owner:IsDestroyed()then return end local
changed=v~=out out=v detail.Visible=not out overview.Visible=out label.Text=if
out then'Show details'else'Show overview'local target=if out then overview else
detail target.Position=UDim2.fromOffset(0,40)if changed then local move=if out
then-8 else 8 if not s.ctx.motion or s.ctx.motion()=='Full'then target.Position=
UDim2.fromOffset(0,40+move)end if o.Changed then o.Changed(out)end end end set(
out)local a,b=UI.tween(s,detail),UI.tween(s,overview)local function change(v:
boolean)if out==v then return end set(v)local animate=if out then b else a
animate({Position=UDim2.fromOffset(0,40)},Theme.Motion.Control)end s.owner:Give(
toggle.Activated:Connect(function()change(not out)end))s.owner:Give(s.host.
InputChanged:Connect(function(e)if e.UserInputType==T.MouseWheel and(input:
IsKeyDown(K.LeftControl)or input:IsKeyDown(K.RightControl))then change(e.
Position.Z<0)end end))s.owner:Give(s.host.TouchPinch:Connect(function(_,scale)if
scale<0.8 then change(true)elseif scale>1.2 then change(false)end end))return{
Detail=detail,Overview=overview,SetZoomedOut=function(_,v)change(v)end,
IsZoomedOut=function(_)return out end,Destroy=function(_)s.owner:Destroy()end}
end return table.freeze({repeatButton=repeatButton,swipe=swipe,zoom=zoom,track=
track})end function __DARKLUA_BUNDLE_MODULES.w():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.w if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.w=v end return v.c end end do local function
__modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Gestures=
__DARKLUA_BUNDLE_MODULES.w()local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_ax):Handle__DARKLUA_TYPE_ay local s=UI.row(parent,
'ScrollViewer',0)s.host.Size=UDim2.new(1,0,0,o.Height or 240)local view=Flux.
create(s.owner,'ScrollingFrame',s.host,function(v:ScrollingFrame)v.Name=
'ScrollViewport'v.BackgroundTransparency=1 v.BorderSizePixel=0 v.Size=UDim2.
fromScale(1,1)v.CanvasSize=o.CanvasSize or UDim2.new()v.ScrollingDirection=o.
Direction or Enum.ScrollingDirection.Y v.AutomaticCanvasSize=if o.CanvasSize
then Enum.AutomaticSize.None else Enum.AutomaticSize.XY end)local content=UI.
frame(s,view,'ScrollContent',o.CanvasSize or UDim2.new(1,0,0,0))if not o.
CanvasSize then content.AutomaticSize=Enum.AutomaticSize.XY end UI.
adaptiveScroll(s,view,3,true)local rail=UI.frame(s,s.host,'AnnotatedScrollBar',
UDim2.new(0,36,1,0))rail.Position=UDim2.new(1,-36,0,0)local marks=UI.child(s,
rail)local function annotate(_:unknown,items:{Annotation__DARKLUA_TYPE_aw})if s.
owner:IsDestroyed()then return end marks.owner:Destroy()marks=UI.child(s,rail)
rail.Visible=#items>0 view.Size=UDim2.new(1,if rail.Visible then-36 else 0,1,0)
if#items==0 then return end local buttons:{TextButton}={}for i,v in items do
local b=UI.ghostButton(marks,rail,'ScrollMark',UDim2.fromOffset(32,24))buttons[i
]=b local text=UI.label(marks,b,v.Label,true)text.TextSize=Theme.Typography.
CaptionSize text.TextXAlignment=Enum.TextXAlignment.Center text.Size=UDim2.
fromScale(1,1)UI.tooltip(marks,b,v.Label,'Left')marks.owner:Give(b.Activated:
Connect(function()view.CanvasPosition=Vector2.new(view.CanvasPosition.X,v.Offset
*s.ctx.scale())end))end local function layout()local scale=s.ctx.scale()local
extent=math.max(1,(view.AbsoluteCanvasSize.Y-view.AbsoluteSize.Y)/scale)local
track=math.max(0,rail.AbsoluteSize.Y/scale-24)local bottom=-24 for i,b in
buttons do local y=math.round(math.clamp(items[i].Offset/extent,0,1)*track)b.
Visible=y>=bottom if b.Visible then bottom=y+24 b.Position=UDim2.fromOffset(2,y)
end end end marks.owner:Give(view:GetPropertyChangedSignal('AbsoluteCanvasSize')
:Connect(layout))marks.owner:Give(rail:GetPropertyChangedSignal('AbsoluteSize'):
Connect(layout))Flux.effect(marks.owner,layout)end annotate(nil,o.Annotations or
{})local busy=false local request=o.RefreshRequested local hint=UI.frame(s,s.
host,'RefreshIndicator',UDim2.fromOffset(160,32))hint.BackgroundTransparency=0
hint.Visible=false hint.ZIndex=4 hint.AnchorPoint=Vector2.new(0.5,0)hint.
Position=UDim2.new(0.5,0,0,4)local text=UI.label(s,hint,'',false)text.Size=UDim2
.fromScale(1,1)text.TextXAlignment=Enum.TextXAlignment.Center local stroke=UI.
surface(s,hint,Theme.Radius.Control)UI.paint(s,function(p)UI.paintFlyout(p,hint,
stroke)end)local function refresh()local callback=request if busy or not
callback or s.owner:IsDestroyed()then return end busy=true hint.Visible=true
text.Text='Refreshing\u{2026}'local done=false local function finish()if done or
s.owner:IsDestroyed()then return end done=true busy=false hint.Visible=false end
local ok,err=pcall(function()callback(finish)return true end)if not ok then
finish()error(err)end end if request then local ready=false Gestures.track(s,
view,function()ready=false return not busy and view.CanvasPosition.Y<=0 end,
function(x,y)ready=y>=math.max(24,o.PullThreshold or 64)and y>math.abs(x)hint.
Visible=y>8 and y>math.abs(x)text.Text=if ready then'Release to refresh'else
'Pull to refresh'end,function(cancel)if ready and not cancel then refresh()
elseif not busy then hint.Visible=false end end)end return{Content=content,View=
view,SetAnnotations=annotate,Refresh=function(_)refresh()end,IsRefreshing=
function(_)return busy end,ScrollTo=function(_,v)view.CanvasPosition=v end,
Destroy=function(_)s.owner:Destroy()end}end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.x():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.x if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.x=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Reorder
=__DARKLUA_BUNDLE_MODULES.n()local input=game:GetService('UserInputService')
local gui=game:GetService('GuiService')local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aA,flip:boolean)local items=table.
clone(o.Items)local indices:{[string]:number}={}for i,item in items do assert(
item.Id:find('%S')and not indices[item.Id],'Gallery requires unique item IDs')
items[i]=table.clone(item)indices[item.Id]=i end assert(#items>0 and(not o.
Default or indices[o.Default]),'Gallery requires a valid selection')local s=UI.
row(parent,o.Title,0)local heading=UI.label(s,s.host,o.Title,false)heading.
Position=UDim2.fromOffset(16,10)heading.Size=UDim2.new(1,-90,0,20)heading.
FontFace=Theme.Typography.SemiBoldFace local index,write=Flux.signal(indices[o.
Default or items[1].Id])local count=UI.label(s,s.host,'',true,'GalleryCount')
count.Position=UDim2.new(1,-80,0,10)count.Size=UDim2.fromOffset(64,20)count.
TextXAlignment=Enum.TextXAlignment.Right UI.paint(s,function()count.Text=if flip
then string.format('%d / %d',index(),#items)else if#items==1 then'1 item'else
string.format('%d items',#items)end)local function order():{string}local ids:{
string}={}for i,item in items do ids[i]=item.Id end return ids end local
function selectIndex(i:number?)if not i or not items[i]or s.owner:IsDestroyed()
or i==index()then return end write(i)if o.Callback then o.Callback(items[i].Id)
end end local body=UI.frame(s,s.host,if flip then'FlipView'else'GridView',UDim2.
new(1,-32,1,-50))body.Position=UDim2.fromOffset(16,36)local function
updateHeaderLayout(bodyY:number,compact:boolean)if compact then heading.Size=
UDim2.new(1,-32,0,20)count.Position=UDim2.fromOffset(16,30)count.Size=UDim2.new(
1,-32,0,18)count.TextXAlignment=Enum.TextXAlignment.Left else heading.Size=UDim2
.new(1,-90,0,20)count.Position=UDim2.new(1,-80,0,10)count.Size=UDim2.fromOffset(
64,20)count.TextXAlignment=Enum.TextXAlignment.Right end body.Position=UDim2.
fromOffset(16,bodyY)body.Size=UDim2.new(1,-32,1,-(bodyY+14))end if flip then s.
host.Size=UDim2.new(1,0,0,158)UI.surface(s,body,Theme.Radius.Control)body.
BackgroundTransparency=0 UI.paint(s,function(p)body.BackgroundColor3=p.
CardFillDefault end)local viewport=UI.frame(s,body,'Viewport',UDim2.new(1,-80,1,
0))viewport.Position=UDim2.fromOffset(40,0)viewport.ClipsDescendants=true local
pages:{Frame}={}local details:{TextLabel}={}local moves={}for i,item in items do
local page=UI.frame(s,viewport,'Page_'..item.Id,UDim2.fromScale(1,1))page.
Visible=i==index()pages[i]=page moves[i]=UI.tween(s,page)local symbol=UI.icon(s,
page,item.Icon or'folder',0,0,function(p)return p.AccentText end,30)if symbol
then symbol.Position=UDim2.new(0.5,-15,0,14)end local title=UI.label(s,page,item
.Title,false,'ItemTitle')title.FontFace=Theme.Typography.SemiBoldFace title.
TextXAlignment=Enum.TextXAlignment.Center title.Position=UDim2.fromOffset(8,51)
title.Size=UDim2.new(1,-16,0,20)local detail=UI.label(s,page,item.Description or
'',true,'ItemDescription')detail.TextXAlignment=Enum.TextXAlignment.Center
detail.Position=UDim2.fromOffset(8,72)detail.Size=UDim2.new(1,-16,0,34)detail.
TextWrapped=true detail.TextTruncate=Enum.TextTruncate.AtEnd detail.
TextYAlignment=Enum.TextYAlignment.Top details[i]=detail end local previous=
index()UI.paint(s,function()local current=index()if current==previous then
return end pages[previous].Visible=false local page=pages[current]page.Position=
UDim2.fromOffset(if current>previous then 28 else-28,0)page.Visible=true moves[
current]({Position=UDim2.fromOffset(0,0)},Theme.Motion.Slide)previous=current
end)local navButtons:{{btn:TextButton,right:boolean,glyph:Frame}}={}for _,step
in{-1,1}do local right=step==1 local b=UI.ghostButton(s,body,if right then
'FlipNext'else'FlipPrevious',UDim2.fromOffset(32,40))b.Position=UDim2.new(if
right then 1 else 0,if right then-36 else 4,0.5,-20)local glyph=UI.glyph(s,b,if
right then'chevronRight'else'chevronLeft',8,12,nil,16)UI.paint(s,function()b.
Visible=items[index()+step]~=nil end)s.owner:Give(b.Activated:Connect(function()
selectIndex(index()+step)end))table.insert(navButtons,{btn=b,right=right,glyph=
glyph})end local function layoutFlip()local rawW=s.host.AbsoluteSize.X/s.ctx.
scale()local compact=rawW>0 and rawW<230 updateHeaderLayout(if compact then 52
else 36,compact)if compact then s.host.Size=UDim2.new(1,0,0,214)viewport.
Position=UDim2.fromOffset(4,0)viewport.Size=UDim2.new(1,-8,1,-34)for _,d in
details do d.Size=UDim2.new(1,-16,0,40)end for _,nav in navButtons do nav.btn.
Size=UDim2.fromOffset(28,28)nav.btn.Position=UDim2.new(if nav.right then 1 else
0,if nav.right then-32 else 4,1,-32)nav.glyph.Position=UDim2.fromOffset(6,6)end
else s.host.Size=UDim2.new(1,0,0,158)viewport.Position=UDim2.fromOffset(40,0)
viewport.Size=UDim2.new(1,-80,1,0)for _,d in details do d.Size=UDim2.new(1,-16,0
,34)end for _,nav in navButtons do nav.btn.Size=UDim2.fromOffset(32,40)nav.btn.
Position=UDim2.new(if nav.right then 1 else 0,if nav.right then-36 else 4,0.5,-
20)nav.glyph.Position=UDim2.fromOffset(8,12)end end end layoutFlip()s.owner:
Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):Connect(layoutFlip))else
local tiles:{TextButton}={}local reorder=if o.CanReorder then Reorder.new(s)else
nil local arranged,setArranged=Flux.signal(0)local revision,columnCount=0,1
local layoutGrid:()->()local function move(id:string,to:number)local from=
indices[id]if not from or s.owner:IsDestroyed()then return end to=math.clamp(to,
1,#items)if to==from then return end local selected=items[index()].Id table.
insert(items,to,table.remove(items,from)::Item__DARKLUA_TYPE_az)table.insert(
tiles,to,table.remove(tiles,from)::TextButton)for i,item in items do indices[
item.Id]=i end write(indices[selected])revision+=1 setArranged(revision)
layoutGrid()if o.Reordered then o.Reordered(order(),id)end end local function
dragTile(id:string,tile:TextButton,start:Vector2):Drag__DARKLUA_TYPE_X?local
from=indices[id]local grab=start-tile.AbsolutePosition local ghost=Reorder.
preview(s,items[from].Title,tile.AbsoluteSize/s.ctx.scale())local gap=from
return{Scroll=Reorder.scroller(s,s.host),Move=function(at:Vector2)local factor=s
.ctx.scale()ghost.follow(at-grab)gap=0 for i,other in tiles do local corner,size
=other.AbsolutePosition,other.AbsoluteSize if at.Y>=corner.Y+size.Y or(at.Y>=
corner.Y and at.X>corner.X+size.X/2)then gap=i end end local after=tiles[gap+1]
local leading=after~=nil and(gap==0 or(at.Y>=after.AbsolutePosition.Y and at.Y<
after.AbsolutePosition.Y+after.AbsoluteSize.Y))local beside=if leading then
after else tiles[gap]local x=beside.AbsolutePosition.X+(if leading then-5*factor
else beside.AbsoluteSize.X+3*factor)ghost.mark(Vector2.new(x,beside.
AbsolutePosition.Y),Vector2.new(2,beside.AbsoluteSize.Y/factor))end,Finish=
function(apply:boolean)ghost.destroy()if apply then move(id,if gap>=from then
gap else gap+1)end end}end for i,item in items do local id=item.Id local b=UI.
ghostButton(s,body,'Tile_'..id,UDim2.fromOffset(100,76))tiles[i]=b local border=
UI.hairline(s.owner,b,function()arranged()return s.ctx.scale()/(if indices[id]==
index()then 2 else 1)end)local glyph=UI.icon(s,b,item.Icon or'folder',0,0,
function(p)return p.TextPrimary end,24)if glyph then glyph.Position=UDim2.new(
0.5,-12,0,13)end local caption=UI.label(s,b,item.Title,false,'TileTitle')caption
.TextXAlignment=Enum.TextXAlignment.Center caption.Size=UDim2.new(1,-12,0,20)
caption.Position=UDim2.fromOffset(6,45)UI.paint(s,function(p)arranged()border.
Color=if indices[id]==index()then p.AccentFillDefault else p.StrokeDefault end)s
.owner:Give(b.Activated:Connect(function(event)if not(reorder and reorder.
suppressed(event))then selectIndex(indices[id])end end))if reorder then s.owner:
Give(b.InputBegan:Connect(function(event)reorder.press(event,b,function(start)
return dragTile(id,b,start)end)end))end end local function layout()local rawW=s.
host.AbsoluteSize.X/s.ctx.scale()local compact=rawW>0 and rawW<230 local bodyY=
if compact then 52 else 36 updateHeaderLayout(bodyY,compact)local width=body.
AbsoluteSize.X/s.ctx.scale()local columns=math.clamp(math.floor((width+8)/116),1
,#items)columnCount=columns for i,b in tiles do local col=(i-1)%columns b.Size=
UDim2.new(1/columns,8/columns-8,0,76)b.Position=UDim2.new(col/columns,8*col/
columns,0,math.floor((i-1)/columns)*84)end s.host.Size=UDim2.new(1,0,0,bodyY+6+
math.ceil(#items/columns)*84)end layoutGrid=layout layout()s.owner:Give(s.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))s.owner:Give(body:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))if reorder then local
function held(a:Enum.KeyCode,b:Enum.KeyCode):boolean return input:IsKeyDown(a)or
input:IsKeyDown(b)end local grabbed:TextButton?=nil s.owner:Give(input.
InputBegan:Connect(function(event)local key=event.KeyCode local selected=gui.
SelectedObject local focused=if selected and table.find(tiles,selected::
TextButton)then selected::TextButton else nil if key==Enum.KeyCode.LeftAlt or
key==Enum.KeyCode.RightAlt or key==Enum.KeyCode.LeftShift or key==Enum.KeyCode.
RightShift then grabbed=focused return end local step=if key==Enum.KeyCode.Left
then-1 elseif key==Enum.KeyCode.Right then 1 elseif key==Enum.KeyCode.Up then-
columnCount elseif key==Enum.KeyCode.Down then columnCount else 0 local chosen=
grabbed or focused local from=if chosen then table.find(tiles,chosen)else nil if
step==0 or not from or s.ctx.popup or not s.ctx.canUseShortcuts()or input:
GetFocusedTextBox()or not held(Enum.KeyCode.LeftAlt,Enum.KeyCode.RightAlt)or not
held(Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift)then return end local tile=
tiles[from]move(items[from].Id,from+step)gui.SelectedObject=tile task.defer(
function()if not s.owner:IsDestroyed()then gui.SelectedObject=tile end end)end))
end end return{GetOrder=function(_:unknown)return order()end,GetValue=function(_
:unknown)return items[index()].Id end,SetValue=function(_:unknown,id:string)
selectIndex(indices[id])end,Destroy=function(_:unknown)s.owner:Destroy()end}end
return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.y():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.y if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.y=v end return v.c end end do local
function __modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aB)local items
=table.clone(o.Values)local indices:{[string]:number}={}for i,text in items do
assert(text:find('%S')and not indices[text],'SelectorBar requires unique labels'
)indices[text]=i end local initial=o.Default or items[1]assert(indices[initial],
'SelectorBar requires a valid selection')local s=UI.row(parent,o.Title,0)s.host.
Size=UDim2.new(1,0,0,84)local title=UI.label(s,s.host,o.Title,false)title.
FontFace=Theme.Typography.SemiBoldFace title.Position=UDim2.fromOffset(16,10)
title.Size=UDim2.new(1,-32,0,20)local rail=Flux.create(s.owner,'ScrollingFrame',
s.host,function(f:ScrollingFrame)f.Name='SelectorBar'f.BackgroundTransparency=1
f.BorderSizePixel=0 f.ScrollingDirection=Enum.ScrollingDirection.X f.
ScrollBarThickness=2 f.Size=UDim2.new(1,-8,0,44)f.Position=UDim2.fromOffset(4,32
)end)local line=UI.frame(s,rail,'SelectionLine',UDim2.fromOffset(16,3))line.
AnchorPoint=Vector2.new(0.5,0)line.BackgroundTransparency=0 line.ZIndex=2 UI.
round(s,line,'Pill')UI.paint(s,function(p)line.BackgroundColor3=p.
AccentFillDefault rail.ScrollBarImageColor3=p.StrokeStrong end)local read,write=
Flux.signal(initial)local grow,cancel=UI.tween(s,line)local offsets:{number}={}
local function reveal(snap:boolean)local i=indices[read()]local l,r=offsets[i],
offsets[i+1]cancel()line.Position=UDim2.fromOffset(math.round((l+r)/2),36)line.
Size=UDim2.fromOffset(if snap then 16 else 4,3)if not snap then grow({Size=UDim2
.fromOffset(16,3)},Theme.Motion.Control)end local x=rail.CanvasPosition.X local
width=rail.AbsoluteSize.X if width>0 then local scale=s.ctx.scale()rail.
CanvasPosition=Vector2.new(math.max(0,math.min(l*scale,math.max(x,r*scale-width)
)),0)end end local function set(v:string)if s.owner:IsDestroyed()or not indices[
v]or read()==v then return end write(v)reveal(false)if o.Callback then o.
Callback(v)end end local x=0 for i,text in items do offsets[i]=x local width=UI.
textWidth(text)+24 local b=UI.plainButton(s,rail,'Select_'..text,UDim2.
fromOffset(width,40))b.Position=UDim2.fromOffset(x,0)b.Text=text b.TextSize=
Theme.Typography.BodySize b.FontFace=Theme.Typography.BodyFace Flux.create(s.
owner,'UIPadding',b,function(p:UIPadding)p.PaddingBottom=UDim.new(0,3)end)local
hover,down=UI.pointer(s,b)UI.paint(s,function(p)b.TextColor3=if down()then p.
TextTertiary elseif hover()then p.TextSecondary else p.TextPrimary end)s.owner:
Give(b.Activated:Connect(function()set(text)end))x+=width end offsets[#items+1]=
x rail.CanvasSize=UDim2.fromOffset(x,0)reveal(true)s.owner:Give(rail:
GetPropertyChangedSignal('AbsoluteSize'):Connect(function()reveal(true)end))s.
owner:Give(rail:GetPropertyChangedSignal('AbsoluteCanvasSize'):Connect(function(
)reveal(true)end))return{GetValue=function(_:unknown)return read()end,SetValue=
function(_,v:string)set(v)end,Destroy=function(_:unknown)s.owner:Destroy()end}
end return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.z():
typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.z if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.z=v end return v.c end end do local
function __modImpl()local input=game:GetService('UserInputService')local UI=
__DARKLUA_BUNDLE_MODULES.i()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local months={'January','February','March','April',
'May','June','July','August','September','October','November','December'}local
lengths={31,28,31,30,31,30,31,31,30,31,30,31}local function days(y:number,m:
number)if m==2 and y%4==0 and(y%100~=0 or y%400==0)then return 29 end return
lengths[m]end local function validDate(v:string):boolean local year,month,day=v:
match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')local y,m,d=tonumber(year)or 0,tonumber(
month)or 0,tonumber(day)or 0 return y>=1900 and y<=2100 and m>=1 and m<=12 and d
>=1 and d<=days(y,m)end local function validTime(v:string):boolean local h,m=v:
match('^(%d%d):(%d%d)$')return(tonumber(h)or 24)<24 and(tonumber(m)or 60)<60 end
local function shiftMonth(year:number,month:number,delta:number):(number,number)
local total=(year-1900)*12+month-1+delta return 1900+math.floor(total/12),total%
12+1 end local function firstWeekday(year:number,month:number):number local y=
year-1 local offset=year-1900+math.floor(y/4)-math.floor(y/100)+math.floor(y/400
)-460+1 for i=1,month-1 do offset+=days(year,i)end return offset%7 end local
function center(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,text:string,name:string
?)local label=UI.label(s,parent,text,false,name)label.Size=UDim2.fromScale(1,1)
label.TextXAlignment=Enum.TextXAlignment.Center return label end local function
hairlineRule(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,name:string,pos:UDim2,size
:UDim2)local rule=UI.frame(s,parent,name,size)rule.Position=pos rule.
BackgroundTransparency=0 UI.paint(s,function(p)rule.BackgroundColor3=p.
CardStroke end)return rule end local function calendar(pop:Scope__DARKLUA_TYPE_E
,current:string,commit:(string)->())local year=tonumber(current:sub(1,4))or 2000
local month=tonumber(current:sub(6,7))or 1 local heading=UI.label(pop,pop.host,
'',false,'MonthTitle')heading.Size=UDim2.new(1,-80,0,32)heading.Position=UDim2.
fromOffset(8,0)heading.FontFace=Theme.Typography.SemiBoldFace local prev=UI.
ghostButton(pop,pop.host,'PreviousMonth',UDim2.fromOffset(32,32))local nextMonth
=UI.ghostButton(pop,pop.host,'NextMonth',UDim2.fromOffset(32,32))prev.Position=
UDim2.new(1,-68,0,0)nextMonth.Position=UDim2.new(1,-32,0,0)local function ink(p:
typeof(Theme.Dark)):Color3 return p.TextSecondary end UI.glyph(pop,prev,'up',10,
10,ink,12)UI.glyph(pop,nextMonth,'down',10,10,ink,12)UI.tooltip(pop,prev,
'Previous month')UI.tooltip(pop,nextMonth,'Next month')hairlineRule(pop,pop.host
,'CalendarRule',UDim2.fromOffset(0,38),UDim2.new(1,0,0,1))for i,day in{'Su','Mo'
,'Tu','We','Th','Fr','Sa'}do local l=UI.label(pop,pop.host,day,false)l.TextSize=
Theme.Typography.CaptionSize l.FontFace=Theme.Typography.SemiBoldFace l.
TextXAlignment=Enum.TextXAlignment.Center l.Position=UDim2.new((i-1)/7,0,0,42)l.
Size=UDim2.new(1/7,0,0,26)end local viewport=Flux.create(pop.owner,
'ScrollingFrame',pop.host,function(f:ScrollingFrame)f.Name='CalendarViewport'f.
BackgroundTransparency=1 f.BorderSizePixel=0 f.Position=UDim2.fromOffset(0,70)f.
Size=UDim2.new(1,0,1,-70)f.ScrollingDirection=Enum.ScrollingDirection.Y f.
CanvasSize=UDim2.new()f.ClipsDescendants=true f.Selectable=false end)UI.
adaptiveScroll(pop,viewport,3)local grid=UI.frame(pop,viewport,'CalendarGrid',
UDim2.fromScale(1,1))local cells:{Cell__DARKLUA_TYPE_aE}={}local hovered:number?
=nil local ring=UI.frame(pop,grid,'TodayRing',UDim2.fromOffset(30,30))ring.
AnchorPoint=Vector2.new(0.5,0.5)ring.ZIndex=2 ring.Visible=false UI.round(pop,
ring,'Pill')local ringStroke=UI.hairline(pop.owner,ring,pop.ctx.scale)local
today=os.date('%Y-%m-%d')::string local function paintCell(index:number)local
cell=cells[index]if not cell or not cell.button.Visible then return end local p=
UI.palette(pop)local chosen=cell.iso==current local isToday=cell.iso==today
local hot=hovered==index if isToday then cell.button.BackgroundTransparency=0
cell.button.BackgroundColor3=if hot then p.AccentFillHover else p.
AccentFillDefault cell.button.TextColor3=p.TextOnAccent ringStroke.Color=p.
TextOnAccent ring.Position=cell.button.Position ring.Visible=chosen else cell.
button.BackgroundTransparency=if hot then p.SubtleFillHoverTransparency else 1
cell.button.BackgroundColor3=p.SubtleFillHover cell.button.TextColor3=if chosen
then p.AccentText elseif cell.inMonth then p.TextPrimary else p.TextSecondary
end cell.stroke.Color=p.AccentFillDefault cell.stroke.Transparency=if chosen and
not isToday then 0 else 1 end local compactMonth=false local function monthTitle
():string local name=months[month]return(if compactMonth then name:sub(1,3)else
name)..' '..tostring(year)end local function render()local rawW=pop.host.
AbsoluteSize.X/pop.ctx.scale()compactMonth=rawW>0 and rawW<185 heading.Text=
monthTitle()ring.Visible=false prev.Visible=year>1900 or month>1 nextMonth.
Visible=year<2100 or month<12 local lead=firstWeekday(year,month)local monthDays
=days(year,month)local prevYear,prevMonth=shiftMonth(year,month,-1)local
prevDays=if prevYear>=1900 then days(prevYear,prevMonth)else 0 local nextYear,
nextMonthNum=shiftMonth(year,month,1)for index=1,42 do local slot=index-1 local
cellYear,cellMonth,cellDay=year,month,slot-lead+1 local inMonth=true if cellDay<
1 then inMonth=false cellYear,cellMonth,cellDay=prevYear,prevMonth,prevDays+
cellDay elseif cellDay>monthDays then inMonth=false cellYear,cellMonth,cellDay=
nextYear,nextMonthNum,cellDay-monthDays end local cell=cells[index]local valid=
cellYear>=1900 and cellYear<=2100 and cellDay>=1 cell.inMonth=inMonth cell.
button.Visible=valid if valid then cell.iso=string.format('%04d-%02d-%02d',
cellYear,cellMonth,cellDay)cell.button.Name=if inMonth then'Day'..cellDay else
'Adj'..cell.iso cell.button.Text=tostring(cellDay)if cell.iso==current then pop.
initialSelection=cell.button end paintCell(index)else cell.iso=''end end end for
index=1,42 do local slot=index-1 local b=Flux.create(pop.owner,'TextButton',grid
,function(v:TextButton)v.Name='Cell'..index v.AnchorPoint=Vector2.new(0.5,0.5)v.
Position=UDim2.fromScale((slot%7+0.5)/7,(math.floor(slot/7)+0.5)/6)v.Size=UDim2.
fromOffset(34,34)v.AutoButtonColor=false v.BorderSizePixel=0 v.Text=''v.TextSize
=Theme.Typography.BodySize v.FontFace=Theme.Typography.BodyFace end)UI.round(pop
,b,'Pill')UI.focusRing(pop,b,'Pill')local stroke=UI.hairline(pop.owner,b,pop.ctx
.scale)stroke.Transparency=1 local cell:Cell__DARKLUA_TYPE_aE={button=b,stroke=
stroke,iso='',inMonth=true}cells[index]=cell pop.owner:Give(b.MouseEnter:
Connect(function()hovered=index paintCell(index)end))pop.owner:Give(b.MouseLeave
:Connect(function()if hovered==index then hovered=nil end paintCell(index)end))
pop.owner:Give(b.Activated:Connect(function()if b.Visible and cell.iso~=''then
commit(cell.iso)end end))end local slide=UI.tween(pop,grid)local function change
(delta:number)local n=math.clamp((year-1900)*12+month-1+delta,0,201*12-1)month=n
%12+1 year=1900+math.floor(n/12)hovered=nil render()grid.Position=UDim2.
fromOffset(0,delta*7)slide({Position=UDim2.new()},Theme.Motion.Slide)end pop.
owner:Give(prev.Activated:Connect(function()change(-1)end))pop.owner:Give(
nextMonth.Activated:Connect(function()change(1)end))Flux.effect(pop.owner,render
)local function resize()local available=viewport.AbsoluteSize/pop.ctx.scale()
local rawW=available.X local height=math.max(6*24,math.floor(available.Y))
viewport.ScrollingEnabled=height>available.Y viewport.CanvasSize=UDim2.
fromOffset(0,height)grid.Size=UDim2.new(1,0,0,height)local diameter=math.clamp(
math.floor(math.min(rawW/7,height/6))-2,1,40)for _,cell in cells do cell.button.
Size=UDim2.fromOffset(diameter,diameter)end ring.Size=UDim2.fromOffset(math.max(
1,diameter-4),math.max(1,diameter-4))local nextCompact=rawW>0 and rawW<185 if
nextCompact~=compactMonth then compactMonth=nextCompact heading.Text=monthTitle(
)end end pop.owner:Give(viewport:GetPropertyChangedSignal('AbsoluteSize'):
Connect(resize))resize()return function(value:string)current=value year=
tonumber(value:sub(1,4))::number month=tonumber(value:sub(6,7))::number render()
end end local function inline(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_aC)local current=o.Default or os.date('%Y-%m-%d')::string
assert(validDate(current),'Invalid calendar default')local s=UI.row(parent,o.
Title,0)s.host.Size=UDim2.new(1,0,0,382)local title=UI.label(s,s.host,o.Title,
false)title.FontFace=Theme.Typography.SemiBoldFace title.Position=UDim2.
fromOffset(16,10)title.Size=UDim2.new(1,-110,0,24)local today=UI.ghostButton(s,s
.host,'Today',UDim2.fromOffset(72,28))today.Position=UDim2.new(1,-84,0,8)today.
Text='Today'today.TextSize=Theme.Typography.BodySize today.FontFace=Theme.
Typography.BodyFace UI.paint(s,function(p)today.TextColor3=p.AccentText end)
local body=UI.frame(s,s.host,'CalendarView',UDim2.new(1,-32,0,328))body.Position
=UDim2.new(0.5,0,0,42)body.AnchorPoint=Vector2.new(0.5,0)local function
layoutHeader()local rawW=s.host.AbsoluteSize.X/s.ctx.scale()if rawW>0 and rawW<
220 then s.host.Size=UDim2.new(1,0,0,408)title.Size=UDim2.new(1,-32,0,24)today.
Position=UDim2.fromOffset(12,34)body.Position=UDim2.new(0.5,0,0,68)else s.host.
Size=UDim2.new(1,0,0,382)title.Size=UDim2.new(1,-110,0,24)today.Position=UDim2.
new(1,-84,0,8)body.Position=UDim2.new(0.5,0,0,42)end end layoutHeader()s.owner:
Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):Connect(layoutHeader))Flux.
create(s.owner,'UISizeConstraint',body,function(c:UISizeConstraint)c.MaxSize=
Vector2.new(336,328)end)local show:(string)->()local function set(v:string)if s.
owner:IsDestroyed()or not validDate(v)then return end local changed=current~=v
current=v show(v)if changed and o.Callback then o.Callback(v)end end show=
calendar(UI.child(s,body),current,set)s.owner:Give(today.Activated:Connect(
function()set(os.date('%Y-%m-%d')::string)end))return{GetValue=function(_:
unknown)return current end,SetValue=function(_:unknown,v:string)set(v)end,
Destroy=function(_:unknown)s.owner:Destroy()end}end local FOOTER=41 local
function pickerFooter(pop:Scope__DARKLUA_TYPE_E,accept:()->())hairlineRule(pop,
pop.host,'PickerFooterRule',UDim2.new(0,0,1,-37),UDim2.new(1,0,0,1))local
function part(name:string,icon:string,right:boolean,run:()->())local b=UI.
ghostButton(pop,pop.host,name,UDim2.new(0.5,-2,0,32))b.Position=UDim2.new(if
right then 0.5 else 0,if right then 2 else 0,1,-32)local glyph=UI.glyph(pop,b,
icon,0,0,nil,16)glyph.AnchorPoint=Vector2.new(0.5,0.5)glyph.Position=UDim2.
fromScale(0.5,0.5)pop.owner:Give(b.Activated:Connect(function()run()end))return
b end local confirm=part('Accept','check',false,accept)pop.initialSelection=pop.
initialSelection or confirm part('Dismiss','close',true,function()pop.owner:
Destroy()end)end local function wheels(pop:Scope__DARKLUA_TYPE_E,columns:{
Column__DARKLUA_TYPE_aD},accept:()->())local rows:{()->()}={}local radius,
rowHeight,selectedTop=3,40,120 local function refresh()for _,update in rows do
update()end end local band=UI.frame(pop,pop.host,'PickerSelection',UDim2.new(1,0
,0,40))band.BackgroundTransparency=0 UI.round(pop,band,Theme.Radius.Control)UI.
paint(pop,function(p)band.BackgroundColor3=p.AccentFillDefault end)local
dragging:{event:InputObject,y:number,column:Column__DARKLUA_TYPE_aD}?=nil local
dragged=false for i,column in columns do if i>1 then hairlineRule(pop,pop.host,
'PickerColumnRule',UDim2.new(column.x,0,0,0),UDim2.new(0,1,1,-37))end for offset
=-3,3 do local b=UI.ghostButton(pop,pop.host,column.name..'Step'..offset,UDim2.
new(column.width,-2,0,40))b.FontFace=Theme.Typography.BodyFace b.TextSize=Theme.
Typography.BodySize b.TextTruncate=Enum.TextTruncate.AtEnd b.ZIndex=2 UI.paint(
pop,function(p)b.TextColor3=if offset==0 then p.TextOnAccent else p.TextPrimary
end)table.insert(rows,function()local value=column.text(offset)b.Visible=math.
abs(offset)<=radius and value~=nil b.Size=UDim2.new(column.width,-2,0,rowHeight)
b.Position=UDim2.new(column.x,1,0,selectedTop+offset*rowHeight)b.Text=value or''
end)pop.owner:Give(b.Activated:Connect(function()if b.Visible and offset~=0 and
not dragged then column.move(offset)refresh()end end))pop.owner:Give(b.
InputBegan:Connect(function(event)dragged=false if event.UserInputType==Enum.
UserInputType.Touch or event.UserInputType==Enum.UserInputType.MouseButton1 then
dragging={event=event,y=event.Position.Y,column=column}end end))pop.owner:Give(b
.InputChanged:Connect(function(event)if event.UserInputType==Enum.UserInputType.
MouseWheel then column.move(if event.Position.Z>0 then-1 else 1)refresh()end end
))end end pop.owner:Give(input.InputChanged:Connect(function(event)local d=
dragging if d and(event==d.event or(d.event.UserInputType==Enum.UserInputType.
MouseButton1 and event.UserInputType==Enum.UserInputType.MouseMovement))then
local pitch=rowHeight*pop.ctx.scale()local delta=math.round((d.y-event.Position.
Y)/pitch)if delta~=0 then dragged=true d.y-=delta*pitch d.column.move(delta)
refresh()end end end))pop.owner:Give(input.InputEnded:Connect(function(event)
local d=dragging if d and(event==d.event or event.UserInputType==d.event.
UserInputType)then dragging=nil end end))local function layoutRows()local
available=math.max(0,math.floor(pop.host.AbsoluteSize.Y/pop.ctx.scale())-FOOTER)
radius=if available>=7*32 then 3 elseif available>=5*30 then 2 else 1 rowHeight=
math.min(40,math.floor(available/(2*radius+1)))selectedTop=math.floor((available
-rowHeight)/2)band.Size=UDim2.new(1,0,0,rowHeight)band.Position=UDim2.
fromOffset(0,selectedTop)refresh()end pop.owner:Give(pop.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layoutRows))layoutRows()
pickerFooter(pop,accept)end local function dateFields(pop:Scope__DARKLUA_TYPE_E,
current:string,commit:(string)->())local y=tonumber(current:sub(1,4))::number
local m=tonumber(current:sub(6,7))::number local d=tonumber(current:sub(9,10))::
number local function fit()d=math.min(d,days(y,m))end wheels(pop,{{name='Month',
x=0,width=0.46,text=function(offset:number)return months[(m-1+offset)%12+1]end,
move=function(delta:number)m=(m-1+delta)%12+1 fit()end},{name='Day',x=0.46,width
=0.22,text=function(offset:number)return tostring((d-1+offset)%days(y,m)+1)end,
move=function(delta:number)d=(d-1+delta)%days(y,m)+1 end},{name='Year',x=0.68,
width=0.32,text=function(offset:number)local year=y+offset return if year>=1900
and year<=2100 then tostring(year)else nil end,move=function(delta:number)y=math
.clamp(y+delta,1900,2100)fit()end}},function()commit(string.format(
'%04d-%02d-%02d',y,m,d))end)end local function time(pop:Scope__DARKLUA_TYPE_E,
current:string,commit:(string)->())local value={tonumber(current:sub(1,2))or 0,
tonumber(current:sub(4,5))or 0}local columns:{Column__DARKLUA_TYPE_aD}={}for i,
name in{'Hour','Minute'}do local count=if i==1 then 24 else 60 columns[i]={name=
name,x=(i-1)*0.5,width=0.5,text=function(offset:number)return string.format(
'%02d',(value[i]+offset)%count)end,move=function(delta:number)value[i]=(value[i]
+delta)%count end}end wheels(pop,columns,function()commit(string.format(
'%02d:%02d',value[1],value[2]))end)end local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aC,isDate:boolean,fields:boolean?)
local valid=if isDate then validDate else validTime local current=o.Default or(
if isDate then os.date('%Y-%m-%d')::string else'09:00')assert(valid(current),
'Invalid picker default')local s=UI.row(parent,o.Title,60,o.Icon,o.Description)
local segmented=fields==true or not isDate local button=UI.button(s,s.host,if
fields then'DatePicker'elseif isDate then'CalendarDatePicker'else'TimePicker',
false,if segmented then 0 else 12,if segmented then 0 else 36)UI.trailing(s,
button,function(maxW:number,narrow:boolean)return if narrow then maxW elseif
segmented then 220 else 184 end)local display:(string)->()if segmented then
button.Text=''local labels:{TextLabel}={}local names=if fields then{'MonthField'
,'DayField','YearField'}else{'HourField','MinuteField'}local starts=if fields
then{0,0.46,0.68}else{0,0.5}for i,x in starts do local label=center(s,button,'',
names[i])label.Position=UDim2.fromScale(x,0)label.Size=UDim2.fromScale((starts[i
+1]or 1)-x,1)label.TextTruncate=Enum.TextTruncate.AtEnd labels[i]=label if i>1
then hairlineRule(s,button,'FieldDivider',UDim2.new(x,0,0,1),UDim2.new(0,1,1,-2)
)end end display=function(v:string)if not fields then labels[1].Text,labels[2].
Text=v:sub(1,2),v:sub(4,5)return end local month=months[tonumber(v:sub(6,7))::
number]labels[1].Text=if button.Size.X.Offset*0.46>=84 then month else month:
sub(1,3)labels[2].Text=tostring(tonumber(v:sub(9,10)))labels[3].Text=v:sub(1,4)
end s.owner:Give(button:GetPropertyChangedSignal('Size'):Connect(function()
display(current)end))else button.TextXAlignment=Enum.TextXAlignment.Left local
icon=UI.glyph(s,button,'calendar',0,0,function(p)return p.TextSecondary end,16)
icon.AnchorPoint=Vector2.new(0,0.5)icon.Position=UDim2.new(1,9,0.5,0)display=
function(v:string)button.Text=v end end display(current)local function set(v:
string)if s.owner:IsDestroyed()or not valid(v)then return end if s.ctx.
popupAnchor==button then UI.dismiss(s.ctx)end if current==v then return end
current=v display(v)if o.Callback then o.Callback(v)end end s.owner:Give(button.
Activated:Connect(function()local pop=UI.popup(s,button,if segmented then(if
fields then 296 else 242)else 304,if segmented then 8+7*40+FOOTER else 16+70+6*
42,{pad=if segmented then 4 else 8})if pop.owner:IsDestroyed()then return end if
fields then dateFields(pop,current,set)elseif isDate then calendar(pop,current,
set)else time(pop,current,set)end end))return{GetValue=function(_:unknown)return
current end,SetValue=function(_,v:string)set(v)end,Destroy=function(_:unknown)s.
owner:Destroy()end}end return table.freeze({new=new,inline=inline})end function
__DARKLUA_BUNDLE_MODULES.A():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.A if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.A=v end
return v.c end end do local function __modImpl()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Actions=
__DARKLUA_BUNDLE_MODULES.k()local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_aF)local items=table.clone(o.Items)local hasTitle=o.Title
~=nil and o.Title~=''local s=UI.row(parent,o.Title or'Breadcrumb',0)s.host.Size=
UDim2.new(1,0,0,if hasTitle then 74 else 48)if hasTitle then local title=UI.
label(s,s.host,o.Title::string,false)title.FontFace=Theme.Typography.
SemiBoldFace title.Position=UDim2.fromOffset(16,10)title.Size=UDim2.new(1,-32,0,
20)end local rail=UI.frame(s,s.host,'BreadcrumbBar',UDim2.new(1,-28,0,32))rail.
Position=UDim2.fromOffset(14,if hasTitle then 34 else 8)rail.ClipsDescendants=
true local itemOwner=s.owner:Fork()local CHEVRON,ELLIPSIS=16,20 local first=0
local function pick(i:number)if o.Callback then o.Callback(items[i],i)end end
local function rebuild(force:boolean)local widths:{number}={}for i,text in items
do widths[i]=UI.textWidth(text)+6 end local available=rail.AbsoluteSize.X/s.ctx.
scale()local start=1 if available>0 then local used=0 for i,width in widths do
used+=width+(if i>1 then CHEVRON else 0)end while start<#items and used+(if
start>1 then ELLIPSIS+CHEVRON else 0)>available do used-=widths[start]+CHEVRON
start+=1 end end if start==first and not force then return end first=start
itemOwner:Destroy()itemOwner=s.owner:Fork()local sub:Scope__DARKLUA_TYPE_E={
owner=itemOwner,ctx=s.ctx,host=rail}local x=0 local function crumb(name:string,
width:number):(TextButton,()->boolean,()->boolean)local button=UI.plainButton(
sub,rail,name,UDim2.fromOffset(width,28))button.Position=UDim2.fromOffset(x,2)x
+=width return button,UI.pointer(sub,button)end local function chevron()UI.
glyph(sub,rail,'chevronRight',x+2,10,function(p)return p.TextSecondary end,12)x
+=CHEVRON end if start>1 then local button,hover,down=crumb('CrumbOverflow',
ELLIPSIS)UI.glyph(sub,button,'more',2,6,function(p)return if down()then p.
TextTertiary elseif hover()then p.TextSecondary else p.TextPrimary end,16)UI.
tooltip(sub,button,'Show path')itemOwner:Give(button.Activated:Connect(function(
)local hidden:{MenuItem__DARKLUA_TYPE_M}={}for i=start-1,1,-1 do table.insert(
hidden,{Title=items[i],Callback=function()pick(i)end})end Actions.menuFlyout(s,{
Anchor=button,AlignLeft=true,Items=hidden})end))chevron()end for i=start,#items
do local text=items[i]local last=i==#items local room=if last and available>0
then math.min(widths[i],math.max(1,available-x))else widths[i]local button,hover
,down=crumb('Crumb_'..text,room)local label=UI.label(sub,button,text,false)label
.Position=UDim2.fromOffset(2,0)label.Size=UDim2.new(1,-4,1,0)UI.paint(sub,
function(p)label.TextColor3=if down()then p.TextTertiary elseif hover()then p.
TextSecondary else p.TextPrimary end)itemOwner:Give(button.Activated:Connect(
function()pick(i)end))if not last then chevron()end end end s.owner:Give(rail:
GetPropertyChangedSignal('AbsoluteSize'):Connect(function()rebuild(false)end))
rebuild(true)return{GetItems=function(_:unknown)return table.clone(items)end,
SetItems=function(_,nextItems:{string})if s.owner:IsDestroyed()then return end
items=table.clone(nextItems)rebuild(true)end,Destroy=function(_:unknown)s.owner:
Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.B():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.B if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.B=v end
return v.c end end do local function __modImpl()local Actions=
__DARKLUA_BUNDLE_MODULES.k()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Shortcuts=__DARKLUA_BUNDLE_MODULES.j()local
function commandWidth(cmd:Command__DARKLUA_TYPE_aG):number local hasIcon=cmd.
Icon~=nil and cmd.Icon~=''local textW=math.ceil(UI.measure(cmd.Title,Theme.
Typography.CaptionSize,Theme.Typography.Body,Vector2.new(400,32)).X)return(if
hasIcon then 30 else 10)+textW+12 end local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aI):Handle__DARKLUA_TYPE_aH local
primary=table.clone(o.Primary)local secondary=if o.Secondary then table.clone(o.
Secondary)else{}assert(#primary>0 or#secondary>0,
'CommandBar requires at least one command')local hasTitle=o.Title~=nil and o.
Title~=''local s=UI.row(parent,o.Title or'CommandBar',0)s.host.Size=UDim2.new(1,
0,0,if hasTitle then 82 else 52)if hasTitle then local title=UI.label(s,s.host,o
.Title::string,false)title.FontFace=Theme.Typography.SemiBoldFace title.Position
=UDim2.fromOffset(16,10)title.Size=UDim2.new(1,-32,0,20)end local bar=UI.frame(s
,s.host,'CommandBar',UDim2.new(1,-24,0,36))bar.Position=UDim2.fromOffset(12,if
hasTitle then 38 else 8)local moreBtn=UI.ghostButton(s,bar,'CommandMore',UDim2.
fromOffset(36,36))moreBtn.AnchorPoint=Vector2.new(1,0)moreBtn.Position=UDim2.
fromScale(1,0)UI.glyph(s,moreBtn,'more',10,10,function(p)return p.TextPrimary
end,16)UI.tooltip(s,moreBtn,'More commands')local disabled:{[
Command__DARKLUA_TYPE_aG]:boolean}={}local checked:{[Command__DARKLUA_TYPE_aG]:
boolean}={}local byId:{[string]:Command__DARKLUA_TYPE_aG}={}local parts:{[
Command__DARKLUA_TYPE_aG]:CommandButton__DARKLUA_TYPE_H}={}for _,list in{primary
,secondary}do for _,cmd in list do disabled[cmd]=cmd.Disabled==true checked[cmd]
=cmd.Checked==true if cmd.Id then assert(not byId[cmd.Id],'Duplicate command '..
cmd.Id)byId[cmd.Id]=cmd end end end local function setChecked(cmd:
Command__DARKLUA_TYPE_aG,on:boolean)checked[cmd]=on local part=parts[cmd]if part
then part.setChecked(on)end end local function invoke(cmd:
Command__DARKLUA_TYPE_aG)if disabled[cmd]then return end if cmd.Toggle then
setChecked(cmd,not checked[cmd])end cmd.Callback()end for _,list in{primary,
secondary}do for _,cmd in list do if cmd.Accelerator then Shortcuts.bind(s,cmd.
Accelerator,function()invoke(cmd)end,function()return not disabled[cmd]and UI.
visibleIn(s.host,s.ctx.view)end)end end end local overflow:{
Command__DARKLUA_TYPE_aG}={}local widths:{number}={}local buttons:{TextButton}={
}for i,cmd in primary do local part=UI.commandButton(s,bar,'Cmd_'..cmd.Title,cmd
.Title,cmd.Icon,cmd.IconOnly,cmd)local btn=part.button parts[cmd]=part widths[i]
=part.width s.owner:Give(btn.Activated:Connect(function()UI.dismiss(s.ctx)
invoke(cmd)end))buttons[i]=btn end local lastFit=-1 local function rebuild()
local rawW=bar.AbsoluteSize.X/s.ctx.scale()local avail=if rawW>0 then rawW else
600 local reserveMore=if#secondary>0 then 40 else 0 local fit=0 local used=0 for
i,w in widths do local remaining=#primary-i local needMore=#secondary>0 or
remaining>0 local limit=avail-(if needMore then 40 else 0)if used+w<=limit then
used+=w+4 fit=i else break end end moreBtn.Visible=fit<#primary or reserveMore>0
if fit==lastFit then return end lastFit=fit if s.ctx.popupAnchor==moreBtn then
UI.dismiss(s.ctx)end table.clear(overflow)for i=fit+1,#primary do table.insert(
overflow,primary[i])end for _,cmd in secondary do table.insert(overflow,cmd)end
local x=0 for i,btn in buttons do local shown=i<=fit btn.Visible=shown if shown
then btn.Position=UDim2.fromOffset(x,0)x+=widths[i]+4 end end end s.owner:Give(
moreBtn.Activated:Connect(function()if#overflow==0 then return end local items:{
MenuItem__DARKLUA_TYPE_M}={}for i,cmd in overflow do if i>1 and i==#primary-
lastFit+1 then table.insert(items,{Separator=true})end table.insert(items,{Title
=cmd.Title,Icon=cmd.Icon,Accelerator=cmd.Accelerator,Checked=if cmd.Toggle then
checked[cmd]else nil,Disabled=disabled[cmd],Callback=function()invoke(cmd)end})
end Actions.menuFlyout(s,{Anchor=moreBtn,Items=items})end))s.owner:Give(bar:
GetPropertyChangedSignal('AbsoluteSize'):Connect(rebuild))rebuild()local
function find(id:string):Command__DARKLUA_TYPE_aG return assert(byId[id],
'Unknown command '..id)end return{SetEnabled=function(_,id,on)local cmd=find(id)
if s.owner:IsDestroyed()or disabled[cmd]==not on then return end disabled[cmd]=
not on local part=parts[cmd]if part then part.setEnabled(on)end end,IsEnabled=
function(_,id)return not disabled[find(id)]end,SetChecked=function(_,id,on)if
not s.owner:IsDestroyed()then setChecked(find(id),on)end end,IsChecked=function(
_,id)return checked[find(id)]end,Destroy=function(_:unknown)s.owner:Destroy()end
}end local function flyout(parent:Scope__DARKLUA_TYPE_E,o:
FlyoutOptions__DARKLUA_TYPE_aJ):Handle__DARKLUA_TYPE_F local primary=table.
clone(o.Primary)local secondary=if o.Secondary then table.clone(o.Secondary)else
{}assert(#primary>0 or#secondary>0,
'CommandBarFlyout requires at least one command')local items:{
MenuItem__DARKLUA_TYPE_M}={}for _,commands in{primary,secondary}do for _,cmd in
commands do table.insert(items,{Title=cmd.Title,Icon=cmd.Icon,Disabled=cmd.
Disabled,Toggle=cmd.Toggle,Checked=cmd.Checked,Accelerator=cmd.Accelerator,
Callback=cmd.Callback})end end if#primary==0 then return Actions.menuFlyout(
parent,{Anchor=o.Anchor,Items=items})end local totalW=8 local widths:{number}={}
for i,cmd in primary do local hasIcon=cmd.Icon~=nil and cmd.Icon~=''local w=if
hasIcon then 36 else math.max(44,commandWidth(cmd))widths[i]=w totalW+=w+2 end
if#secondary>0 then totalW+=9+36 end local pop=UI.popup(parent,o.Anchor,totalW,
44,{pad=4,lightDismiss=true})if pop.owner:IsDestroyed()then return{Destroy=
function(_self:unknown)pop.owner:Destroy()end}end local buttons:{TextButton}={}
local x=0 for i,cmd in primary do local hasIcon=cmd.Icon~=nil and cmd.Icon~=''
local w=widths[i]local btn=UI.ghostButton(pop,pop.host,'FlyoutCmd_'..cmd.Title,
UDim2.fromOffset(w,36))buttons[i]=btn btn.Position=UDim2.fromOffset(x,0)if
hasIcon then UI.icon(pop,btn,cmd.Icon,10,10,nil,16)UI.tooltip(pop,btn,cmd.Title)
else local lbl=UI.label(pop,btn,cmd.Title,false)lbl.TextSize=Theme.Typography.
CaptionSize lbl.TextXAlignment=Enum.TextXAlignment.Center lbl.Size=UDim2.
fromScale(1,1)end pop.owner:Give(btn.Activated:Connect(function()pop.owner:
Destroy()cmd.Callback()end))x+=w+2 end local sep=UI.frame(pop,pop.host,
'CommandDivider',UDim2.fromOffset(1,20))sep.Position=UDim2.new(1,-42,0,8)sep.
BackgroundTransparency=0 local rule=UI.frame(pop,pop.host,'OverflowDivider',
UDim2.new(1,8,0,1))rule.Position=UDim2.fromOffset(-4,40)rule.
BackgroundTransparency=0 UI.paint(pop,function(p)sep.BackgroundColor3=p.Divider
rule.BackgroundColor3=p.Divider end)local moreBtn=UI.ghostButton(pop,pop.host,
'FlyoutMore',UDim2.fromOffset(36,36))moreBtn.Position=UDim2.new(1,-36,0,0)UI.
glyph(pop,moreBtn,'more',10,10,nil,16)UI.tooltip(pop,moreBtn,'More commands')
local list,rows=Actions.fillMenu(pop,items)local expanded=false local fit=-1
local resize=pop.resizePopup::(number,number)->()local function layout()local
available=parent.ctx.view.AbsoluteSize/parent.ctx.scale()-Vector2.new(16,16)
local count,width=#primary,totalW if totalW>available.X then count,width=0,8+9+
36 for i,w in widths do if width+w+2>available.X then break end count=i width+=w
+2 end end if available.Y<85 and count<#items then count=0 end if fit~=count
then fit=count for i,btn in buttons do btn.Visible=i<=fit end for i,row in rows
do row.Visible=i>fit end list.CanvasPosition=Vector2.zero end local hasMore=fit>
0 and fit<#items if not hasMore then expanded=false end moreBtn.Visible=hasMore
sep.Visible=hasMore rule.Visible=expanded list.Visible=expanded or fit==0 local
top=if fit==0 then 0 else 45 list.Position=UDim2.fromOffset(-4,top)list.Size=
UDim2.new(1,8,1,-top)if list.Visible then resize(if fit==0 then 208 else math.
max(width,208),top+Actions.menuHeight(items,fit+1))else resize(width,44)end end
pop.owner:Give(moreBtn.Activated:Connect(function()expanded=not expanded layout(
)end))pop.owner:Give(parent.ctx.view:GetPropertyChangedSignal('AbsoluteSize'):
Connect(layout))layout()return{Destroy=function(_self:unknown)pop.owner:Destroy(
)end}end return table.freeze({new=new,flyout=flyout})end function
__DARKLUA_BUNDLE_MODULES.C():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.C if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.C=v end
return v.c end end do local function __modImpl()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local function pipsPager(parent:
Scope__DARKLUA_TYPE_E,o:PipsOptions__DARKLUA_TYPE_aK)local count=math.max(1,math
.floor(o.Count))local initial=math.clamp(math.floor(o.Default or 1),1,count)
local s=UI.row(parent,o.Title,60,o.Icon,o.Description)local host=UI.frame(s,s.
host,'PipsPager',UDim2.new())local read,write=Flux.signal(initial)local pipOwner
=s.owner:Fork()local function layoutHost(maxW:number,narrow:boolean):number
local ideal=math.min(count*16+64,maxW)return if narrow then maxW else ideal end
local refresh=UI.trailing(s,host,layoutHost)local prevBtn=UI.ghostButton(s,host,
'PrevPage',UDim2.fromOffset(28,28))prevBtn.AnchorPoint=Vector2.new(0,0.5)prevBtn
.Position=UDim2.fromScale(0,0.5)local nextBtn=UI.ghostButton(s,host,'NextPage',
UDim2.fromOffset(28,28))nextBtn.AnchorPoint=Vector2.new(1,0.5)nextBtn.Position=
UDim2.fromScale(1,0.5)UI.glyph(s,prevBtn,'chevronLeft',9,9,function(p)return if
o.Wrap or read()>1 then p.TextPrimary else p.TextDisabled end,10)UI.glyph(s,
nextBtn,'chevronRight',9,9,function(p)return if o.Wrap or read()<count then p.
TextPrimary else p.TextDisabled end,10)UI.tooltip(s,prevBtn,'Previous page')UI.
tooltip(s,nextBtn,'Next page')local strip=UI.frame(s,host,'Pips',UDim2.new(1,-60
,1,0))strip.Position=UDim2.fromOffset(30,0)Flux.create(s.owner,'UIListLayout',
strip,function(l:UIListLayout)l.FillDirection=Enum.FillDirection.Horizontal l.
HorizontalAlignment=Enum.HorizontalAlignment.Center l.VerticalAlignment=Enum.
VerticalAlignment.Center l.SortOrder=Enum.SortOrder.LayoutOrder end)local
function set(nextIndex:number)if s.owner:IsDestroyed()then return end local idx=
math.clamp(math.floor(nextIndex),1,count)if idx==read()then return end write(idx
)if o.Callback then o.Callback(idx)end end local function step(delta:number)
local target=read()+delta if o.Wrap then target=(target-1)%count+1 end set(
target)end local function rebuildPips()pipOwner:Destroy()pipOwner=s.owner:Fork()
local sub:Scope__DARKLUA_TYPE_E={owner=pipOwner,ctx=s.ctx,host=strip}for i=1,
count do local btn=UI.ghostButton(sub,strip,'Pip_'..i,UDim2.fromOffset(16,20))
btn.LayoutOrder=i local dot=UI.frame(sub,btn,'Dot',UDim2.fromOffset(4,4))dot.
AnchorPoint=Vector2.new(0.5,0.5)dot.Position=UDim2.fromScale(0.5,0.5)dot.
BackgroundTransparency=0 UI.round(sub,dot,'Pill')local tween=UI.tween(sub,dot)
local hover,setHover=Flux.signal(false)Flux.effect(pipOwner,function()local
active=read()==i local p=UI.palette(s)dot.BackgroundColor3=if active or hover()
then p.TextSecondary else p.StrokeStrong local d=if active then 6 elseif hover()
then 5 else 4 tween({Size=UDim2.fromOffset(d,d)},Theme.Motion.Control)end)
pipOwner:Give(btn.MouseEnter:Connect(function()setHover(true)end))pipOwner:Give(
btn.MouseLeave:Connect(function()setHover(false)end))pipOwner:Give(btn.Activated
:Connect(function()set(i)end))end refresh()end Flux.effect(s.owner,function()
prevBtn.Interactable=o.Wrap==true or read()>1 nextBtn.Interactable=o.Wrap==true
or read()<count end)s.owner:Give(prevBtn.Activated:Connect(function()step(-1)end
))s.owner:Give(nextBtn.Activated:Connect(function()step(1)end))rebuildPips()
return{GetValue=function(_:unknown)return read()end,SetValue=function(_,v:number
)set(v)end,SetCount=function(_,nextCount:number)if s.owner:IsDestroyed()then
return end count=math.max(1,math.floor(nextCount))if read()>count then write(
count)end rebuildPips()end,Destroy=function(_:unknown)s.owner:Destroy()end}end
local function segmented(parent:Scope__DARKLUA_TYPE_E,o:
SegmentedOptions__DARKLUA_TYPE_aM)local names:{string}={}local icons:{string?}={
}local indices:{[string]:number}={}for i,entry in o.Values do local title=if
type(entry)=='string'then entry else entry.Title local icon=if type(entry)==
'string'then nil else entry.Icon assert(title:find('%S')and not indices[title],
'Segmented requires unique labels')names[i]=title icons[i]=icon indices[title]=i
end local initial=o.Default or names[1]assert(indices[initial],
'Segmented requires a valid selection')local s=UI.row(parent,o.Title,60,o.Icon,o
.Description)local track=UI.frame(s,s.host,'Segmented',UDim2.new())track.
BackgroundTransparency=0 local trackStroke=UI.surface(s,track,Theme.Radius.
Control)local itemWidths:{number}={}local totalIdeal=6 for i,name in names do
local hasIcon=icons[i]~=nil and icons[i]~=''local textW=math.ceil(UI.measure(
name,Theme.Typography.BodySize,Theme.Typography.Heading,Vector2.new(300,28)).X)
local w=math.max(48,textW+(if hasIcon then 38 else 22))itemWidths[i]=w
totalIdeal+=w end UI.trailing(s,track,function(maxW:number,narrow:boolean)return
if narrow then maxW else math.min(totalIdeal,maxW)end)local thumb=UI.frame(s,
track,'ActiveSegment',UDim2.new(1/#names,-6,1,-6))thumb.Position=UDim2.
fromOffset(3,3)thumb.BackgroundTransparency=0 thumb.ZIndex=1 local thumbStroke=
UI.surface(s,thumb,Theme.Radius.Control-1)local pill=UI.frame(s,thumb,
'SegmentIndicator',UDim2.fromOffset(16,3))pill.AnchorPoint=Vector2.new(0.5,1)
pill.Position=UDim2.fromScale(0.5,1)pill.BackgroundTransparency=0 UI.round(s,
pill,'Pill')local read,write=Flux.signal(initial)local slide,cancel=UI.tween(s,
thumb)local function placeThumb(snap:boolean)local i=indices[read()]local w=if
track.AbsoluteSize.X>0 then track.AbsoluteSize.X/s.ctx.scale()else totalIdeal
local slot=(w-6)/#names local goalPos=UDim2.fromOffset(3+math.round((i-1)*slot),
3)local goalSize=UDim2.new(0,math.max(1,math.round(slot)),1,-6)if snap then
cancel()thumb.Position=goalPos thumb.Size=goalSize else slide({Position=goalPos,
Size=goalSize},Theme.Motion.Control)end end local function set(v:string)if s.
owner:IsDestroyed()or not indices[v]or read()==v then return end write(v)
placeThumb(false)if o.Callback then o.Callback(v)end end UI.paint(s,function(p)
track.BackgroundColor3=p.ControlAlt trackStroke.Color=p.StrokeDefault thumb.
BackgroundColor3=p.ControlFillDefault thumbStroke.Color=p.StrokeDefault pill.
BackgroundColor3=p.AccentFillDefault end)for i,name in names do local btn=UI.
ghostButton(s,track,'Seg_'..name,UDim2.new(1/#names,-6,1,-6))btn.Position=UDim2.
new((i-1)/#names,3,0,3)btn.ZIndex=2 local icon=icons[i]local hasIcon=icon~=nil
and icon~=''local lbl=UI.label(s,btn,name,false)lbl.TextSize=Theme.Typography.
BodySize lbl.TextXAlignment=Enum.TextXAlignment.Center local textW=math.ceil(UI.
measure(name,Theme.Typography.BodySize,Theme.Typography.Heading,Vector2.new(300,
28)).X)local glyph:GuiObject?=nil if hasIcon then glyph=UI.icon(s,btn,icon,0,6,
function(p)return if read()==name then p.TextPrimary else p.TextSecondary end,16
)local groupW=16+5+textW if glyph then glyph.AnchorPoint=Vector2.new(0.5,0.5)
glyph.Position=UDim2.new(0.5,-math.round((groupW-16)/2),0.5,0)end lbl.
AnchorPoint=Vector2.new(0.5,0.5)lbl.Position=UDim2.new(0.5,math.round((groupW-
textW)/2),0.5,0)lbl.Size=UDim2.fromOffset(textW+2,20)else lbl.Size=UDim2.
fromScale(1,1)end Flux.effect(s.owner,function()local active=read()==name local
p=UI.palette(s)lbl.TextColor3=if active then p.TextPrimary else p.TextSecondary
end)s.owner:Give(btn.Activated:Connect(function()set(name)end))end s.owner:Give(
track:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()placeThumb(true
)end))placeThumb(true)return{GetValue=function(_:unknown)return read()end,
SetValue=function(_,v:string)set(v)end,Destroy=function(_:unknown)s.owner:
Destroy()end}end return table.freeze({pipsPager=pipsPager,segmented=segmented})
end function __DARKLUA_BUNDLE_MODULES.D():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.D if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.D=v end return v.c end end do local function
__modImpl()local input=game:GetService('UserInputService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local THUMB_INSET=9 local function thumbX(ratio:
number):UDim return UDim.new(ratio,THUMB_INSET*(1-2*ratio))end local function
new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aN)assert(o.Max>o.Min,
'RangeSlider Max must exceed Min')local min,max=o.Min,o.Max local digits=math.
clamp(math.floor(o.Rounding or 0),0,6)local scaleFactor=10^digits local function
normalize(n:number):number if n~=n then return min end local rounded=math.clamp(
math.round(math.clamp(n,min,max)*scaleFactor)/scaleFactor,min,max)return if
rounded==0 then 0 else rounded end local initLow=normalize(o.DefaultLow or min)
local initHigh=math.max(initLow,normalize(o.DefaultHigh or max))local lowSig,
setLow=Flux.signal(initLow)local highSig,setHigh=Flux.signal(initHigh)local s=UI
.row(parent,o.Title,60,o.Icon,o.Description)local host=UI.frame(s,s.host,
'RangeSlider',UDim2.new())UI.trailing(s,host)local activeThumb:('low'|'high')?=
nil local function set(lo:number,hi:number,silent:boolean?)if s.owner:
IsDestroyed()then return end local nextLo=normalize(lo)local nextHi=normalize(hi
)if nextLo>nextHi then if activeThumb=='low'then nextLo=nextHi else nextHi=
nextLo end end if nextLo==lowSig()and nextHi==highSig()then return end setLow(
nextLo)setHigh(nextHi)if not silent and o.Callback then o.Callback(nextLo,nextHi
)end end local display=UI.frame(s,host,'RangeValue',UDim2.new())local lowBox=UI.
sliderNumber(s,display,'RangeLow',digits,lowSig,function(n)set(math.min(n,
highSig()),highSig())end)local highBox=UI.sliderNumber(s,display,'RangeHigh',
digits,highSig,function(n)set(lowSig(),math.max(n,lowSig()))end)lowBox.Size=
UDim2.new(0.5,-6,1,0)highBox.Size=lowBox.Size highBox.Position=UDim2.new(0.5,6,0
,0)local dash=UI.label(s,display,'\u{2013}',true,'RangeSeparator')dash.
TextXAlignment=Enum.TextXAlignment.Center dash.Size=UDim2.new(0,12,1,0)dash.
Position=UDim2.new(0.5,-6,0,0)local formatPair='%.'..digits..'f \u{2013} %.'..
digits..'f'local function pairWidth(value:number)local text=string.format(
formatPair,value,value)return UI.measure(text,Theme.Typography.CaptionSize,Theme
.Typography.Body,Vector2.new(10000,34)).X end local valueWidth=math.max(76,math.
ceil(math.max(pairWidth(min),pairWidth(max)))+20)local hit=UI.frame(s,host,
'RangeDrag',UDim2.new())local function layoutRange()if host.Size.X.Offset<
valueWidth+76 then display.Size=UDim2.new(1,0,0,20)display.Position=UDim2.
fromOffset(0,-4)hit.Size=UDim2.new(1,0,0,22)hit.Position=UDim2.fromOffset(0,14)
else display.Size=UDim2.fromOffset(valueWidth,30)display.Position=UDim2.new(1,-
valueWidth,0,2)hit.Size=UDim2.new(1,-(valueWidth+4),0,32)hit.Position=UDim2.
fromOffset(0,1)end end layoutRange()s.owner:Give(host:GetPropertyChangedSignal(
'Size'):Connect(layoutRange))hit.Active=true local bar=UI.frame(s,hit,
'RangeTrack',UDim2.new(1,-4,0,4))bar.AnchorPoint=Vector2.new(0,0.5)bar.Position=
UDim2.new(0,2,0.5,0)bar.BackgroundTransparency=0 UI.round(s,bar,'Pill')local
fill=UI.frame(s,bar,'RangeFill',UDim2.fromScale(0,1))fill.BackgroundTransparency
=0 UI.round(s,fill,'Pill')local function makeThumb(name:string)local thumb=UI.
frame(s,bar,name,UDim2.fromOffset(22,22))thumb.AnchorPoint=Vector2.new(0.5,0.5)
thumb.ZIndex=2 UI.thumbShadow(s,thumb)local stroke=UI.surface(s,thumb,'Pill')
local dot=UI.frame(s,thumb,'Dot',UDim2.fromOffset(10,10))dot.AnchorPoint=Vector2
.new(0.5,0.5)dot.Position=UDim2.fromScale(0.5,0.5)dot.BackgroundTransparency=0
UI.round(s,dot,'Pill')return thumb,stroke,dot,UI.tween(s,dot)end local lowThumb,
lowStroke,lowDot,lowZoom=makeThumb('LowThumb')local highThumb,highStroke,highDot
,highZoom=makeThumb('HighThumb')local scroll=host:FindFirstAncestorWhichIsA(
'ScrollingFrame')local tip=UI.label(s,bar,'',false,'RangeTip')tip.TextXAlignment
=Enum.TextXAlignment.Center tip.TextSize=Theme.Typography.CaptionSize tip.
AnchorPoint=Vector2.new(0.5,1)tip.ZIndex=5 tip.Visible=false local tipStroke=UI.
surface(s,tip,Theme.Radius.Control)UI.tooltipShadow(s,tip)UI.paint(s,function(p)
bar.BackgroundColor3=p.SliderTrack fill.BackgroundColor3=if p.AccentFillDefault
==p.CardFillDefault then p.SliderTrack else p.AccentFillDefault lowDot.
BackgroundColor3=p.AccentFillDefault highDot.BackgroundColor3=p.
AccentFillDefault lowThumb.BackgroundColor3=p.ControlSolid highThumb.
BackgroundColor3=p.ControlSolid lowStroke.Color=p.StrokeDefault lowStroke.
Transparency=if p.IsDark then 0 else 0.45 highStroke.Color=lowStroke.Color
highStroke.Transparency=lowStroke.Transparency UI.paintFlyout(p,tip,tipStroke)
end)local dragInput:InputObject?=nil local hoverThumb:('low'|'high')?=nil local
function updateTip()local which=activeThumb tip.Visible=which~=nil if not which
then return end local val=if which=='low'then lowSig()else highSig()local thumb=
if which=='low'then lowThumb else highThumb tip.Text=string.format('%.'..digits
..'f',val)local bounds=UI.measure(tip.Text,tip.TextSize,tip.FontFace,Vector2.
new(1000,28))tip.Size=UDim2.fromOffset(math.max(36,math.ceil(bounds.X)+18),28)
local ratio=if max>min then(val-min)/(max-min)else 0 local f=s.ctx.scale()local
below=scroll and thumb.AbsolutePosition.Y-scroll.AbsolutePosition.Y<36*f local
shift=0 if scroll and scroll.AbsoluteSize and scroll.AbsoluteSize.X>0 then local
half=tip.Size.X.Offset*0.5 local center=(thumb.AbsolutePosition.X+thumb.
AbsoluteSize.X*0.5-scroll.AbsolutePosition.X)/f local right=scroll.AbsoluteSize.
X/f if center-half<4 then shift=math.ceil(4-(center-half))elseif center+half>
right-4 then shift=-math.ceil(center+half-(right-4))end end tip.AnchorPoint=
Vector2.new(0.5,if below then 0 else 1)local x=thumbX(ratio)tip.Position=UDim2.
new(x.Scale,x.Offset+shift,if below then 1 else 0,if below then 14 else-14)end
local function updateDots()local ld=if activeThumb=='low'then 8 elseif
hoverThumb=='low'then 14 else 10 local hd=if activeThumb=='high'then 8 elseif
hoverThumb=='high'then 14 else 10 lowZoom({Size=UDim2.fromOffset(ld,ld)},if
activeThumb=='low'then Theme.Motion.Press else Theme.Motion.Control)highZoom({
Size=UDim2.fromOffset(hd,hd)},if activeThumb=='high'then Theme.Motion.Press else
Theme.Motion.Control)lowThumb.ZIndex=if activeThumb=='low'then 3 else 2
highThumb.ZIndex=if activeThumb=='high'then 3 else 2 updateTip()end Flux.effect(
s.owner,function()local lo,hi=lowSig(),highSig()local span=max-min local r1=if
span>0 then(lo-min)/span else 0 local r2=if span>0 then(hi-min)/span else 1
local x1,x2=thumbX(r1),thumbX(r2)fill.Position=UDim2.new(x1,UDim.new())fill.Size
=UDim2.new(x2-x1,UDim.new(1,0))lowThumb.Position=UDim2.new(x1,UDim.new(0.5,0))
highThumb.Position=UDim2.new(x2,UDim.new(0.5,0))updateTip()end)local function
pointerRatio(key:InputObject):number local inset=THUMB_INSET*s.ctx.scale()local
travel=bar.AbsoluteSize.X-inset*2 return if travel>0 then math.clamp((key.
Position.X-bar.AbsolutePosition.X-inset)/travel,0,1)else 0 end local function
move(key:InputObject)if bar.AbsoluteSize.X<=0 or not activeThumb then return end
local value=min+(max-min)*pointerRatio(key)if activeThumb=='low'then set(math.
min(value,highSig()),highSig())else set(lowSig(),math.max(value,lowSig()))end
end s.owner:Give(lowThumb.MouseEnter:Connect(function()hoverThumb='low'
updateDots()end))s.owner:Give(highThumb.MouseEnter:Connect(function()hoverThumb=
'high'updateDots()end))s.owner:Give(hit.MouseLeave:Connect(function()hoverThumb=
nil updateDots()end))s.owner:Give(hit.InputBegan:Connect(function(key)if not
dragInput and(key.UserInputType==Enum.UserInputType.Touch or key.UserInputType==
Enum.UserInputType.MouseButton1)then local val=min+(max-min)*pointerRatio(key)
local distLow=math.abs(val-lowSig())local distHigh=math.abs(val-highSig())
activeThumb=if distLow<distHigh then'low'elseif distHigh<distLow then'high'
elseif val<lowSig()then'low'else'high'dragInput=key move(key)updateDots()end end
))s.owner:Give(input.InputChanged:Connect(function(key)local d=dragInput if d
and(key==d or(d.UserInputType==Enum.UserInputType.MouseButton1 and key.
UserInputType==Enum.UserInputType.MouseMovement))then move(key)end end))s.owner:
Give(input.InputEnded:Connect(function(key)local d=dragInput if d and(key==d or(
d.UserInputType==Enum.UserInputType.MouseButton1 and key.UserInputType==Enum.
UserInputType.MouseButton1))then dragInput=nil activeThumb=nil updateDots()end
end))s.owner:Give(input.WindowFocusReleased:Connect(function()dragInput=nil
activeThumb=nil updateDots()end))UI.onDisabled(s,function()dragInput,activeThumb
,hoverThumb=nil,nil,nil updateDots()end)return{GetValue=function(_:unknown):(
number,number)return lowSig(),highSig()end,SetValue=function(_,lo:number,hi:
number)set(lo,hi)end,Destroy=function(_:unknown)s.owner:Destroy()end}end return
table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.E():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.E if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.E=v end return v.c end end do local
function __modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local Virtual=
__DARKLUA_BUNDLE_MODULES.m()local gui=game:GetService('GuiService')local input=
game:GetService('UserInputService')local function new(s:Scope__DARKLUA_TYPE_E,
top:number,height:number,pitch:number,entry:(number)->(Entry__DARKLUA_TYPE_aO,
number,boolean,boolean),selected:(string)->boolean,activate:(number)->(),expand:
((number,boolean?)->())?,hooks:Hooks__DARKLUA_TYPE_aP?)local tree=expand~=nil
local window=Virtual.new(s,s.host,height,pitch,function(sub,frame)local row,
select=UI.ghostButton(sub,frame,'Entry',UDim2.new(1,0,1,-4))local selection=UI.
rowSelection(sub,row,select)local label=UI.label(sub,row,'',false)local desc=UI.
label(sub,row,'',true)local detail=UI.label(sub,row,'',true)detail.
TextXAlignment=Enum.TextXAlignment.Right detail.Position=UDim2.new(1,-90,0,0)
detail.Size=UDim2.new(0,78,1,0)local toggle=UI.ghostButton(sub,row,'Expand',
UDim2.fromOffset(24,24))toggle.ZIndex=2 local arrow=UI.glyph(sub,toggle,
'chevronRight',6,6,function(p)return p.TextSecondary end,12)local turn=UI.tween(
sub,arrow)local id,index='',0 local iconOwner=UI.child(sub)local previous:string
?=nil local icon:GuiObject?=nil local function paint(snap:boolean)local active=
selected(id)selection(active,false,snap)end Flux.effect(sub.owner,function()
paint(false)end)sub.owner:Give(row.Activated:Connect(function(event)if hooks and
hooks.suppressed(event)then return end activate(index)end))local drag=hooks if
drag then sub.owner:Give(row.InputBegan:Connect(function(event)drag.press(event,
row,id)end))sub.owner:Give(function()drag.bound(row,nil)end)end sub.owner:Give(
toggle.Activated:Connect(function()if expand then expand(index,nil)end end))
local change=expand if change then sub.owner:Give(input.InputBegan:Connect(
function(e)if(gui.SelectedObject~=row and gui.SelectedObject~=toggle)or s.ctx.
popup or not s.ctx.canUseShortcuts()or input:GetFocusedTextBox()then return end
local key=e.KeyCode if key==Enum.KeyCode.Right or key==Enum.KeyCode.DPadRight
then change(index,true)elseif key==Enum.KeyCode.Left or key==Enum.KeyCode.
DPadLeft then change(index,false)end end))end return function(i:number)local
item,depth,branch,open=entry(i)local key=item.Id or item.Title local same=id==
key id,index=key,i row.Name=(if tree then'Tree_'else'Item_')..id if hooks then
hooks.bound(row,id)end row.Visible=true toggle.Name='Toggle_'..id toggle.Visible
=branch local rowH=pitch-4 local x=8+depth*16 toggle.Position=UDim2.fromOffset(x
,(rowH-24)/2)turn({Rotation=if open then 90 else 0},if same then Theme.Motion.
Control else 0)if tree then x+=24 end if previous~=item.Icon then iconOwner.
owner:Destroy()iconOwner=UI.child(sub)previous=item.Icon icon=UI.icon(iconOwner,
row,previous,x,(rowH-16)/2,nil,16)end if icon then icon.Position=UDim2.
fromOffset(x,(rowH-16)/2)x+=28 end label.Text=item.Title desc.Text=item.
Description or''detail.Text=item.Detail or''local reserve=if detail.Text==''then
12 else 96 label.Position=UDim2.fromOffset(x,if desc.Text==''then(rowH-20)/2
else 6)label.Size=UDim2.new(1,-x-reserve,0,20)desc.Position=UDim2.fromOffset(x,
26)desc.Size=UDim2.new(1,-x-reserve,0,18)paint(true)end end)window.view.Position
=UDim2.fromOffset(8,top)return function(n:number)local h=math.min(height,math.
max(pitch,n*pitch))s.host.Size=UDim2.new(1,0,0,h+top+6)window.view.Size=UDim2.
new(1,-16,0,h)window.refresh(n)end,window end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.F():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.F if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.F=v end return v.c end end do local function
__modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local
Collection=__DARKLUA_BUNDLE_MODULES.F()local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aR)local s=UI.row(parent,o.Title
or'TreeView',0)if o.Title then local title=UI.label(s,s.host,o.Title,false)title
.Position=UDim2.fromOffset(16,6)title.FontFace=Theme.Typography.SemiBoldFace end
local roots=table.clone(o.Nodes)local open:{[Node__DARKLUA_TYPE_aQ]:boolean}={}
local cache:{[Node__DARKLUA_TYPE_aQ]:{Node__DARKLUA_TYPE_aQ}}={}local known:{[
string]:Node__DARKLUA_TYPE_aQ}={}local flat:{Node__DARKLUA_TYPE_aQ}={}local
levels:{number}={}local selected,set=Flux.signal(if o.Default then{o.Default}
else{}::{string})local function key(n:Node__DARKLUA_TYPE_aQ):string return n.Id
or n.Title end local function branch(n:Node__DARKLUA_TYPE_aQ):boolean return n.
HasChildren==true or n.LoadChildren~=nil or(n.Children~=nil and#n.Children>0)end
local function visit(nodes:{Node__DARKLUA_TYPE_aQ},depth:number,visible:boolean)
for _,n in nodes do known[key(n)]=n if open[n]==nil then open[n]=n.Expanded==
true end if visible then table.insert(flat,n)table.insert(levels,depth)end local
show=visible and open[n]local load=n.LoadChildren or o.LoadChildren if show and
branch(n)and not n.Children and not cache[n]and load then cache[n]=load(n)end
local children=n.Children or cache[n]if children then visit(children,depth+1,
show)end end end local rebuild:()->()local function expand(i:number,state:
boolean?)local node=flat[i]if not node or not branch(node)then return end open[
node]=if state==nil then not open[node]else state rebuild()end local function
pick(i:number)local node=flat[i]local id=key(node)local values=table.clone(
selected())local found=table.find(values,id)if o.Multi then if found then table.
remove(values,found)else table.insert(values,id)end elseif found then expand(i,
nil)return else values={id}end set(values)if o.Callback then o.Callback(id,node)
end if o.SelectionChanged then o.SelectionChanged(table.clone(values))end end
local refresh=Collection.new(s,if o.Title then 34 else 6,math.max(32,o.Height or
340),32,function(i)local n=flat[i]return{Title=n.Title,Id=n.Id,Icon=n.Icon},
levels[i],branch(n),open[n]end,function(id)return table.find(selected(),id)~=nil
end,pick,expand)rebuild=function()table.clear(flat)table.clear(levels)visit(
roots,0,true)refresh(#flat)end rebuild()return{GetSelected=function(_:unknown):
string?return selected()[1]end,GetSelectedIds=function(_:unknown):{string}return
table.clone(selected())end,SetSelected=function(_:unknown,id:string?)if not s.
owner:IsDestroyed()and(not id or known[id])then set(if id then{id}else{})end end
,SetExpanded=function(_:unknown,id:string,state:boolean)if not s.owner:
IsDestroyed()and known[id]then open[known[id] ]=state rebuild()end end,SetNodes=
function(_:unknown,nodes:{Node__DARKLUA_TYPE_aQ})if s.owner:IsDestroyed()then
return end roots=table.clone(nodes)table.clear(open)table.clear(cache)table.
clear(known)rebuild()end,Destroy=function(_:unknown)s.owner:Destroy()end}end
return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.G():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.G if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.G=v end return v.c end end do local
function __modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local function
trim(s:string):string return(s:gsub('^%s+',''):gsub('%s+$',''))end local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aT)local s=UI.
row(parent,o.Title,0)s.host.AutomaticSize=Enum.AutomaticSize.Y local body=UI.
frame(s,s.host,'TagBox',UDim2.new(1,0,0,0))body.AutomaticSize=Enum.AutomaticSize
.Y UI.list(s,body,8)Flux.create(s.owner,'UIPadding',body,function(p:UIPadding)p.
PaddingLeft=UDim.new(0,16)p.PaddingRight=UDim.new(0,16)p.PaddingTop=UDim.new(0,
12)p.PaddingBottom=UDim.new(0,12)end)local header=UI.label(s,body,o.Title,false)
header.FontFace=Theme.Typography.SemiBoldFace header.LayoutOrder=0 if o.
Description and o.Description~=''then local desc=UI.label(s,body,o.Description,
true)desc.LayoutOrder=1 UI.wrap(desc)end local chipHost=UI.frame(s,body,'Tags',
UDim2.new(1,0,0,0))chipHost.AutomaticSize=Enum.AutomaticSize.Y chipHost.
LayoutOrder=2 Flux.create(s.owner,'UIListLayout',chipHost,function(l:
UIListLayout)l.FillDirection=Enum.FillDirection.Horizontal l.SortOrder=Enum.
SortOrder.LayoutOrder l.Wraps=true l.Padding=UDim.new(0,6)end)local inputRow=UI.
frame(s,body,'TagInputRow',UDim2.new(1,0,0,UI.controlHeight()))inputRow.
LayoutOrder=3 local box,shell=UI.field(s,inputRow,o.Placeholder or'Add a tag...'
)shell.Size=UDim2.new(1,-76,1,0)local addBtn=UI.button(s,inputRow,'Add',false,8,
8)addBtn.Size=UDim2.new(0,68,1,0)addBtn.Position=UDim2.new(1,-68,0,0)local tags:
{string}={}local chipOwner=s.owner:Fork()local rebuild:()->()local function emit
()if o.Callback then o.Callback(table.clone(tags))end end local function addTag(
raw:string)if s.owner:IsDestroyed()then return end local cleaned=trim(raw)if
cleaned==''or table.find(tags,cleaned)then return end if o.MaxTags and#tags>=o.
MaxTags then return end table.insert(tags,cleaned)rebuild()emit()end local
function removeTag(tag:string)if s.owner:IsDestroyed()then return end local idx=
table.find(tags,tag)if not idx then return end table.remove(tags,idx)rebuild()
emit()end rebuild=function()chipOwner:Destroy()chipOwner=s.owner:Fork()chipHost.
Visible=#tags>0 local sub:Scope__DARKLUA_TYPE_E={owner=chipOwner,ctx=s.ctx,host=
chipHost}for i,tag in tags do local textW=math.ceil(UI.measure(tag,Theme.
Typography.CaptionSize,Theme.Typography.Body,Vector2.new(260,26)).X)+6 local
slot=UI.frame(sub,chipHost,'Slot_'..tag,UDim2.fromOffset(textW+34,32))slot.
LayoutOrder=i local chip=UI.frame(sub,slot,'Tag_'..tag,UDim2.fromOffset(textW+34
,26))chip.Position=UDim2.fromOffset(0,3)chip.BackgroundTransparency=0 local
stroke=UI.surface(sub,chip,'Pill')local lbl=UI.label(sub,chip,tag,false)lbl.
TextSize=Theme.Typography.CaptionSize lbl.Position=UDim2.fromOffset(10,0)lbl.
Size=UDim2.fromOffset(textW+2,26)local removeBtn=UI.ghostButton(sub,chip,
'Remove_'..tag,UDim2.fromOffset(20,20))removeBtn.AnchorPoint=Vector2.new(1,0.5)
removeBtn.Position=UDim2.new(1,-3,0.5,0)UI.round(sub,removeBtn,'Pill')UI.glyph(
sub,removeBtn,'close',4,4,function(p)return p.TextSecondary end,12)UI.tooltip(
sub,removeBtn,'Remove '..tag)UI.paint(sub,function(p)chip.BackgroundColor3=p.
ControlFillDefault stroke.Color=p.StrokeDefault end)chipOwner:Give(removeBtn.
Activated:Connect(function()removeTag(tag)end))end end if o.Default then for _,
item in o.Default do local cleaned=trim(item)if cleaned~=''and not table.find(
tags,cleaned)then if not o.MaxTags or#tags<o.MaxTags then table.insert(tags,
cleaned)end end end end rebuild()local function submit()local text=box.Text if
trim(text)~=''then addTag(text)box.Text=''end end s.owner:Give(addBtn.Activated:
Connect(submit))s.owner:Give(box.FocusLost:Connect(function(enterPressed:boolean
)if enterPressed then submit()end end))return{GetValue=function(_:unknown):{
string}return table.clone(tags)end,SetValue=function(_,nextTags:{string})if s.
owner:IsDestroyed()then return end table.clear(tags)for _,item in nextTags do
local cleaned=trim(item)if cleaned~=''and not table.find(tags,cleaned)then local
limit=o.MaxTags if not limit or#tags<limit then table.insert(tags,cleaned)end
end end rebuild()emit()end,Destroy=function(_:unknown)s.owner:Destroy()end}end
return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.H():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.H if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.H=v end return v.c end end do local
function __modImpl()local Collection=__DARKLUA_BUNDLE_MODULES.F()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Reorder=__DARKLUA_BUNDLE_MODULES.n()local
input=game:GetService('UserInputService')local gui=game:GetService('GuiService')
local function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aV)local
hasTitle=o.Title~=nil and o.Title~=''local s=UI.row(parent,o.Title or'ListView',
0)local virtual=o.Height~=nil or#o.Items>64 local bounded=o.Height~=nil and o.
Height>0 s.host.AutomaticSize=if bounded then Enum.AutomaticSize.None else Enum.
AutomaticSize.Y if bounded then s.host.Size=UDim2.new(1,0,0,(o.Height::number)+(
if hasTitle then 34 else 12))end if hasTitle then local heading=UI.label(s,s.
host,o.Title::string,false)heading.FontFace=Theme.Typography.SemiBoldFace
heading.Position=UDim2.fromOffset(16,10)heading.Size=UDim2.new(1,-32,0,20)end
local topPad=if hasTitle then 34 else 6 local container:GuiObject if virtual
then container=s.host s.host.AutomaticSize=Enum.AutomaticSize.None else local
frame=UI.frame(s,s.host,'ListView',UDim2.new(1,-16,0,0))frame.Position=UDim2.
fromOffset(8,topPad)frame.AutomaticSize=Enum.AutomaticSize.Y UI.list(s,frame,4)
Flux.create(s.owner,'UIPadding',frame,function(p:UIPadding)p.PaddingBottom=UDim.
new(0,6)end)container=frame end local items=table.clone(o.Items)local validIds:{
[string]:boolean}={}local selectedSig,setSelected=Flux.signal({}::{string})local
itemOwner=s.owner:Fork()local rebuild:()->()local function applySelection(raw:
string|{string}|nil,silent:boolean?)local nextList:{string}={}if raw~=nil then
local list=if type(raw)=='string'then{raw}else raw for _,id in list do if
validIds[id]and not table.find(nextList,id)then table.insert(nextList,id)if not
o.Multi then break end end end end local cur=selectedSig()local same=#cur==#
nextList if same then for i,v in nextList do if cur[i]~=v then same=false break
end end end if same then return end setSelected(nextList)if not silent and o.
Callback then if o.Multi then o.Callback(table.clone(nextList))else o.Callback(
nextList[1])end end end local refresh:((number)->())?=nil local reorder=if o.
CanReorder then Reorder.new(s)else nil local window:any=nil local pitch=44 local
idOfRow:{[GuiObject]:string}={}local rowById:{[string]:TextButton}={}local
function idOf(item:Item__DARKLUA_TYPE_aU):string return item.Id or item.Title
end local function indexOf(id:string):number?for i,item in items do if idOf(item
)==id then return i end end return nil end local function order():{string}local
ids:{string}={}for i,item in items do ids[i]=idOf(item)end return ids end local
function move(id:string,to:number)local from=indexOf(id)if not from or s.owner:
IsDestroyed()then return end to=math.clamp(to,1,#items)if to==from then return
end table.insert(items,to,table.remove(items,from)::Item__DARKLUA_TYPE_aU)if
refresh then refresh(#items)else for i,item in items do local row=rowById[idOf(
item)]if row then row.LayoutOrder=i end end end if o.Reordered then o.Reordered(
order(),id)end end local function dragRow(id:string,row:TextButton,start:Vector2
):Drag__DARKLUA_TYPE_X?local from=indexOf(id)if not from then return nil end
local grab=start-row.AbsolutePosition local ghost=Reorder.preview(s,items[from].
Title,row.AbsoluteSize/s.ctx.scale())local view:ScrollingFrame?=if window then
window.view else nil local gap=from return{Scroll=view or Reorder.scroller(s,s.
host),Move=function(at:Vector2)local factor=s.ctx.scale()ghost.follow(at-grab)if
view then local top,height=view.AbsolutePosition.Y,view.AbsoluteSize.Y local
offset=view.CanvasPosition.Y gap=math.clamp(math.floor((at.Y-top+offset)/(pitch*
factor)+0.5),0,#items)local y=math.clamp(top+gap*pitch*factor-offset,top,top+
height)ghost.mark(Vector2.new(view.AbsolutePosition.X,y-factor),Vector2.new(view
.AbsoluteSize.X/factor,2))return end gap=0 for i,item in items do local other=
rowById[idOf(item)]if other and at.Y>other.AbsolutePosition.Y+other.AbsoluteSize
.Y/2 then gap=i end end local beside=rowById[idOf(items[math.max(gap,1)])]if
beside then local y=beside.AbsolutePosition.Y+(if gap==0 then 0 else beside.
AbsoluteSize.Y)ghost.mark(Vector2.new(beside.AbsolutePosition.X,y),Vector2.new(
beside.AbsoluteSize.X/factor,2))end end,Finish=function(apply:boolean)ghost.
destroy()if apply then move(id,if gap>=from then gap else gap+1)end end}end
local function press(event:InputObject,row:TextButton,id:string)if reorder then
reorder.press(event,row,function(start)return dragRow(id,row,start)end)end end
local function suppressed(event:InputObject?):boolean return reorder~=nil and
reorder.suppressed(event)end local function mount()itemOwner:Destroy()if
container~=s.host then container.Visible=false end s.host.AutomaticSize=Enum.
AutomaticSize.None local empty=UI.label(s,s.host,o.EmptyText or'No items',true)
empty.Position=UDim2.fromOffset(12,topPad)pitch=44 for _,item in items do if
item.Description then pitch=56 break end end local update,list=Collection.new(s,
topPad,math.max(pitch,o.Height or 320),pitch,function(i)return items[i],0,false,
false end,function(id)return table.find(selectedSig(),id)~=nil end,function(i)
local id=items[i].Id or items[i].Title if not o.Multi then applySelection(id)
return end local values=table.clone(selectedSig())local index=table.find(values,
id)if index then table.remove(values,index)else table.insert(values,id)end
applySelection(values)end,nil,if reorder then{press=press,suppressed=suppressed,
bound=function(row:TextButton,id:string?)idOfRow[row]=id::any end}else nil)
window=list refresh=function(n)empty.Visible=n==0 update(n)end end rebuild=
function()if reorder then reorder.cancel()end if not refresh and(virtual or#
items>64)then mount()end if refresh then table.clear(validIds)for _,item in
items do validIds[item.Id or item.Title]=true end refresh(#items)return end
itemOwner:Destroy()itemOwner=s.owner:Fork()table.clear(validIds)table.clear(
rowById)table.clear(idOfRow)local sub:Scope__DARKLUA_TYPE_E={owner=itemOwner,ctx
=s.ctx,host=container}if#items==0 then local empty=UI.label(sub,container,o.
EmptyText or'No items',true)empty.TextXAlignment=Enum.TextXAlignment.Center
empty.Size=UDim2.new(1,0,0,40)return end for i,item in items do local id=item.Id
or item.Title validIds[id]=true local hasDesc=item.Description~=nil and item.
Description~=''local rowH=if hasDesc then 52 else 40 local row,select=UI.
ghostButton(sub,container,'Item_'..id,UDim2.new(1,0,0,rowH))row.LayoutOrder=i
rowById[id]=row idOfRow[row]=id if reorder then itemOwner:Give(row.InputBegan:
Connect(function(event)press(event,row,id)end))end local hover,down=UI.pointer(
sub,row)local function chosen():boolean return table.find(selectedSig(),id)~=nil
end local mark:((boolean,boolean,boolean)->())?=nil if o.Multi then local check=
UI.checkBox(sub,row,'CheckMark',3,chosen,hover,down)check.AnchorPoint=Vector2.
new(0,0.5)check.Position=UDim2.new(0,10,0.5,0)else mark=UI.rowSelection(sub,row,
select)end local x=if o.Multi then 42 else 12 local icon=UI.icon(sub,row,item.
Icon,x,math.round((rowH-16)/2),nil,16)if icon then x+=28 end local hasDetail=
item.Detail~=nil and item.Detail~=''local rightReserve=if hasDetail then 92 else
12 local titleLbl=UI.label(sub,row,item.Title,false)titleLbl.Position=UDim2.
fromOffset(x,if hasDesc then 7 else math.round((rowH-20)/2))titleLbl.Size=UDim2.
new(1,-x-rightReserve,0,20)local descLbl:TextLabel?=nil if hasDesc then local dl
=UI.label(sub,row,item.Description::string,true)dl.Position=UDim2.fromOffset(x,
26)dl.Size=UDim2.new(1,-x-rightReserve,0,18)descLbl=dl end local detailLbl:
TextLabel?=nil if hasDetail then local dt=UI.label(sub,row,item.Detail::string,
true)dt.TextXAlignment=Enum.TextXAlignment.Right dt.AnchorPoint=Vector2.new(1,
0.5)dt.Position=UDim2.new(1,-12,0.5,0)dt.Size=UDim2.fromOffset(76,20)detailLbl=
dt end local function layoutRow()local rawW=if row.AbsoluteSize then row.
AbsoluteSize.X/s.ctx.scale()else 0 local showDetail=hasDetail and(rawW<=0 or
rawW>=220)local reserve=if showDetail then 92 else 12 titleLbl.Size=UDim2.new(1,
-x-reserve,0,20)if descLbl then descLbl.Size=UDim2.new(1,-x-reserve,0,18)end if
detailLbl then detailLbl.Visible=showDetail end end layoutRow()itemOwner:Give(
row:GetPropertyChangedSignal('AbsoluteSize'):Connect(layoutRow))local first=true
UI.paint(sub,function(p)titleLbl.TextColor3=if down()then p.TextSecondary else p
.TextPrimary if mark then mark(chosen(),false,first)else select(chosen(),first)
end first=false end)itemOwner:Give(row.Activated:Connect(function(event)if
suppressed(event)then return end if o.Multi then local nextList=table.clone(
selectedSig())local idx=table.find(nextList,id)if idx then table.remove(nextList
,idx)else table.insert(nextList,id)end applySelection(nextList)else
applySelection(id)end end))end end rebuild()if o.Default~=nil then
applySelection(o.Default,true)end if reorder then local function held(a:Enum.
KeyCode,b:Enum.KeyCode):boolean return input:IsKeyDown(a)or input:IsKeyDown(b)
end local grabbed:string?=nil s.owner:Give(input.InputBegan:Connect(function(
event)local key=event.KeyCode local selected=gui.SelectedObject local focused=if
selected then idOfRow[selected]else nil if key==Enum.KeyCode.LeftAlt or key==
Enum.KeyCode.RightAlt or key==Enum.KeyCode.LeftShift or key==Enum.KeyCode.
RightShift then grabbed=focused return end local step=if key==Enum.KeyCode.Up
then-1 elseif key==Enum.KeyCode.Down then 1 else 0 local id=grabbed or focused
if step==0 or not id or s.ctx.popup or not s.ctx.canUseShortcuts()or input:
GetFocusedTextBox()or not held(Enum.KeyCode.LeftAlt,Enum.KeyCode.RightAlt)or not
held(Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift)then return end local from=
indexOf(id)if not from then return end move(id,from+step)if window then window.
scroll(indexOf(id))end local function keep()for row,shown in idOfRow do if shown
==id and not s.owner:IsDestroyed()then gui.SelectedObject=row return end end end
keep()task.defer(keep)end))end return{GetOrder=function(_:unknown)return order()
end,GetSelected=function(_:unknown):any return if o.Multi then table.clone(
selectedSig())else selectedSig()[1]end,SetSelected=function(_,v:string|{string}|
nil)if not s.owner:IsDestroyed()then applySelection(v)end end,SetItems=function(
_,nextItems:{Item__DARKLUA_TYPE_aU})if s.owner:IsDestroyed()then return end
items=table.clone(nextItems)rebuild()applySelection(selectedSig(),true)end,
Destroy=function(_:unknown)s.owner:Destroy()end}end return table.freeze({new=new
})end function __DARKLUA_BUNDLE_MODULES.I():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.I if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.I=v end return v.c end end do local function
__modImpl()local Virtual=__DARKLUA_BUNDLE_MODULES.m()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local textService=game:GetService('TextService')
local LEVELS:{Level__DARKLUA_TYPE_aW}={'Error','Warning','Info'}local NAMES:{[
Level__DARKLUA_TYPE_aW]:string}={Error='Errors',Warning='Warnings',Info=
'Messages'}local ICONS:{[Level__DARKLUA_TYPE_aW]:string}={Error='errorCircle',
Warning='warning',Info='info'}local BAR=44 local INSET=4 local LINE=28 local
TEXT_SIZE=14 local TEXT_LEFT=34 local function levelColor(level:
Level__DARKLUA_TYPE_aW):(typeof(Theme.Dark))->Color3 return function(p)return UI
.toneColor(p,level)end end local function note(entry:Entry__DARKLUA_TYPE_aX):
string local count,time=entry.Count or 1,entry.Time or''return if count>1 then`\195\151{
count}  {time}`else time end local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_aY):Handle__DARKLUA_TYPE_aZ local hasTitle=o.Title~=nil
and o.Title~=''local s=UI.row(parent,o.Title or'LogView',0)local top=if hasTitle
then 34 else 4 local height=math.max(80,o.Height or 280)s.host.Size=UDim2.new(1,
0,0,top+BAR+height+12)if hasTitle then local title=UI.label(s,s.host,o.Title::
string,false)title.FontFace=Theme.Typography.SemiBoldFace title.Position=UDim2.
fromOffset(16,10)title.Size=UDim2.new(1,-32,0,20)end local items:{
Entry__DARKLUA_TYPE_aX}=if o.Items then table.clone(o.Items)else{}local shown:{
Entry__DARKLUA_TYPE_aX}={}local waiting:{Entry__DARKLUA_TYPE_aX}?=nil local
visible:{[Level__DARKLUA_TYPE_aW]:boolean}={Error=true,Warning=true,Info=true}
local paused=false local render:(newest:boolean?)->()local bar=UI.frame(s,s.host
,'LogCommands',UDim2.new(1,-32,0,36))bar.Position=UDim2.fromOffset(16,top+4)
local right=0 local function command(title:string,icon:string,run:()->()):
CommandButton__DARKLUA_TYPE_H local part=UI.commandButton(s,bar,'Log'..title,
title,icon,true,{})part.button.AnchorPoint=Vector2.new(1,0)part.button.Position=
UDim2.new(1,-right,0,0)right+=part.width+4 s.owner:Give(part.button.Activated:
Connect(function()run()end))return part end local clear:
CommandButton__DARKLUA_TYPE_H?=nil local copy:CommandButton__DARKLUA_TYPE_H?=nil
if o.Cleared then local cleared=o.Cleared clear=command('Clear','delete',
function()items,waiting={},nil render(true)cleared()end)end if o.Copy then local
copied=o.Copy copy=command('Copy','copy',function()copied(table.clone(shown))end
)end local pause:CommandButton__DARKLUA_TYPE_H local function setPaused(on:
boolean)if paused==on then return end paused=on pause.setChecked(on)if not on
and waiting then items,waiting=waiting,nil render()end end pause=command('Pause'
,'pause',function()setPaused(not paused)end)local filters:{[
Level__DARKLUA_TYPE_aW]:Filter__DARKLUA_TYPE_a_}={}for _,level in LEVELS do
local on,setOn=Flux.signal(true)local button,select=UI.ghostButton(s,bar,'Show'
..NAMES[level],UDim2.fromOffset(60,36))local color=levelColor(level)UI.icon(s,
button,ICONS[level],8,10,function(p)return if on()then color(p)else p.
TextTertiary end,16)local label=UI.label(s,button,'',false)label.TextSize=Theme.
Typography.CaptionSize label.Position=UDim2.fromOffset(30,0)label.Size=UDim2.
new(1,-30,1,0)UI.paint(s,function(p)label.TextColor3=if on()then p.TextPrimary
else p.TextSecondary end)UI.tooltip(s,button,function():string return`{if
visible[level]then'Hide'else'Show'} {string.lower(NAMES[level])}`end)filters[
level]={button=button,label=label,select=select,dim=setOn}select(true,true)end
local counts:{[Level__DARKLUA_TYPE_aW]:number}={Error=0,Warning=0,Info=0}local
function layoutFilters()local room=bar.AbsoluteSize.X/s.ctx.scale()-right local
widths,total={},0 for _,level in LEVELS do widths[level]=42+UI.textWidth(`{NAMES
[level]} {counts[level]}`,Theme.Typography.CaptionSize)total+=widths[level]+4
end local named=total<=room local x=0 for _,level in LEVELS do local filter=
filters[level]local text=if named then`{NAMES[level]} {counts[level]}`else
tostring(counts[level])local width=if named then widths[level]else 42+UI.
textWidth(text,Theme.Typography.CaptionSize)filter.label.Text=text filter.button
.Size=UDim2.fromOffset(width,36)filter.button.Position=UDim2.fromOffset(x,0)x+=
width+4 end end local function setLevel(level:Level__DARKLUA_TYPE_aW,on:boolean)
if visible[level]==on then return end visible[level]=on filters[level].select(on
)filters[level].dim(on)render(true)end for _,level in LEVELS do s.owner:Give(
filters[level].button.Activated:Connect(function()setLevel(level,not visible[
level])end))end local panel=UI.frame(s,s.host,'LogPanel',UDim2.new(1,-32,0,
height))panel.Position=UDim2.fromOffset(16,top+BAR)panel.BackgroundTransparency=
0 UI.round(s,panel,Theme.Radius.Control)local stroke=UI.hairline(s.owner,panel,s
.ctx.scale)UI.paint(s,function(p)panel.BackgroundColor3=p.LayerFillAlt stroke.
Color=p.CardStroke end)local clip=UI.frame(s,panel,'LogLines',UDim2.new(1,-2*
INSET,1,-2*INSET))clip.Position=UDim2.fromOffset(INSET,INSET)local empty=UI.
label(s,panel,'',true,'LogEmpty')empty.TextXAlignment=Enum.TextXAlignment.Center
empty.Size=UDim2.fromScale(1,1)local function makeLine(sub:Scope__DARKLUA_TYPE_E
,frame:Frame):Bind__DARKLUA_TYPE_W local level,setShownLevel=Flux.signal('Info'
::Level__DARKLUA_TYPE_aW)local plate=UI.frame(sub,frame,'Line',UDim2.new(1,0,1,-
2))UI.round(sub,plate,Theme.Radius.Control)local icons:{[Level__DARKLUA_TYPE_aW]
:GuiObject}={}for _,name in LEVELS do icons[name]=UI.icon(sub,plate,ICONS[name],
10,5,levelColor(name),16)::GuiObject end local text=UI.label(sub,plate,'',false,
'LogText')text.Font=Enum.Font.Code text.TextSize=TEXT_SIZE text.TextWrapped=true
text.TextTruncate=Enum.TextTruncate.None text.TextYAlignment=Enum.TextYAlignment
.Top text.Position=UDim2.fromOffset(TEXT_LEFT,6)local meta=UI.label(sub,plate,''
,true,'LogNote')meta.AnchorPoint=Vector2.new(1,0)meta.Position=UDim2.new(1,-8,0,
3)meta.TextXAlignment=Enum.TextXAlignment.Right UI.paint(sub,function(p)local
now=level()plate.BackgroundTransparency=if now=='Info'then 1 else 0 plate.
BackgroundColor3=if now=='Error'then p.StatusErrorFill else p.StatusWarningFill
for name,icon in icons do icon.Visible=name==now end end)return function(index)
local entry=shown[index]if not entry then return end setShownLevel(entry.Level)
text.Text=entry.Text meta.Text=note(entry)local width=if meta.Text==''then 0
else UI.textWidth(meta.Text,Theme.Typography.CaptionSize)+8 meta.Size=UDim2.
fromOffset(width,20)text.Size=UDim2.new(1,-TEXT_LEFT-8-width,1,-8)end end local
window=Virtual.new(s,clip,height-2*INSET,LINE,makeLine)local view=window.view
local heights:{[string]:number}={}local measuredWidth,revision=-1,-1 local
function viewWidth():number return math.floor(view.AbsoluteSize.X/s.ctx.scale())
end local function measure():{number}local width=viewWidth()local now=if s.ctx.
textRevision then s.ctx.textRevision()else 0 if width~=measuredWidth or now~=
revision then measuredWidth,revision=width,now table.clear(heights)end local
kept:{[string]:number}={}local offsets={[0]=0}for i,entry in shown do local meta
=note(entry)local reserve=if meta==''then 0 else UI.textWidth(meta,Theme.
Typography.CaptionSize)+8 local key=`{reserve}:{entry.Text}`local line=heights[
key]if not line then local room=Vector2.new(math.max(1,width-TEXT_LEFT-8-reserve
-2),100000)line=math.max(LINE,textService:GetTextSize(entry.Text,TEXT_SIZE,Enum.
Font.Code,room).Y+14)end kept[key]=line offsets[i]=offsets[i-1]+math.ceil(line)
end heights=kept return offsets end local following,lastY,lastExtent=true,0,0
local newest=UI.button(s,panel,'Go to newest',false)newest.AnchorPoint=Vector2.
new(0.5,1)newest.Position=UDim2.new(0.5,0,1,-8)newest.Size=UDim2.fromOffset(UI.
textWidth('Go to newest')+24,UI.controlHeight())newest.ZIndex=3 newest.Visible=
false local function follow(on:boolean)following=on newest.Visible=not on end
local function toNewest()follow(true)window.scroll(#shown)end s.owner:Give(
newest.Activated:Connect(toNewest))s.owner:Give(view:GetPropertyChangedSignal(
'CanvasPosition'):Connect(function()local y=view.CanvasPosition.Y if y+view.
AbsoluteSize.Y>=view.AbsoluteCanvasSize.Y-8*s.ctx.scale()then follow(true)elseif
y<lastY then follow(false)end lastY=y end))s.owner:Give(view:
GetPropertyChangedSignal('AbsoluteCanvasSize'):Connect(function()local extent=
view.AbsoluteCanvasSize.Y if following and extent~=lastExtent then window.
scroll(#shown)end lastExtent=extent end))local function place()window.refresh(#
shown,nil,false,false,measure())if following then window.scroll(#shown)end end
function render(newestFirst:boolean?)if s.owner:IsDestroyed()then return end
shown={}table.clear(counts)for _,level in LEVELS do counts[level]=0 end for _,
entry in items do counts[entry.Level]+=1 if visible[entry.Level]then table.
insert(shown,entry)end end layoutFilters()if newestFirst or#shown==0 then
follow(true)end empty.Visible=#shown==0 empty.Text=if#items>0 then
'Every message is hidden'else o.EmptyText or'No messages'for _,part in{clear,
copy}do part.setEnabled(#(if part==clear then items else shown)>0)end place()end
render()s.owner:Give(bar:GetPropertyChangedSignal('AbsoluteSize'):Connect(
layoutFilters))s.owner:Give(view:GetPropertyChangedSignal('AbsoluteSize'):
Connect(function()if viewWidth()~=measuredWidth then place()end end))return{
SetItems=function(_,nextItems)if s.owner:IsDestroyed()then return elseif paused
then waiting=table.clone(nextItems)return end items=table.clone(nextItems)
render()end,GetShown=function(_)return table.clone(shown)end,SetLevelShown=
function(_,level,on)assert(NAMES[level],'Unknown level')if not s.owner:
IsDestroyed()then setLevel(level,on)end end,IsLevelShown=function(_,level)return
visible[level]end,SetPaused=function(_,on)if not s.owner:IsDestroyed()then
setPaused(on)end end,IsPaused=function(_)return paused end,Destroy=function(_)s.
owner:Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.J():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.J if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.J=v end
return v.c end end do local function __modImpl()local input=game:GetService(
'UserInputService')local guiService=game:GetService('GuiService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local STRIP_PADDING=8 local function outline(p:
typeof(Theme.Dark)):Color3 return if p.IsContrast then p.AccentFillDefault else
p.StrokeDefault end local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_a2)local hasTitle=o.Title~=nil and o.Title~=''local s=UI.
row(parent,o.Title or'TabView',0)s.host.AutomaticSize=Enum.AutomaticSize.Y local
root=UI.frame(s,s.host,'TabView',UDim2.new(1,0,0,0))root.AutomaticSize=Enum.
AutomaticSize.Y UI.list(s,root,0)Flux.create(s.owner,'UIPadding',root,function(p
:UIPadding)p.PaddingLeft=UDim.new(0,16)p.PaddingRight=UDim.new(0,16)p.PaddingTop
=UDim.new(0,if hasTitle then 10 else 12)p.PaddingBottom=UDim.new(0,12)end)if
hasTitle then local heading=UI.label(s,root,o.Title::string,false)heading.
FontFace=Theme.Typography.SemiBoldFace heading.LayoutOrder=0 Flux.create(s.owner
,'UIPadding',heading,function(p:UIPadding)p.PaddingBottom=UDim.new(0,8)end)end
local header=UI.frame(s,root,'TabStrip',UDim2.new(1,0,0,STRIP_PADDING+32))header
.LayoutOrder=1 header.ZIndex=2 header.BackgroundTransparency=0 local stripCorner
=UI.corner(s.owner,header,Theme.Radius.Surface)stripCorner.BottomLeftRadius=UDim
.new(0,0)stripCorner.BottomRightRadius=UDim.new(0,0)local addSpace=if o.OnAdd
then 40 else 0 local rail=Flux.create(s.owner,'ScrollingFrame',header,function(f
:ScrollingFrame)f.Name='TabButtons'f.BackgroundTransparency=1 f.BorderSizePixel=
0 f.ScrollingDirection=Enum.ScrollingDirection.X f.CanvasSize=UDim2.fromOffset(0
,0)f.AutomaticCanvasSize=Enum.AutomaticSize.X f.ScrollBarThickness=0 f.
ScrollBarImageTransparency=1 f.Size=UDim2.new(1,-addSpace,1,0)end)Flux.create(s.
owner,'UIPadding',rail,function(p:UIPadding)p.PaddingTop=UDim.new(0,
STRIP_PADDING)end)Flux.create(s.owner,'UIListLayout',rail,function(l:
UIListLayout)l.FillDirection=Enum.FillDirection.Horizontal l.SortOrder=Enum.
SortOrder.LayoutOrder l.Padding=UDim.new(0,0)end)local seam=UI.frame(s,header,
'TabSeam',UDim2.new(1,-addSpace,0,7))seam.Position=UDim2.new(0,0,1,-5)seam.
ClipsDescendants=true seam.ZIndex=3 local bridge=UI.frame(s,seam,'TabBridge',
UDim2.new())bridge.BackgroundTransparency=0 local curves:{Frame}={}for _,right
in{false,true}do local wing=UI.frame(s,bridge,'TabCurve',UDim2.fromOffset(5,5))
wing.Position=UDim2.new(if right then 1 else 0,if right then 0 else-5,0,0)wing.
BackgroundTransparency=0 wing.ClipsDescendants=true local cutout=UI.frame(s,wing
,'Cutout',UDim2.fromOffset(10,10))cutout.Position=UDim2.fromOffset(if right then
0 else-5,-5)cutout.BackgroundTransparency=0 UI.round(s,cutout,'Pill')table.
insert(curves,wing)table.insert(curves,cutout)end local pane=UI.frame(s,root,
'TabContent',UDim2.new(1,0,0,o.Height or 88))pane.LayoutOrder=2 pane.
BackgroundTransparency=0 local paneStroke=UI.surface(s,pane,Theme.Radius.Control
)local paneCorner=pane:FindFirstChildOfClass('UICorner')if paneCorner then
paneCorner.TopLeftRadius=UDim.new(0,0)end UI.paint(s,function(p)header.
BackgroundColor3=p.LayerFillAlt pane.BackgroundColor3=p.LayerFillDefault
paneStroke.Color=outline(p)bridge.BackgroundColor3=pane.BackgroundColor3 for i,
part in curves do part.BackgroundColor3=if i%2==1 then pane.BackgroundColor3
else p.LayerFillAlt part.Visible=not p.IsContrast end end)local entries:{
Entry__DARKLUA_TYPE_a3}={}local selectedSig,setSelected=Flux.signal(nil::
Entry__DARKLUA_TYPE_a3?)local serial=0 local function placeBridge()local item=
selectedSig()bridge.Visible=item~=nil if item then local f=s.ctx.scale()local x=
(item.button.AbsolutePosition.X-rail.AbsolutePosition.X)/f local w=item.button.
AbsoluteSize.X/f bridge.Position=UDim2.fromOffset(math.round(x)+1,0)bridge.Size=
UDim2.fromOffset(math.max(0,math.round(w)-2),7)end end Flux.effect(s.owner,
placeBridge)s.owner:Give(rail:GetPropertyChangedSignal('CanvasPosition'):
Connect(placeBridge))local function revealSelected()local entry=selectedSig()if
not entry then return end local railW=rail.AbsoluteSize.X if railW<=0 or entry.
button.AbsoluteSize.X<=0 then return end local left=entry.button.
AbsolutePosition.X-rail.AbsolutePosition.X+rail.CanvasPosition.X local right=
left+entry.button.AbsoluteSize.X local curX=rail.CanvasPosition.X if left<curX
or right-left>=railW then rail.CanvasPosition=Vector2.new(math.max(0,left),0)
elseif right>curX+railW then rail.CanvasPosition=Vector2.new(math.max(0,right-
railW),0)end end local function scrollButton(forward:boolean)local b=UI.
ghostButton(s,header,if forward then'NextTabPage'else'PreviousTabPage',UDim2.
fromOffset(32,24))b.Position=if forward then UDim2.new(1,-addSpace-32,0,
STRIP_PADDING+4)else UDim2.fromOffset(0,STRIP_PADDING+4)UI.glyph(s,b,if forward
then'chevronRight'else'chevronLeft',10,6,function(p)return p.TextSecondary end,
12)UI.tooltip(s,b,if forward then'Scroll tabs right'else'Scroll tabs left')s.
owner:Give(b.Activated:Connect(function()local overlap=24*s.ctx.scale()local
step=math.max(overlap,rail.AbsoluteSize.X-overlap)local limit=math.max(0,rail.
AbsoluteCanvasSize.X-rail.AbsoluteSize.X)local x=rail.CanvasPosition.X+(if
forward then step else-step)rail.CanvasPosition=Vector2.new(math.clamp(x,0,limit
),0)end))return b end local leftButton,rightButton=scrollButton(false),
scrollButton(true)local addButton:TextButton?=nil local function fitStrip()local
available=header.AbsoluteSize.X/s.ctx.scale()-addSpace local overflow=available
>=96 and rail.AbsoluteCanvasSize.X/s.ctx.scale()>available+1 local inset=if
overflow then 36 else 0 leftButton.Visible=overflow rightButton.Visible=overflow
rail.Position=UDim2.fromOffset(inset,0)rail.Size=UDim2.new(1,-addSpace-inset*2,1
,0)seam.Position=UDim2.new(0,inset,1,-5)seam.Size=UDim2.new(1,-addSpace-inset*2,
0,7)if addButton then local used=0 for _,entry in entries do used+=entry.button.
Size.X.Offset end if overflow then used=available end addButton.Position=UDim2.
new(0,math.min(used,math.max(0,available))+4,0,STRIP_PADDING+4)end
revealSelected()placeBridge()end Flux.effect(s.owner,fitStrip)s.owner:Give(
header:GetPropertyChangedSignal('AbsoluteSize'):Connect(fitStrip))s.owner:Give(
rail:GetPropertyChangedSignal('AbsoluteCanvasSize'):Connect(fitStrip))local
function selectEntry(entry:Entry__DARKLUA_TYPE_a3?)if s.owner:IsDestroyed()or(
entry and entry.owner:IsDestroyed())or selectedSig()==entry then return end
setSelected(entry)if entry and o.Callback then o.Callback(entry.id)end end s.
owner:Give(rail:GetPropertyChangedSignal('AbsoluteSize'):Connect(revealSelected)
)local function paintSeparators()local selected=selectedSig()for i,entry in
entries do local nextEntry=entries[i+1]local plain=entry~=selected and not entry
.hover()local plainNext=nextEntry==nil or(nextEntry~=selected and not nextEntry.
hover())entry.separator.Visible=plain and plainNext end end local function
addTab(cfg:TabItemOptions__DARKLUA_TYPE_a0):TabItemHandle__DARKLUA_TYPE_a1
serial+=1 local tabOwner=s.owner:Fork()local sub:Scope__DARKLUA_TYPE_E={owner=
tabOwner,ctx=s.ctx,host=rail}local id=cfg.Id or cfg.Title local hasIcon=cfg.Icon
~=nil and cfg.Icon~=''local closable=cfg.Closable==true local width=8+(if
hasIcon then 26 else 0)+UI.textWidth(cfg.Title,Theme.Typography.CaptionSize)+2
width=math.clamp(width+(if closable then 40 else 8),100,240)local btn=Flux.
create(tabOwner,'TextButton',rail,function(b:TextButton)b.Name='Tab_'..id b.
AutoButtonColor=false b.Text=''b.BorderSizePixel=0 b.BackgroundTransparency=0 b.
LayoutOrder=serial b.Size=UDim2.fromOffset(width,32)end)local corner=UI.corner(
tabOwner,btn,Theme.Radius.Surface)corner.BottomLeftRadius=UDim.new(0,0)corner.
BottomRightRadius=UDim.new(0,0)UI.focusRing(sub,btn,Theme.Radius.Control)local
stroke=UI.hairline(tabOwner,btn,s.ctx.scale)local function syncBridge()local
selected=selectedSig()if selected and selected.button==btn then placeBridge()end
end tabOwner:Give(btn:GetPropertyChangedSignal('AbsolutePosition'):Connect(
syncBridge))tabOwner:Give(btn:GetPropertyChangedSignal('AbsoluteSize'):Connect(
syncBridge))local hover,down=UI.pointer(sub,btn)local x=8 if hasIcon then UI.
icon(sub,btn,cfg.Icon,x,8,function(p)return if selectedSig()and(selectedSig()::
Entry__DARKLUA_TYPE_a3).id==id then p.TextPrimary else p.TextSecondary end,16)x
+=26 end local label=UI.label(sub,btn,cfg.Title,false)label.TextSize=Theme.
Typography.CaptionSize label.Position=UDim2.fromOffset(x,0)label.Size=UDim2.new(
1,-x-(if closable then 38 else 8),1,0)local bodyFrame=UI.frame({owner=tabOwner,
ctx=s.ctx,host=pane},pane,'Page_'..id,UDim2.fromScale(1,1))Flux.create(tabOwner,
'UIPadding',bodyFrame,function(p:UIPadding)p.PaddingLeft=UDim.new(0,12)p.
PaddingRight=UDim.new(0,12)p.PaddingTop=UDim.new(0,10)p.PaddingBottom=UDim.new(0
,10)end)if cfg.Body and cfg.Body~=''then local bodyText=UI.label({owner=tabOwner
,ctx=s.ctx,host=bodyFrame},bodyFrame,cfg.Body,true)bodyText.Size=UDim2.
fromScale(1,1)bodyText.TextYAlignment=Enum.TextYAlignment.Top bodyText.
TextWrapped=true bodyText.TextTruncate=Enum.TextTruncate.None end local
separator=UI.frame(sub,btn,'TabSeparator',UDim2.new())separator.AnchorPoint=
Vector2.new(1,0)separator.Position=UDim2.new(1,0,0,8)separator.
BackgroundTransparency=0 local entry:Entry__DARKLUA_TYPE_a3 local function paint
()local active=selectedSig()==entry local p=UI.palette(s)btn.BackgroundColor3=if
active then p.LayerFillDefault elseif down()then p.SubtleFillPressed else p.
SubtleFillHover btn.BackgroundTransparency=if active then 0 elseif down()then p.
SubtleFillPressedTransparency elseif hover()then p.SubtleFillHoverTransparency
else 1 stroke.Color=outline(p)stroke.Transparency=if active then 0 else 1 label.
TextColor3=if active then p.TextPrimary elseif down()then p.TextTertiary else p.
TextSecondary separator.BackgroundColor3=p.Divider separator.Size=UDim2.new(
Theme.StrokeWidth/s.ctx.scale()/width,0,1,-16)bodyFrame.Visible=active end local
handle:TabItemHandle__DARKLUA_TYPE_a1={Id=id,Content=bodyFrame,Select=function(_
:TabItemHandle__DARKLUA_TYPE_a1)selectEntry(entry)end,Destroy=function(_:
TabItemHandle__DARKLUA_TYPE_a1)local idx=table.find(entries,entry)if not idx or
tabOwner:IsDestroyed()then return end local focused=guiService.SelectedObject
local restore=focused and(focused==btn or focused:IsDescendantOf(btn)or focused:
IsDescendantOf(bodyFrame))table.remove(entries,idx)paintSeparators()local wasSel
=selectedSig()==entry if wasSel then setSelected(nil)end tabOwner:Destroy()if
wasSel and#entries>0 then selectEntry(entries[math.min(idx,#entries)])end local
nextEntry=selectedSig()if restore and nextEntry and not s.owner:IsDestroyed()
then guiService.SelectedObject=nextEntry.button end end}entry={id=id,button=btn,
content=bodyFrame,closable=closable,owner=tabOwner,handle=handle,separator=
separator,hover=hover}if closable then local closeBtn=UI.ghostButton(sub,btn,
'CloseTab_'..id,UDim2.fromOffset(32,24))closeBtn.AnchorPoint=Vector2.new(1,0.5)
closeBtn.Position=UDim2.new(1,-4,0.5,0)UI.glyph(sub,closeBtn,'close',10,6,
function(p)return p.TextSecondary end,12)UI.tooltip(sub,closeBtn,'Close tab')
tabOwner:Give(closeBtn.Activated:Connect(function()handle:Destroy()end))end
tabOwner:Give(btn.Activated:Connect(function()selectEntry(entry)end))table.
insert(entries,entry)Flux.effect(tabOwner,paint)Flux.effect(tabOwner,
paintSeparators)if not selectedSig()then selectEntry(entry)end return handle end
local selfHandle:any if o.OnAdd then local onAdd=o.OnAdd local addBtn=UI.
ghostButton(s,header,'AddTabButton',UDim2.fromOffset(32,24))addButton=addBtn UI.
glyph(s,addBtn,'add',10,6,function(p)return p.TextSecondary end,12)UI.tooltip(s,
addBtn,'Add tab')s.owner:Give(addBtn.Activated:Connect(function()onAdd(
selfHandle)end))end for _,cfg in o.Tabs do addTab(cfg)end fitStrip()if o.Default
then for _,entry in entries do if entry.id==o.Default then selectEntry(entry)
break end end end selfHandle={AddTab=function(_:unknown,cfg:
TabItemOptions__DARKLUA_TYPE_a0):TabItemHandle__DARKLUA_TYPE_a1 return addTab(
cfg)end,Select=function(_:unknown,id:string)for _,entry in entries do if entry.
id==id then selectEntry(entry)return end end end,GetSelected=function(_:unknown)
:string?local cur=selectedSig()return if cur then cur.id else nil end,Destroy=
function(_:unknown)s.owner:Destroy()end}local views=s.ctx.tabViews table.insert(
views,root)local function unregister()local index=table.find(views,root)if index
then table.remove(views,index)end end s.owner:Give(unregister)s.owner:Give(root.
InputBegan:Connect(function(event)if event.UserInputType==Enum.UserInputType.
MouseButton1 or event.UserInputType==Enum.UserInputType.Touch then unregister()
table.insert(views,1,root)end end))s.owner:Give(input.InputBegan:Connect(
function(event,processed)local key=event.KeyCode if event.UserInputType~=Enum.
UserInputType.Keyboard or(key~=Enum.KeyCode.Tab and key~=Enum.KeyCode.W and key
~=Enum.KeyCode.F4 and key~=Enum.KeyCode.T)or not(input:IsKeyDown(Enum.KeyCode.
LeftControl)or input:IsKeyDown(Enum.KeyCode.RightControl))or s.ctx.popup or s.
ctx.capture or event==s.ctx.capturedInput or not s.ctx.canUseShortcuts()or input
:GetFocusedTextBox()or guiService.MenuIsOpen then return end local focused=
guiService.SelectedObject if focused and not focused:IsDescendantOf(s.ctx.view)
then return end if processed and key~=Enum.KeyCode.Tab and not(key==Enum.KeyCode
.W and focused)then return end local target:Frame?=nil for _,view in views do if
UI.visibleIn(view,s.ctx.view)then target=target or view if focused and focused:
IsDescendantOf(view)then target=view break end end end if target~=root then
return end local entry=selectedSig()if key==Enum.KeyCode.T then if not o.OnAdd
then return end o.OnAdd(selfHandle)elseif entry and key==Enum.KeyCode.Tab then
local backwards=input:IsKeyDown(Enum.KeyCode.LeftShift)or input:IsKeyDown(Enum.
KeyCode.RightShift)local index=table.find(entries,entry)::number selectEntry(
entries[(index-1+(if backwards then-1 else 1))%#entries+1])elseif entry and
entry.closable then entry.handle:Destroy()else return end local selected=
selectedSig()if focused and selected and not s.owner:IsDestroyed()and not s.ctx.
popup then guiService.SelectedObject=selected.button end end))return selfHandle
end return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.K():
typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.K if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.K=v end return v.c end end do local
function __modImpl()local Splitter=__DARKLUA_BUNDLE_MODULES.q()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_a5)local hasTitle=o.Title~=nil and o.Title~=''local s=UI.
row(parent,o.Title or'SplitView',0)local bodyH=math.max(96,o.Height or 136)local
paneW=math.clamp(o.PaneWidth or 176,120,320)s.host.Size=UDim2.new(1,0,0,bodyH+(
if hasTitle then 54 else 24))local wrap=UI.frame(s,s.host,'SplitView',UDim2.new(
1,-32,0,bodyH))wrap.Position=UDim2.fromOffset(16,if hasTitle then 42 else 12)
wrap.ClipsDescendants=true wrap.BackgroundTransparency=0 local wrapStroke=UI.
surface(s,wrap,Theme.Radius.Control)if hasTitle then local heading=UI.label(s,s.
host,o.Title::string,false)heading.FontFace=Theme.Typography.SemiBoldFace
heading.Position=UDim2.fromOffset(16,11)heading.Size=UDim2.new(1,-80,0,22)end
local toggleBtn=UI.ghostButton(s,s.host,'SplitViewToggle',UDim2.fromOffset(32,32
))toggleBtn.Position=if hasTitle then UDim2.new(1,-44,0,6)else UDim2.fromOffset(
16,16)toggleBtn.ZIndex=4 UI.glyph(s,toggleBtn,'menu',8,8,function(p)return p.
TextPrimary end,16)local isOpen=o.DefaultOpen~=false UI.tooltip(s,toggleBtn,
function()return if isOpen then'Close pane'else'Open pane'end)local contentHost=
UI.frame(s,wrap,'SplitContent',UDim2.fromScale(1,1))contentHost.ZIndex=1 Flux.
create(s.owner,'UIPadding',contentHost,function(p:UIPadding)p.PaddingLeft=UDim.
new(0,if hasTitle then 12 else 44)p.PaddingRight=UDim.new(0,12)p.PaddingTop=UDim
.new(0,10)p.PaddingBottom=UDim.new(0,10)end)local scrim=Flux.create(s.owner,
'TextButton',wrap,function(b:TextButton)b.Name='SplitScrim'b.Text=''b.
AutoButtonColor=false b.Selectable=false b.BorderSizePixel=0 b.Size=UDim2.
fromScale(1,1)b.ZIndex=2 b.Visible=false end)local pane=UI.frame(s,wrap,
'SplitPane',UDim2.fromOffset(paneW,bodyH))pane.ZIndex=3 pane.
BackgroundTransparency=0 pane.ClipsDescendants=true UI.surface(s,pane,Theme.
Radius.Control)local divider=UI.frame(s,pane,'PaneDivider',UDim2.new(0,1,1,0))
divider.AnchorPoint=Vector2.new(1,0)divider.Position=UDim2.fromScale(1,0)divider
.BackgroundTransparency=0 if o.PaneTitle and o.PaneTitle~=''then local pt=UI.
label(s,pane,o.PaneTitle,false,'PaneTitle')pt.FontFace=Theme.Typography.
SemiBoldFace pt.TextSize=Theme.Typography.BodySize pt.Position=UDim2.fromOffset(
12,10)pt.Size=UDim2.new(1,-24,0,18)end local paneTop=if o.PaneTitle and o.
PaneTitle~=''then 32 else 10 local paneContent=UI.frame(s,pane,'PaneContent',
UDim2.new(1,-1,1,-paneTop))paneContent.Position=UDim2.fromOffset(0,paneTop)Flux.
create(s.owner,'UIPadding',paneContent,function(p:UIPadding)p.PaddingLeft=UDim.
new(0,10)p.PaddingRight=UDim.new(0,10)p.PaddingBottom=UDim.new(0,8)end)UI.paint(
s,function(p)wrap.BackgroundColor3=if p.IsDark then p.LayerFillAlt else p.
LayerFillDefault wrapStroke.Color=p.StrokeDefault pane.BackgroundColor3=if p.
IsDark then p.LayerFillDefault else p.ControlFillHover divider.BackgroundColor3=
p.Divider scrim.BackgroundColor3=p.Scrim scrim.BackgroundTransparency=p.
ScrimTransparency end)local amount=if isOpen then 1 else 0 local wasOverlay:
boolean?=nil local autoClosed=false local animate:((number,number,number?)->())?
=nil local function layout()local w=wrap.AbsoluteSize.X/s.ctx.scale()local
overlay=o.DisplayMode=='Overlay'or(w>0 and w<380)if o.DisplayMode~='Overlay'and
w>0 and overlay~=wasOverlay then wasOverlay=overlay if overlay and isOpen then
isOpen=false autoClosed=true amount=0 if animate then animate(0,0)return end
elseif not overlay and autoClosed then isOpen=true autoClosed=false amount=1 if
animate then animate(1,0)return end end elseif wasOverlay==nil and w>0 then
wasOverlay=overlay end local actualW=if w>0 then math.min(paneW,math.max(120,w-
48))else paneW pane.Size=UDim2.new(0,actualW,1,0)pane.Position=UDim2.fromOffset(
-math.round(actualW*(1-amount)),0)pane.Visible=amount>0 scrim.Visible=overlay
and amount>0 scrim.BackgroundTransparency=1-(1-s.ctx.palette().ScrimTransparency
)*amount if overlay then contentHost.Position=UDim2.fromOffset(0,0)contentHost.
Size=UDim2.fromScale(1,1)else local offset=math.round(actualW*amount)contentHost
.Position=UDim2.fromOffset(offset,0)contentHost.Size=UDim2.new(1,-offset,1,0)end
end animate=UI.transition(s.owner,amount,function(t)amount=t layout()end,false,s
.ctx.motion)local function setOpen(v:boolean)if s.owner:IsDestroyed()or isOpen==
v then return end isOpen=v autoClosed=false if animate then animate(if v then 1
else 0,if v then Theme.Motion.Slide else Theme.Motion.Control)end if o.Callback
then o.Callback(v)end end s.owner:Give(toggleBtn.Activated:Connect(function()
setOpen(not isOpen)end))s.owner:Give(scrim.Activated:Connect(function()setOpen(
false)end))s.owner:Give(wrap:GetPropertyChangedSignal('AbsoluteSize'):Connect(
layout))Flux.effect(s.owner,layout)if o.Resizable then divider.Visible=false
Splitter.attach(s,wrap,{Size=o.PaneWidth,Min=o.MinWidth or 120,Max=o.MaxWidth or
320,Resized=o.Resized},function(w)paneW=w layout()end,pane)end return{Pane=
paneContent,Content=contentHost,IsOpen=function(_:unknown):boolean return isOpen
end,SetOpen=function(_,v:boolean)setOpen(v)end,Destroy=function(_:unknown)s.
owner:Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.L():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.L if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.L=v end
return v.c end end do local function __modImpl()local Virtual=
__DARKLUA_BUNDLE_MODULES.m()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local function
new<T>(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_a7<T>)local hasTitle
=o.Title~=nil and o.Title~=''local s=UI.row(parent,o.Title or'ItemsRepeater',0)s
.host.AutomaticSize=Enum.AutomaticSize.Y local wrap=UI.frame(s,s.host,
'ItemsRepeater',UDim2.new(1,0,0,0))wrap.AutomaticSize=Enum.AutomaticSize.Y UI.
list(s,wrap,8)Flux.create(s.owner,'UIPadding',wrap,function(p:UIPadding)p.
PaddingLeft=UDim.new(0,16)p.PaddingRight=UDim.new(0,16)p.PaddingTop=UDim.new(0,
12)p.PaddingBottom=UDim.new(0,12)end)if hasTitle then local heading=UI.label(s,
wrap,o.Title::string,false)heading.FontFace=Theme.Typography.SemiBoldFace
heading.LayoutOrder=0 end local items=table.clone(o.Items)local function mount()
local pitch=math.max(1,(o.ItemHeight or 40)+(o.Gap or 6))local height=math.max(
pitch,o.Height or 320)local columns=1 local measured:{number}={}local gap=o.Gap
or 6 local empty=UI.label(s,wrap,o.EmptyText or'No items',true)local window=
Virtual.new(s,wrap,height,pitch,function(sub,frame)local batch=UI.child(sub,
frame)return function(row:number)batch.owner:Destroy()batch=UI.child(sub,frame)
for col=1,columns do local index=(row-1)*columns+col if index>#items then break
end local slot=UI.frame(batch,frame,'Item',UDim2.new(1/columns,-gap,0,measured[
index]or o.ItemHeight or 40))slot.Position=UDim2.fromScale((col-1)/columns,0)o.
ItemBuilder(UI.child(batch,slot),items[index],index)end end end)window.view.
LayoutOrder=1 local function layout()columns=if o.Layout=='Wrap'then math.max(1,
math.floor(window.view.AbsoluteSize.X/s.ctx.scale()/math.max(1,o.ItemWidth or
160)))else 1 empty.Visible=#items==0 window.view.Visible=#items>0 local rows=
math.ceil(#items/columns)local measure=o.MeasureItem if not measure then window.
refresh(rows)return end local width=math.max(1,window.view.AbsoluteSize.X/s.ctx.
scale()/columns-gap)local offsets:{number}={[0]=0}table.clear(measured)for row=1
,rows do local maxHeight=1 for i=(row-1)*columns+1,math.min(row*columns,#items)
do local h=math.max(1,math.ceil(measure(items[i],i,width)))measured[i]=h
maxHeight=math.max(maxHeight,h)end offsets[row]=offsets[row-1]+maxHeight+gap end
window.refresh(rows,nil,false,false,offsets)end s.owner:Give(window.view:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))layout()return function
()layout()end end local container=UI.frame(s,wrap,'RepeaterItems',UDim2.new(1,0,
0,0))container.AutomaticSize=Enum.AutomaticSize.Y container.LayoutOrder=1 local
gap=o.Gap or 6 local isWrap=o.Layout=='Wrap'Flux.create(s.owner,'UIListLayout',
container,function(l:UIListLayout)l.FillDirection=if isWrap then Enum.
FillDirection.Horizontal else Enum.FillDirection.Vertical l.SortOrder=Enum.
SortOrder.LayoutOrder l.Wraps=isWrap l.Padding=UDim.new(0,gap)end)local refresh:
(()->())?=nil local itemOwner=s.owner:Fork()local function rebuild()if refresh
then refresh()return end if o.Height or o.MeasureItem or#items>64 then itemOwner
:Destroy()container.Visible=false refresh=mount()return end itemOwner:Destroy()
itemOwner=s.owner:Fork()if#items==0 then local sub:Scope__DARKLUA_TYPE_E={owner=
itemOwner,ctx=s.ctx,host=container}local empty=UI.label(sub,container,o.
EmptyText or'No items',true)empty.TextXAlignment=Enum.TextXAlignment.Center
empty.Size=UDim2.new(1,0,0,28)return end for i,item in items do local entryOwner
=itemOwner:Fork()local sub:Scope__DARKLUA_TYPE_E={owner=entryOwner,ctx=s.ctx,
host=container}local built=o.ItemBuilder(sub,item,i)if built then built.
LayoutOrder=i end end end rebuild()return{GetItems=function(_:unknown):{T}return
table.clone(items)end,SetItems=function(_,nextItems:{T})if s.owner:IsDestroyed()
then return end items=table.clone(nextItems)rebuild()end,Destroy=function(_:
unknown)s.owner:Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.M():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.M if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.M=v end
return v.c end end do local function __modImpl()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local _Maid=
__DARKLUA_BUNDLE_MODULES.d()local Flux=__DARKLUA_BUNDLE_MODULES.h()local create=
Flux.create local corners:{[string]:Vector2}={TopLeft=Vector2.new(0,0),Top=
Vector2.new(0.5,0),TopRight=Vector2.new(1,0),BottomLeft=Vector2.new(0,1),Bottom=
Vector2.new(0.5,1),BottomRight=Vector2.new(1,1)}local function stack(owner:
Maid__DARKLUA_TYPE_s,view:Frame,position:Position__DARKLUA_TYPE_a9?):
Stack__DARKLUA_TYPE_ba local holder=create(owner,'Frame',view,function(f:Frame)f
.Name='Notifications'f.BackgroundTransparency=1 f.ClipsDescendants=not UI.
hasNativeShadow f.Size=UDim2.new(1,-20,1,-20)f.ZIndex=80 end)create(owner,
'UIPadding',holder,function(p:UIPadding)p.PaddingLeft=UDim.new(0,2)p.
PaddingRight=UDim.new(0,2)p.PaddingTop=UDim.new(0,2)p.PaddingBottom=UDim.new(0,2
)end)create(owner,'UISizeConstraint',holder,function(c:UISizeConstraint)c.
MaxSize=Vector2.new(368,10000)end)local list=create(owner,'UIListLayout',holder,
function(l:UIListLayout)l.SortOrder=Enum.SortOrder.LayoutOrder l.Padding=UDim.
new(0,8)end)local result:Stack__DARKLUA_TYPE_ba={frame=holder,from=UDim2.new(),
order=1}::any function result.place(value:Position__DARKLUA_TYPE_a9)local corner
=assert(corners[value],'Invalid notification position')local order=if corner.Y==
0 then-1 else 1 holder.AnchorPoint=corner holder.Position=UDim2.new(corner.X,10-
20*corner.X,corner.Y,10-20*corner.Y)list.VerticalAlignment=if corner.Y==0 then
Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom result.from=if
corner.X==0.5 then UDim2.fromOffset(0,24*order)else UDim2.fromOffset(96*corner.X
-48,0)if order~=result.order then result.order=order for _,slot in holder:
GetChildren()do if slot:IsA('GuiObject')then slot.LayoutOrder=-slot.LayoutOrder
end end end end result.place(position or'BottomRight')return result end local
function status(s:Scope__DARKLUA_TYPE_E,card:GuiObject,stroke:UIStroke,kind:
string,floating:boolean?)local function statusColor(p:typeof(Theme.Dark)):Color3
return if kind=='Success'then p.StatusSuccess elseif kind=='Warning'then p.
StatusWarning elseif kind=='Error'then p.StatusError else p.StatusInfo end local
badge=UI.frame(s,card,'Status',UDim2.fromOffset(16,16))badge.Position=UDim2.
fromOffset(16,16)badge.ZIndex=2 badge.BackgroundTransparency=0 UI.round(s,badge,
'Pill')local mark=if kind=='Success'then'checkBold'elseif kind=='Warning'then
'warningMark'elseif kind=='Error'then'closeBold'else'infoMark'local size=if kind
=='Success'then 10 elseif kind=='Error'then 8 else 12 UI.glyph(s,badge,mark,(16-
size)/2,(16-size)/2,function(p)return Theme.accentInk(statusColor(p))end,size)UI
.paint(s,function(p)if floating then UI.paintFlyout(p,card,stroke)else card.
BackgroundColor3=if kind=='Success'then p.StatusSuccessFill elseif kind==
'Warning'then p.StatusWarningFill elseif kind=='Error'then p.StatusErrorFill
else p.StatusInfoFill stroke.Color=p.CardStroke end badge.BackgroundColor3=
statusColor(p)end)end local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_a8)local s=UI.child(parent)local slot=UI.frame(s,s.ctx.
stack.frame,'ToastSlot',UDim2.new(1,0,0,0))s.ctx.sequence+=1 slot.LayoutOrder=s.
ctx.sequence*s.ctx.stack.order slot.AutomaticSize=Enum.AutomaticSize.Y local
card=UI.frame(s,slot,'Toast',UDim2.new(1,0,0,0))card.LayoutOrder=s.ctx.sequence
card.AutomaticSize=Enum.AutomaticSize.Y card.ZIndex=2 UI.round(s,card,Theme.
Radius.Surface)card.BackgroundTransparency=0 local stroke=UI.hairline(s.owner,
card,s.ctx.scale)if UI.hasNativeShadow then UI.shadow(s,slot,card,Theme.Radius.
Surface,1,14,4,0.54,0.78)else local shadow=UI.frame(s,slot,'ElevationOuter',
UDim2.fromOffset(0,0))shadow.ZIndex=1 UI.round(s,shadow,Theme.Radius.Surface+1)
local function syncShadow()local f=s.ctx.scale()local cp=card.Position or UDim2.
new()shadow.Position=UDim2.new(cp.X.Scale,cp.X.Offset-1,cp.Y.Scale,cp.Y.Offset+2
)shadow.Size=UDim2.fromOffset(math.max(0,math.round(card.AbsoluteSize.X/f))+2,
math.max(0,math.round(card.AbsoluteSize.Y/f)))end syncShadow()s.owner:Give(card:
GetPropertyChangedSignal('AbsoluteSize'):Connect(syncShadow))s.owner:Give(card:
GetPropertyChangedSignal('Position'):Connect(syncShadow))UI.paint(s,function(p)
shadow.BackgroundColor3=p.Shadow shadow.BackgroundTransparency=p.
ShadowTransparency end)end local kind=o.Type or'Info'status(s,card,stroke,kind,
not o.Tinted)local text=UI.frame(s,card,'Text',UDim2.new(1,-90,0,0))text.
Position=UDim2.fromOffset(46,14)text.AutomaticSize=Enum.AutomaticSize.Y text.
ZIndex=2 UI.list(s,text,3)local title=UI.label(s,text,o.Title,false)title.
FontFace=Theme.Typography.SemiBoldFace title.TextSize=Theme.Typography.BodySize
UI.wrap(title)local body=UI.label(s,text,o.Content,false)body.TextSize=Theme.
Typography.BodySize body.LayoutOrder=1 UI.wrap(body)if o.SubContent then local
sub=UI.label(s,text,o.SubContent,true)sub.TextSize=Theme.Typography.CaptionSize
sub.LayoutOrder=2 UI.wrap(sub)end local gap=UI.frame(s,text,'Gap',UDim2.
fromOffset(1,11))gap.LayoutOrder=3 local close=UI.ghostButton(s,card,
'CloseToast',UDim2.fromOffset(32,32))close.Position=UDim2.new(1,-40,0,8)close.
ZIndex=2 UI.glyph(s,close,'close',8,8,function(p)return p.TextSecondary end,16)
UI.tooltip(s,close,'Dismiss notification')local enter=UI.tween(s,card)card.
Position=s.ctx.stack.from enter({Position=UDim2.fromOffset(0,0)},Theme.Motion.
Slide)s.owner:Give(close.Activated:Connect(function()s.owner:Destroy()end))local
duration=o.Duration or 4 if duration>0 then local pending=true local timer=task.
delay(duration,function()pending=false s.owner:Destroy()end)s.owner:Give(
function()if pending then task.cancel(timer)end end)end return{Destroy=function(
_self:unknown)s.owner:Destroy()end}end return table.freeze({new=new,stack=stack,
status=status})end function __DARKLUA_BUNDLE_MODULES.N():typeof(__modImpl())
local v=__DARKLUA_BUNDLE_MODULES.cache.N if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.N=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local Flux=__DARKLUA_BUNDLE_MODULES.h()local
Notification=__DARKLUA_BUNDLE_MODULES.N()local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bc):Handle__DARKLUA_TYPE_bd local
s=UI.row(parent,o.Title,0,nil,nil,nil,nil,true)local card=s.host card.
AutomaticSize=Enum.AutomaticSize.Y UI.round(s,card,Theme.Radius.Surface)card.
BackgroundTransparency=0 local stroke=UI.hairline(s.owner,card,s.ctx.scale)local
severity:Severity__DARKLUA_TYPE_bb=o.Type or'Info'local statusOwner=s.owner:
Fork()local function paintStatus()statusOwner:Destroy()statusOwner=s.owner:Fork(
)Notification.status({owner=statusOwner,ctx=s.ctx,host=card},card,stroke,
severity)end paintStatus()local text=UI.frame(s,card,'Message',UDim2.new(1,if o.
Closable==false then-62 else-94,0,0))text.Position=UDim2.fromOffset(46,0)text.
AutomaticSize=Enum.AutomaticSize.Y local flow=UI.list(s,text,4)Flux.create(s.
owner,'UIPadding',text,function(p:UIPadding)p.PaddingTop=UDim.new(0,14)p.
PaddingBottom=UDim.new(0,14)end)local title=UI.label(s,text,o.Title,false,
'InfoTitle')title.FontFace=Theme.Typography.SemiBoldFace UI.wrap(title)local
body=UI.label(s,text,o.Content,false,'InfoMessage')body.LayoutOrder=1 UI.wrap(
body)local function arrange()local width=text.AbsoluteSize.X/s.ctx.scale()local
titleW,bodyW=UI.textWidth(title.Text,nil,true)+4,UI.textWidth(body.Text)+4 local
inline=body.Text==''or(width>0 and titleW+12+bodyW<=width and not string.find(
title.Text..body.Text,'\n',1,true))flow.FillDirection=if inline then Enum.
FillDirection.Horizontal else Enum.FillDirection.Vertical flow.Padding=UDim.new(
0,if inline then 12 else 4)title.Size=if inline and body.Text~=''then UDim2.
fromOffset(titleW,20)else UDim2.new(1,0,0,20)body.Size=if inline then UDim2.
fromOffset(bodyW,20)else UDim2.new(1,0,0,20)body.Visible=body.Text~=''end Flux.
effect(s.owner,arrange)s.owner:Give(text:GetPropertyChangedSignal('AbsoluteSize'
):Connect(arrange))local function close()if s.owner:IsDestroyed()then return end
s.owner:Destroy()if o.Closed then o.Closed()end end if o.Closable~=false then
local button=UI.ghostButton(s,card,'CloseInfoBar',UDim2.fromOffset(38,38))button
.Position=UDim2.new(1,-43,0,5)UI.glyph(s,button,'close',11,11,nil,16)UI.tooltip(
s,button,'Dismiss')s.owner:Give(button.Activated:Connect(close))end return{
SetTitle=function(_:unknown,v:string)if not s.owner:IsDestroyed()then title.Text
=v arrange()end end,SetType=function(_:unknown,v:Severity__DARKLUA_TYPE_bb)if
not s.owner:IsDestroyed()and v~=severity then severity=v paintStatus()end end,
SetContent=function(_:unknown,message:string)if not s.owner:IsDestroyed()then
body.Text=message arrange()end end,Close=function(_:unknown)close()end,Destroy=
function(_:unknown)s.owner:Destroy()end}end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.O():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.O if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.O=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local Flux=__DARKLUA_BUNDLE_MODULES.h()local
function stack(s:Scope__DARKLUA_TYPE_E,pad:number,inset:number)s.host.
AutomaticSize=Enum.AutomaticSize.Y local body=UI.frame(s,s.host,'Choices',UDim2.
new(1,-8-inset,0,0))body.Position=UDim2.fromOffset(inset,pad)body.AutomaticSize=
Enum.AutomaticSize.Y UI.list(s,body,0)local gap=UI.frame(s,body,'BottomInset',
UDim2.fromOffset(1,pad))gap.LayoutOrder=1000000 s.host=body end local function
choice(s:Scope__DARKLUA_TYPE_E,text:string,order:number,radio:boolean,selected:(
)->boolean,selectValue:()->())local b=UI.plainButton(s,s.host,if radio then
'Radio_'..text else'Check_'..text,UDim2.new(1,0,0,32))b.LayoutOrder=order b.
AutomaticSize=Enum.AutomaticSize.Y local hover,down=UI.pointer(s,b)local label=
UI.label(s,b,text,false)label.Position=UDim2.fromOffset(36,6)label.Size=UDim2.
new(1,-44,0,26)UI.wrap(label)Flux.create(s.owner,'UIPadding',label,function(p:
UIPadding)p.PaddingBottom=UDim.new(0,6)end)if radio then local mark=UI.frame(s,b
,'RadioMark',UDim2.fromOffset(20,20))mark.Position=UDim2.fromOffset(8,6)mark.
BackgroundTransparency=0 UI.round(s,mark,'Pill')local border=UI.hairline(s.owner
,mark,s.ctx.scale)local dot=UI.frame(s,mark,'RadioDot',UDim2.fromOffset(12,12))
dot.AnchorPoint=Vector2.new(0.5,0.5)dot.Position=UDim2.fromScale(0.5,0.5)dot.
BackgroundTransparency=0 UI.round(s,dot,'Pill')local zoom=UI.tween(s,dot)UI.
paint(s,function(p)local on=selected()mark.BackgroundColor3=if on then(if down()
then p.AccentFillPressed elseif hover()then p.AccentFillHover else p.
AccentFillDefault)else(if down()then p.ControlAltPressed elseif hover()then p.
ControlAltHover else p.ControlAlt)border.Color=if on then mark.BackgroundColor3
elseif down()then p.StrokeStrongDisabled else p.StrokeStrong dot.Visible=on dot.
BackgroundColor3=p.TextOnAccent local d=if down()then 10 elseif hover()then 14
else 12 zoom({Size=UDim2.fromOffset(d,d)},Theme.Motion.Control)end)else local
box=UI.checkBox(s,b,'CheckMark',Theme.Radius.Control,selected,hover,down)box.
Position=UDim2.fromOffset(8,6)end s.owner:Give(b.Activated:Connect(function()
selectValue()end))end local function check(parent:Scope__DARKLUA_TYPE_E,o:
CheckOptions__DARKLUA_TYPE_be)local s=UI.row(parent,o.Title,0)stack(s,((s.height
or Theme.Row.Item)-32)/2,10)local read,write=Flux.signal(o.Default==true)local
function set(value:boolean)if s.owner:IsDestroyed()or value==read()then return
end write(value)if o.Callback then o.Callback(value)end end choice(s,o.Title,1,
false,read,function()set(not read())end)return{GetValue=function(_:unknown)
return read()end,SetValue=function(_,v:boolean)set(v)end,Destroy=function(_:
unknown)s.owner:Destroy()end}end local function radio(parent:
Scope__DARKLUA_TYPE_E,o:RadioOptions__DARKLUA_TYPE_bf)local items=table.clone(o.
Values)local valid:{[string]:boolean}={}for _,v in items do assert(v:find('%S')
and not valid[v],'Radio buttons require unique, nonempty labels')valid[v]=true
end local initial=o.Default or items[1]assert(valid[initial],
'Radio buttons require a valid selection')local s=UI.row(parent,o.Title,0)stack(
s,8,8)local header=UI.frame(s,s.host,'GroupTitle',UDim2.new(1,0,0,28))header.
AutomaticSize=Enum.AutomaticSize.Y local heading=UI.label(s,header,o.Title,false
)heading.Position=UDim2.fromOffset(8,2)heading.Size=UDim2.new(1,-16,0,20)UI.
wrap(heading)heading.FontFace=Theme.Typography.SemiBoldFace local read,write=
Flux.signal(initial)local function set(v:string)if s.owner:IsDestroyed()or not
valid[v]or read()==v then return end write(v)if o.Callback then o.Callback(v)end
end for i,v in items do choice(s,v,i,true,function()return read()==v end,
function()set(v)end)end return{GetValue=function(_:unknown)return read()end,
SetValue=function(_,v:string)set(v)end,Destroy=function(_:unknown)s.owner:
Destroy()end}end return table.freeze({check=check,radio=radio})end function
__DARKLUA_BUNDLE_MODULES.P():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.P if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.P=v end
return v.c end end do local function __modImpl()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Theme=__DARKLUA_BUNDLE_MODULES.a()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local function watchMotion(s:Scope__DARKLUA_TYPE_E,
refresh:()->())local continuousMotion=s.ctx.continuousMotion if continuousMotion
then local last=continuousMotion()Flux.effect(s.owner,function()local enabled=
continuousMotion()if enabled~=last then last=enabled refresh()end end)end end
local function loop(s:Scope__DARKLUA_TYPE_E,seconds:number,apply:(number)->()):(
()->(),()->())local clock=Flux.create(s.owner,'NumberValue',nil,function(v:
NumberValue)v.Value=0 end)local current:Tween?=nil local function stop()if
current then current:Cancel()current:Destroy()current=nil end end s.owner:Give(
stop)s.owner:Give(clock.Changed:Connect(function()if current then apply(clock.
Value)end end))return function()stop()clock.Value=0 local tween=game:GetService(
'TweenService'):Create(clock,TweenInfo.new(seconds,Enum.EasingStyle.Linear,Enum.
EasingDirection.Out,-1),{Value=1})current=tween tween:Play()end,stop end local
function ease(x:number):number local t=math.clamp(x,0,1)return t*t*(3-2*t)end
local function progress(parent:Scope__DARKLUA_TYPE_E,o:
ProgressOptions__DARKLUA_TYPE_bh)local s=UI.row(parent,o.Title,60,o.Icon,o.
Description)local host=UI.frame(s,s.host,'ProgressBar',UDim2.new())UI.trailing(s
,host)local lane=UI.frame(s,host,'ProgressLane',UDim2.new(1,-52,0,3))lane.
Position=UDim2.new(0,0,0.5,-1)lane.ClipsDescendants=true local track=UI.frame(s,
lane,'ProgressTrack',UDim2.new(1,0,0,1))track.Position=UDim2.fromOffset(0,1)
track.BackgroundTransparency=0 UI.round(s,track,'Pill')local second=UI.frame(s,
lane,'ProgressTrail',UDim2.new(0.6,0,1,0))second.BackgroundTransparency=0 UI.
round(s,second,'Pill')local fill=UI.frame(s,lane,'ProgressFill',UDim2.fromScale(
0,1))fill.BackgroundTransparency=0 UI.round(s,fill,'Pill')local label=UI.label(s
,host,'',true,'Percent')label.Size=UDim2.new(0,48,1,0)label.Position=UDim2.new(1
,-48,0,0)label.TextXAlignment=Enum.TextXAlignment.Right local state,setState=
Flux.signal(o.State or'Normal'::ProgressState__DARKLUA_TYPE_bg)UI.paint(s,
function(p)track.BackgroundColor3=p.SliderTrack fill.BackgroundColor3=if state()
=='Paused'then p.StatusWarning elseif state()=='Error'then p.StatusError else p.
AccentFillDefault second.BackgroundColor3=fill.BackgroundColor3 end)local value=
0 local indeterminate=o.Indeterminate==true local startSlide,stopSlide=loop(s,2,
function(t)fill.Position=UDim2.fromScale(-0.4+1.4*ease(t/0.75),0)second.Position
=UDim2.fromScale(-0.6+1.6*ease((t-0.375)/0.625),0)end)local move=UI.transition(s
.owner,0,function(t)if not indeterminate then fill.Position=UDim2.new()fill.Size
=UDim2.fromScale(t,1)fill.Visible=t>0 end end,true,s.ctx.motion)local function
applyMode(isIndeterminate:boolean)indeterminate=isIndeterminate label.Visible=
not indeterminate lane.Size=UDim2.new(1,if indeterminate then 0 else-52,0,3)
track.Visible=not indeterminate second.Visible=false stopSlide()if indeterminate
then fill.Visible=true if state()~='Normal'then fill.Position=UDim2.new()fill.
Size=UDim2.fromScale(1,1)return end fill.Size=UDim2.fromScale(0.4,1)if s.ctx.
motion and s.ctx.motion()~='Full'then fill.Position=UDim2.fromScale(0.3,0)return
end fill.Position=UDim2.fromScale(-0.4,0)second.Position=UDim2.fromScale(-0.6,0)
second.Visible=true startSlide()else label.Text=tostring(math.round(value))..'%'
move(value/100,0)end end local function set(v:number,snap:boolean)if v~=v or s.
owner:IsDestroyed()then return end value=math.clamp(v,0,100)label.Text=tostring(
math.round(value))..'%'if not indeterminate then move(value/100,if snap then 0
else Theme.Motion.Slide)end end if o.Default then value=math.clamp(if o.Default
==o.Default then o.Default else 0,0,100)end applyMode(indeterminate)watchMotion(
s,function()if indeterminate then applyMode(true)end end)return{SetState=
function(_:unknown,v:ProgressState__DARKLUA_TYPE_bg)if not s.owner:IsDestroyed()
then setState(v)applyMode(indeterminate)end end,GetValue=function(_:unknown)
return value end,SetValue=function(_,v:number)set(v,false)end,IsIndeterminate=
function(_:unknown)return indeterminate end,SetIndeterminate=function(_,active:
boolean)if not s.owner:IsDestroyed()and indeterminate~=active then applyMode(
active)end end,Destroy=function(_:unknown)s.owner:Destroy()end}end local
function rating(parent:Scope__DARKLUA_TYPE_E,o:RatingOptions__DARKLUA_TYPE_bj)
local s=UI.row(parent,o.Title,60,o.Icon,o.Description)local host=UI.frame(s,s.
host,'Rating',UDim2.new())UI.trailing(s,host,function()return 112 end)local
initial=o.Default or 0 local read,write=Flux.signal(if initial==initial then
math.clamp(math.round(initial),0,5)else 0)local preview,point=Flux.signal(0)
local function set(v:number)if s.owner:IsDestroyed()or v~=v then return end v=
math.clamp(math.round(v),0,5)if read()==v then return end write(v)if o.Callback
then o.Callback(v)end end for i=1,5 do local b=UI.plainButton(s,host,'Star'..i,
UDim2.new(0,24,1,0))b.Position=UDim2.fromOffset((i-1)*24-4,0)local function star
(filled:boolean)local icon=UI.glyph(s,b,if filled then'starFilled'else'star',0,0
,function(p)return if filled then p.AccentFillDefault else p.TextSecondary end,
16)icon.AnchorPoint=Vector2.new(0.5,0.5)icon.Position=UDim2.fromScale(0.5,0.5)
return icon end local empty,full=star(false),star(true)Flux.effect(s.owner,
function()local count=if preview()>0 then preview()else read()empty.Visible=i>
count full.Visible=i<=count end)s.owner:Give(b.MouseEnter:Connect(function()
point(i)end))s.owner:Give(b.MouseLeave:Connect(function()if preview()==i then
point(0)end end))s.owner:Give(b.Activated:Connect(function()point(0)set(if read(
)==i then 0 else i)end))end return{GetValue=function(_:unknown)return read()end,
SetValue=function(_,v:number)set(v)end,Destroy=function(_:unknown)s.owner:
Destroy()end}end local ARC_END=0.96 local function progressRing(parent:
Scope__DARKLUA_TYPE_E,o:RingOptions__DARKLUA_TYPE_bi)local s=UI.row(parent,o.
Title,60,o.Icon,o.Description,true)local host=UI.frame(s,s.host,'ProgressRing',
UDim2.fromOffset(80,32))host.AnchorPoint=Vector2.new(1,0.5)host.Position=UDim2.
new(1,-16,0.5,0)local label=UI.label(s,host,'',true,'RingPercent')label.Size=
UDim2.fromOffset(44,32)label.TextXAlignment=Enum.TextXAlignment.Right local
spinner=UI.frame(s,host,'RingSpinner',UDim2.fromOffset(32,32))spinner.
AnchorPoint=Vector2.new(1,0.5)spinner.Position=UDim2.fromScale(1,0.5)local
useConical=UI.hasInnerStroke and UI.hasConicalGradient local render:(number)->()
if useConical then local arc=UI.frame(s,spinner,'ConicalArc',UDim2.fromOffset(32
,32))arc.AnchorPoint=Vector2.new(0.5,0.5)arc.Position=UDim2.fromScale(0.5,0.5)UI
.round(s,arc,'Pill')local stroke=Flux.create(s.owner,'UIStroke',arc,function(st:
UIStroke)st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border st.Thickness=4(st::any).
BorderStrokePosition=(Enum::any).BorderStrokePosition.Inner end)local grad:any=
Flux.create(s.owner,'UIGradient',stroke,function(g:any)UI.configureConical(g)g.
Rotation=-90 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
NumberSequenceKeypoint.new(ARC_END-0.01,0),NumberSequenceKeypoint.new(ARC_END+
0.01,1),NumberSequenceKeypoint.new(1,1)})end)UI.paint(s,function(p)stroke.Color=
p.AccentFillDefault end)render=function(ratio:number)local clamped=math.clamp(
ratio,0,1)arc.Visible=clamped>0 if clamped>=1 then grad.Enabled=false elseif
clamped>0 then grad.Enabled=true grad.Scale=math.max(0.001,clamped/ARC_END)end
end else local function half(name:string,right:boolean):UIGradient local clip=UI
.frame(s,spinner,name..'Clip',UDim2.fromScale(0.5,1))clip.Position=UDim2.
fromScale(if right then 0.5 else 0,0)clip.ClipsDescendants=true local arc=UI.
frame(s,clip,name..'Arc',UDim2.fromOffset(24,24))arc.Position=UDim2.fromOffset(
if right then-12 else 4,4)UI.round(s,arc,'Pill')local stroke=Flux.create(s.owner
,'UIStroke',arc,function(st:UIStroke)st.ApplyStrokeMode=Enum.ApplyStrokeMode.
Border st.Thickness=4 end)local grad=Flux.create(s.owner,'UIGradient',stroke,
function(g:UIGradient)g.Transparency=if right then NumberSequence.new({
NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.499,0),
NumberSequenceKeypoint.new(0.501,1),NumberSequenceKeypoint.new(1,1)})else
NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(
0.499,1),NumberSequenceKeypoint.new(0.501,0),NumberSequenceKeypoint.new(1,0)})
end)UI.paint(s,function(p)stroke.Color=p.AccentFillDefault end)return grad end
local rightGrad=half('Right',true)local leftGrad=half('Left',false)render=
function(ratio:number)local clamped=math.clamp(ratio,0,1)local deg=clamped*360
rightGrad.Rotation=math.min(180,deg)leftGrad.Rotation=math.max(0,deg-180)end end
local value=0 local indeterminate=o.Indeterminate==true local startSpin,stopSpin
=loop(s,2,function(t)spinner.Rotation=900*t render(math.max(0.01,0.5*ease(1-math
.abs(2*t-1))))end)local move=UI.transition(s.owner,0,function(t)if not
indeterminate then render(t)end end,true,s.ctx.motion)local function applyMode(
isIndeterminate:boolean)indeterminate=isIndeterminate label.Visible=not
indeterminate stopSpin()if indeterminate then spinner.Rotation=0 render(0.28)if
s.ctx.motion and s.ctx.motion()~='Full'then return end startSpin()else spinner.
Rotation=0 label.Text=tostring(math.round(value))..'%'move(value/100,0)end end
local function set(v:number,snap:boolean)if v~=v or s.owner:IsDestroyed()then
return end value=math.clamp(v,0,100)label.Text=tostring(math.round(value))..'%'
if not indeterminate then move(value/100,if snap then 0 else Theme.Motion.Slide)
end end local hasDesc=o.Description~=nil and o.Description~=''local function
alignInline()local w=s.host.AbsoluteSize.X/s.ctx.scale()host.Position=if hasDesc
and w>0 and w<350 then UDim2.new(1,-16,0,29)else UDim2.new(1,-16,0.5,0)end
alignInline()s.owner:Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):
Connect(alignInline))if o.Default then value=math.clamp(if o.Default==o.Default
then o.Default else 0,0,100)end applyMode(indeterminate)watchMotion(s,function()
if indeterminate then applyMode(true)end end)return{GetValue=function(_:unknown)
return value end,SetValue=function(_,v:number)set(v,false)end,IsIndeterminate=
function(_:unknown)return indeterminate end,SetIndeterminate=function(_,active:
boolean)if not s.owner:IsDestroyed()and indeterminate~=active then applyMode(
active)end end,Destroy=function(_:unknown)s.owner:Destroy()end}end return table.
freeze({progress=progress,rating=rating,progressRing=progressRing})end function
__DARKLUA_BUNDLE_MODULES.Q():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.Q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Q=v end
return v.c end end do local function __modImpl()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Flux=__DARKLUA_BUNDLE_MODULES.h()local
function finite(v:number):boolean return v==v and math.abs(v)<math.huge end
local function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bk)local
step=o.Step or 1 local lo,hi=o.Min,o.Max assert(finite(lo)and finite(hi)and lo<
hi and finite(step)and step>0,
[[NumberBox requires finite ascending limits and a positive step]])if o.Integer
then assert(lo%1==0 and hi%1==0 and step%1==0,
'Integer mode requires whole limits and step')end local function normalize(v:
number)return math.clamp(if o.Integer then math.round(v)else v,lo,hi)end local
initial=o.Default or lo assert(finite(initial),
'NumberBox requires a finite default')local s=UI.row(parent,o.Title,60,o.Icon,o.
Description)local box,shell=UI.field(s,s.host,'')UI.trailing(s,shell,function(
maxW:number,narrow:boolean)return if narrow then maxW else 164 end)box.Size=
UDim2.new(1,-76,1,0)local read,write=Flux.signal(normalize(initial))local
function set(v:number)if s.owner:IsDestroyed()then return end local value=if
finite(v)then normalize(v)else read()box.Text=tostring(value)if value==read()
then return end write(value)if o.Callback then o.Callback(value)end end set(
read())s.owner:Give(box.FocusLost:Connect(function()set(tonumber(box.Text)or
read())end))local function spin(up:boolean)local draft=tonumber(box.Text)local
value=if draft and finite(draft)then normalize(draft)else read()set(tonumber(
string.format('%.14g',value+(if up then step else-step)))or read())end s.owner:
Give(box.InputBegan:Connect(function(key)if box:IsFocused()and(key.KeyCode==Enum
.KeyCode.Up or key.KeyCode==Enum.KeyCode.Down)then spin(key.KeyCode==Enum.
KeyCode.Up)end end))for _,up in{true,false}do local b=UI.ghostButton(s,shell,if
up then'Increment'else'Decrement',UDim2.new(0,32,1,-8))b.AnchorPoint=Vector2.
new(0,0.5)b.Position=UDim2.new(1,if up then-72 else-36,0.5,0)local function
enabled()return if up then read()<hi else read()>lo end local arrow=UI.glyph(s,b
,if up then'up'else'down',0,0,function(p)return if enabled()then p.TextSecondary
else p.TextDisabled end,12)arrow.AnchorPoint=Vector2.new(0.5,0.5)arrow.Position=
UDim2.fromScale(0.5,0.5)UI.tooltip(s,b,if up then'Increase'else'Decrease')Flux.
effect(s.owner,function()b.Interactable=enabled()end)s.owner:Give(b.Activated:
Connect(function()if enabled()then spin(up)end end))end return{GetValue=function
(_:unknown)return read()end,SetValue=function(_,v:number)set(v)end,Destroy=
function(_:unknown)s.owner:Destroy()end}end return table.freeze({new=new})end
function __DARKLUA_BUNDLE_MODULES.R():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.R if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.R=v end return v.c end end do local function
__modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local function
xAlign(mode:Alignment__DARKLUA_TYPE_bl?):Enum.TextXAlignment return if mode==
'Center'then Enum.TextXAlignment.Center elseif mode=='Right'then Enum.
TextXAlignment.Right else Enum.TextXAlignment.Left end local PADDING=14 local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bm)local s=UI.
row(parent,o.Title,0)local glyph=UI.icon(s,s.host,o.Icon,18,15,nil,20)local
inner=UI.frame(s,s.host,'Text',UDim2.new(1,-66,0,0))inner.Position=UDim2.
fromOffset(if glyph then 58 else 16,PADDING)local align=xAlign(o.Alignment)local
title=UI.label(s,inner,o.Title,false)title.FontFace=Theme.Typography.
SemiBoldFace title.RichText=o.RichText==true title.TextXAlignment=align title.
TextWrapped=true title.TextTruncate=Enum.TextTruncate.None local desc=UI.label(s
,inner,o.Description or'',true)desc.RichText=o.RichText==true desc.
TextXAlignment=align desc.TextWrapped=true desc.TextTruncate=Enum.TextTruncate.
None local readTitle,writeTitle=Flux.signal(o.Title)local readDesc,writeDesc=
Flux.signal(o.Description or'')local function measure(label:TextLabel,width:
number):number local ok,bounds=pcall(function()return UI.measure(label.Text,
label.TextSize,label.FontFace,Vector2.new(width,10000))end)return if ok then
math.max(20,math.ceil(bounds.Y)+2)else 20 end local function layout()local w=s.
host.AbsoluteSize.X/s.ctx.scale()if w<=0 then return end local showIcon=glyph~=
nil and w>=235 local iconX,left=UI.columns(w,showIcon)if glyph then glyph.
Visible=showIcon glyph.Position=UDim2.fromOffset(iconX,PADDING+1)end local width
=math.max(1,math.floor(w-left-16))inner.Position=UDim2.fromOffset(left,PADDING)
inner.Size=UDim2.fromOffset(width,0)local titleH=measure(title,width)title.Size=
UDim2.fromOffset(width,titleH)title.Position=UDim2.new()local y=titleH local
text=readDesc()desc.Visible=text~=''if text~=''then local descH=measure(desc,
width)desc.Size=UDim2.fromOffset(width,descH)desc.Position=UDim2.fromOffset(0,y+
2)y+=2+descH end s.host.Size=UDim2.new(1,0,0,y+2*PADDING-2)end Flux.effect(s.
owner,function()title.Text=readTitle()desc.Text=readDesc()layout()end)s.owner:
Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout))return{
SetTitle=function(_,value:string)writeTitle(value)end,SetDesc=function(_,value:
string)writeDesc(value)end,Destroy=function(_self:unknown)s.owner:Destroy()end}
end local function divider(parent:Scope__DARKLUA_TYPE_E,o:
DividerOptions__DARKLUA_TYPE_bn?):Handle__DARKLUA_TYPE_F&{SetTitle:((unknown,
string)->())?}local cfg:DividerOptions__DARKLUA_TYPE_bn=o or{}local hasTitle=cfg
.Title~=nil and cfg.Title~=''local s=UI.row(parent,cfg.Title or'Rule',0,nil,nil,
nil,nil,true)s.host.Size=UDim2.new(1,0,0,if hasTitle then 34 else 13)if hasTitle
then local align=cfg.Alignment or'Left'local lbl=UI.label(s,s.host,cfg.Title::
string,true,'DividerTitle')lbl.FontFace=Theme.Typography.SemiBoldFace lbl.
TextSize=Theme.Typography.CaptionSize lbl.RichText=cfg.RichText==true lbl.
TextXAlignment=xAlign(align)local inset=if parent.cards then 0 else 16 lbl.
Position=UDim2.fromOffset(inset,7)lbl.Size=UDim2.new(1,-2*inset,0,20)return{
SetTitle=function(_,value:string)lbl.Text=value end,Destroy=function(_self:
unknown)s.owner:Destroy()end}end local rule=UI.frame(s,s.host,'RuleLine',UDim2.
new(1,0,1,0))rule.BackgroundTransparency=0 rule.ZIndex=0 local separate=parent.
cards==true if separate then rule.AnchorPoint=Vector2.new(0,0.5)rule.Position=
UDim2.fromScale(0,0.5)end UI.paint(s,function(p)rule.BackgroundColor3=if
separate then p.Divider else p.LayerFillAlt if separate then rule.Size=UDim2.
fromScale(1,Theme.StrokeWidth/s.ctx.scale()/13)end end)return{Destroy=function(
_self:unknown)s.owner:Destroy()end}end return table.freeze({new=new,divider=
divider})end function __DARKLUA_BUNDLE_MODULES.S():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.S if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.S=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bo)local s=UI.row(parent,o.Label
or o.Title,if o.Label then 60 else 0,o.Icon,o.Description)if not o.Label then s.
host.Size=UDim2.new(1,0,0,UI.controlHeight()+20)end local b=UI.button(s,s.host,o
.Title,o.Style=='Accent')b.Position=UDim2.fromOffset(12,10)b.Size=UDim2.new(1,-
24,0,UI.controlHeight())if o.Label then UI.trailing(s,b,function()return math.
max(64,UI.textWidth(o.Title)+24)end)end s.owner:Give(b.Activated:Connect(
function()if o.Callback then o.Callback(b)end end))return{Destroy=function(_self
:unknown)s.owner:Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.T():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.T if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.T=v end
return v.c end end do local function __modImpl()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Toggle=__DARKLUA_BUNDLE_MODULES.s()local input
=game:GetService('UserInputService')local THUMB_INSET=9 local function track(s:
Scope__DARKLUA_TYPE_E,host:GuiObject,o:Options__DARKLUA_TYPE_bp,inline:boolean?,
extra:TrackExtra__DARKLUA_TYPE_bq?)local min,max=o.Min,o.Max local digits=math.
clamp(math.floor(o.Rounding or 0),0,6)local scale=10^digits local read:()->
number local write:(number)->()local function normalize(n:number):number if n~=n
then return min elseif n<=min then return min elseif n>=max then return max end
local rounded=math.clamp(math.round(n*scale)/scale,min,max)return if rounded==0
then 0 else rounded end read,write=Flux.signal(normalize(o.Default or min))if
not inline then local label=UI.label(s,host,o.Title,false)label.Size=UDim2.new(1
,-64,0,20)end local function set(n:number,silent:boolean?)if n~=n then return
end local value=normalize(n)if value==read()or s.owner:IsDestroyed()then return
end write(value)if not silent and o.Callback then o.Callback(value)end end local
display=UI.sliderNumber(s,host,'SliderNumber',digits,read,function(value)set(
value)end,if extra then extra.active else nil)local fmt='%.'..digits..'f'local
function measure(n:number)return UI.measure(string.format(fmt,n),Theme.
Typography.CaptionSize,Theme.Typography.Body,Vector2.new(1000,34)).X end local
width=if inline then math.clamp(math.ceil(math.max(measure(min),measure(max)))+
12,44,104)else 60 display.Size=UDim2.fromOffset(width,if inline then 30 else 20)
display.Position=UDim2.new(1,-width,0,if inline then 2 else 0)local hit=UI.
frame(s,host,'Drag',UDim2.new(1,if inline then-width-4 else 0,0,32))hit.Position
=UDim2.fromOffset(0,if inline then 1 else 20)hit.Active=true local barH=if extra
and extra.trackHeight then extra.trackHeight else 4 local bar=UI.frame(s,hit,
'Track',UDim2.new(1,-4,0,barH))bar.AnchorPoint=Vector2.new(0,0.5)bar.Position=
UDim2.new(0,2,0.5,0)bar.BackgroundTransparency=0 UI.round(s,bar,'Pill')local
fill=UI.frame(s,bar,'Fill',UDim2.fromScale(0,1))fill.BackgroundTransparency=if
extra and extra.hideFill then 1 else 0 UI.round(s,fill,'Pill')local thumb=UI.
frame(s,bar,'Thumb',UDim2.fromOffset(22,22))thumb.AnchorPoint=Vector2.new(0.5,
0.5)thumb.ZIndex=2 UI.thumbShadow(s,thumb)local thumbStroke=UI.surface(s,thumb,
'Pill')local dot=UI.frame(s,thumb,'Dot',UDim2.fromOffset(10,10))dot.AnchorPoint=
Vector2.new(0.5,0.5)dot.Position=UDim2.fromScale(0.5,0.5)dot.
BackgroundTransparency=0 UI.round(s,dot,'Pill')local barGradient:UIGradient?=nil
local barStroke:UIStroke?=nil local dotStroke:UIStroke?=nil if extra and extra.
gradient then local grad=Flux.create(s.owner,'UIGradient',bar,function(g:
UIGradient)g.Name='TrackGradient'end)barGradient=grad barStroke=UI.hairline(s.
owner,bar,s.ctx.scale)dotStroke=UI.hairline(s.owner,dot,s.ctx.scale)extra.
gradient(ColorSequence.new(Color3.new(1,1,1)))end UI.paint(s,function(p)if extra
and extra.active and not extra.active()then p=Theme.disabled(p)end bar.
BackgroundColor3=if barGradient then Color3.new(1,1,1)else p.SliderTrack if
barStroke then barStroke.Color=p.StrokeDefault barStroke.Transparency=if p.
IsDark then 0.45 else 0.15 end if dotStroke then dotStroke.Color=p.StrokeDefault
dotStroke.Transparency=if p.IsDark then 0.55 else 0.3 end fill.BackgroundColor3=
if p.AccentFillDefault==p.CardFillDefault then p.SliderTrack else p.
AccentFillDefault dot.BackgroundColor3=p.AccentFillDefault thumb.
BackgroundColor3=p.ControlSolid thumbStroke.Color=p.StrokeDefault thumbStroke.
Transparency=if p.IsDark then 0 else 0.45 end)local tip:TextLabel?=nil local
scroll=if inline then host:FindFirstAncestorWhichIsA('ScrollingFrame')else nil
if inline then local bubble=UI.label(s,thumb,'',false,'SliderValue')bubble.
TextXAlignment=Enum.TextXAlignment.Center bubble.TextSize=Theme.Typography.
CaptionSize bubble.AnchorPoint=Vector2.new(0.5,1)bubble.Position=UDim2.new(0.5,0
,0,-6)bubble.ZIndex=4 bubble.Visible=false local tipStroke=UI.surface(s,bubble,
Theme.Radius.Control)UI.tooltipShadow(s,bubble)UI.paint(s,function(p)UI.
paintFlyout(p,bubble,tipStroke)end)tip=bubble end local zoom=UI.tween(s,dot)
local hover=false local drag:InputObject?=nil local function positionTip()if not
tip or not drag then return end local f=s.ctx.scale()local below=scroll and
thumb.AbsolutePosition.Y-scroll.AbsolutePosition.Y<36*f local shift=0 if scroll
and scroll.AbsoluteSize and scroll.AbsoluteSize.X>0 then local half=tip.Size.X.
Offset*0.5 local center=(thumb.AbsolutePosition.X+thumb.AbsoluteSize.X*0.5-
scroll.AbsolutePosition.X)/f local right=scroll.AbsoluteSize.X/f if center-half<
4 then shift=math.ceil(4-(center-half))elseif center+half>right-4 then shift=-
math.ceil(center+half-(right-4))end end tip.AnchorPoint=Vector2.new(0.5,if below
then 0 else 1)tip.Position=if below then UDim2.new(0.5,shift,1,6)else UDim2.new(
0.5,shift,0,-6)end local function updateDot()if tip then tip.Visible=drag~=nil
positionTip()end local target=if drag then 8 elseif hover then 14 else 10 zoom({
Size=UDim2.fromOffset(target,target)},if drag then Theme.Motion.Press else Theme
.Motion.Control)end s.owner:Give(hit.MouseEnter:Connect(function()hover=true
updateDot()end))s.owner:Give(hit.MouseLeave:Connect(function()hover=false
updateDot()end))Flux.effect(s.owner,function()local value=read()local span=max-
min local ratio=if span>0 then(value-min)/span else 0 local inset=THUMB_INSET*(1
-2*ratio)fill.Size=UDim2.new(ratio,inset,1,0)thumb.Position=UDim2.new(ratio,
inset,0.5,0)if tip then tip.Text=string.format(fmt,value)local bounds=UI.
measure(tip.Text,tip.TextSize,tip.FontFace,Vector2.new(1000,28))tip.Size=UDim2.
fromOffset(math.max(36,math.ceil(bounds.X)+18),28)positionTip()end end)local
function move(key:InputObject)local inset=THUMB_INSET*s.ctx.scale()local travel=
bar.AbsoluteSize.X-inset*2 if travel>0 then set(min+(max-min)*(key.Position.X-
bar.AbsolutePosition.X-inset)/travel)end end s.owner:Give(hit.InputBegan:
Connect(function(key)if not drag and(key.UserInputType==Enum.UserInputType.Touch
or key.UserInputType==Enum.UserInputType.MouseButton1)then drag=key updateDot()
move(key)end end))s.owner:Give(input.InputChanged:Connect(function(key)local d=
drag if d and(key==d or(d.UserInputType==Enum.UserInputType.MouseButton1 and key
.UserInputType==Enum.UserInputType.MouseMovement))then move(key)end end))s.owner
:Give(input.InputEnded:Connect(function(key)local d=drag if not d then return
end if key==d or(d.UserInputType==Enum.UserInputType.MouseButton1 and key.
UserInputType==Enum.UserInputType.MouseButton1)then drag=nil updateDot()end end)
)s.owner:Give(input.WindowFocusReleased:Connect(function()drag=nil updateDot()
end))UI.onDisabled(s,function()drag,hover=nil,false updateDot()end)return{
SetValue=function(_,v:number,silent:boolean?)set(v,silent)end,GetValue=function(
_self:unknown)return read()end,SetGradient=function(_self:unknown,seq:
ColorSequence)if barGradient then barGradient.Color=seq end end,
SetTrackTransparency=function(_self:unknown,seq:NumberSequence)if barGradient
then barGradient.Transparency=seq end end,GetTrack=function(_self:unknown):Frame
return bar end,SetDotColor=function(_self:unknown,color:Color3)dot.
BackgroundColor3=color end,Destroy=function(_self:unknown)s.owner:Destroy()end}
end local function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bp)
assert(o.Max>o.Min,'Slider Max must exceed Min')local options=o.Switch local
beside=if options then Toggle.room else nil local s=UI.row(parent,o.Title,60,o.
Icon,o.Description,nil,nil,nil,beside)local host=UI.frame(s,s.host,'Slider',
UDim2.fromOffset(0,0))UI.trailing(s,host,nil,nil,beside)local control=if options
then Toggle.beside(s,options)else nil return Toggle.withSwitch(track(s,host,o,
true,{active=if control then control.read else nil}),control)end return table.
freeze({new=new,track=track})end function __DARKLUA_BUNDLE_MODULES.U():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.U if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.U=v end return v.c end end do local
function __modImpl()local Flux=__DARKLUA_BUNDLE_MODULES.h()local Theme=
__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local function
new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_br)local s=UI.row(
parent,o.Title,60,o.Icon,o.Description)local box,shell=UI.field(s,s.host,o.
Placeholder or'',nil,true)UI.trailing(s,shell)local function valid(text:string)
return not o.Numeric or text==''or(string.match(text,'^%-?%d*%.?%d*$')~=nil and
tonumber(text)~=nil)end local value=if valid(o.Default or'')then o.Default or''
else''local draft=value box.Text=value local function commit(text:string)if text
==value then return end value=text if o.Callback then o.Callback(text)end end s.
owner:Give(box:GetPropertyChangedSignal('Text'):Connect(function()local text=box
.Text if o.Numeric and not string.match(text,'^%-?%d*%.?%d*$')then box.Text=
draft return end draft=text if not o.Finished and valid(text)then commit(text)
end end))s.owner:Give(box.FocusLost:Connect(function()if valid(box.Text)then
commit(box.Text)else draft=value box.Text=value end end))return{SetValue=
function(_,text:string)if valid(text)then draft=text box.Text=text commit(text)
end end,GetValue=function(_self:unknown)return value end,Destroy=function(_self:
unknown)s.owner:Destroy()end}end local function password(parent:
Scope__DARKLUA_TYPE_E,o:PasswordOptions__DARKLUA_TYPE_bs)local s=UI.row(parent,o
.Title,60,o.Icon,o.Description)local box,shell=UI.field(s,s.host,o.Placeholder
or'Enter password')UI.trailing(s,shell)box.Size=UDim2.new(1,-36,1,0)local mask=
UI.frame(s,shell,'Mask',UDim2.new(1,-45,1,0))mask.Position=UDim2.fromOffset(11,0
)mask.ClipsDescendants=true local maskLabel=UI.label(s,mask,'',false,'MaskLabel'
)maskLabel.Size=UDim2.fromScale(1,1)maskLabel.TextTruncate=Enum.TextTruncate.
None maskLabel.Font=Enum.Font.SourceSans maskLabel.TextSize=34 local revealBtn=
UI.ghostButton(s,shell,'RevealPassword',UDim2.fromOffset(30,24))revealBtn.
AnchorPoint=Vector2.new(1,0.5)revealBtn.Position=UDim2.new(1,-4,0.5,0)revealBtn.
ZIndex=2 local eyeShow=UI.glyph(s,revealBtn,'eye',7,4,function(p)return p.
TextSecondary end,16)local eyeHide=UI.glyph(s,revealBtn,'eyeOff',7,4,function(p)
return p.TextSecondary end,16)local value=o.Default or''local revealed,
setRevealed=Flux.signal(false)UI.tooltip(s,revealBtn,function()return if
revealed()then'Hide password'else'Show password'end)local textSig,setTextSig=
Flux.signal(value)box.Text=value local bullet=utf8.char(0x2022)Flux.effect(s.
owner,function()local show=revealed()local current=textSig()local count=utf8.
len(current)or#current box.TextTransparency=if show or current==''then 0 else 1
maskLabel.Visible=not show and current~=''maskLabel.Text=string.rep(bullet,count
)eyeShow.Visible=not show eyeHide.Visible=show end)local function commit(text:
string)if text==value then return end value=text if o.Callback then o.Callback(
text)end end s.owner:Give(box:GetPropertyChangedSignal('Text'):Connect(function(
)setTextSig(box.Text)if not o.Finished then commit(box.Text)end end))s.owner:
Give(box.FocusLost:Connect(function()commit(box.Text)end))s.owner:Give(revealBtn
.Activated:Connect(function()setRevealed(not revealed())end))return{SetValue=
function(_,text:string)box.Text=text setTextSig(text)commit(text)end,GetValue=
function(_self:unknown)return value end,SetRevealed=function(_,show:boolean)if
not s.owner:IsDestroyed()then setRevealed(show)end end,IsRevealed=function(_:
unknown)return revealed()end,Destroy=function(_self:unknown)s.owner:Destroy()end
}end local function textArea(parent:Scope__DARKLUA_TYPE_E,o:
TextAreaOptions__DARKLUA_TYPE_bt)local s=UI.row(parent,o.Title,0)s.host.
AutomaticSize=Enum.AutomaticSize.Y local body=UI.frame(s,s.host,'TextArea',UDim2
.new(1,0,0,0))body.AutomaticSize=Enum.AutomaticSize.Y UI.list(s,body,6)Flux.
create(s.owner,'UIPadding',body,function(p:UIPadding)p.PaddingLeft=UDim.new(0,16
)p.PaddingRight=UDim.new(0,16)p.PaddingTop=UDim.new(0,12)p.PaddingBottom=UDim.
new(0,12)end)local header=UI.frame(s,body,'TextAreaHeader',UDim2.new(1,0,0,20))
header.LayoutOrder=0 local titleLbl=UI.label(s,header,o.Title,false)titleLbl.
FontFace=Theme.Typography.SemiBoldFace titleLbl.Size=UDim2.new(1,if o.MaxLength
then-76 else 0,1,0)local counter:TextLabel?=nil if o.MaxLength then local c=UI.
label(s,header,'',true,'CharCount')c.TextXAlignment=Enum.TextXAlignment.Right c.
AnchorPoint=Vector2.new(1,0)c.Position=UDim2.fromScale(1,0)c.Size=UDim2.
fromOffset(72,20)counter=c local function layoutHeader()local rawW=if header.
AbsoluteSize then header.AbsoluteSize.X/s.ctx.scale()else 0 if rawW>0 and rawW<
210 then header.Size=UDim2.new(1,0,0,38)titleLbl.Size=UDim2.new(1,0,0,20)c.
AnchorPoint=Vector2.new(0,0)c.Position=UDim2.fromOffset(0,20)c.Size=UDim2.new(1,
0,0,18)c.TextXAlignment=Enum.TextXAlignment.Left else header.Size=UDim2.new(1,0,
0,20)titleLbl.Size=UDim2.new(1,-76,1,0)c.AnchorPoint=Vector2.new(1,0)c.Position=
UDim2.fromScale(1,0)c.Size=UDim2.fromOffset(72,20)c.TextXAlignment=Enum.
TextXAlignment.Right end end layoutHeader()s.owner:Give(header:
GetPropertyChangedSignal('AbsoluteSize'):Connect(layoutHeader))end if o.
Description and o.Description~=''then local desc=UI.label(s,body,o.Description,
true)desc.LayoutOrder=1 UI.wrap(desc)end local h=math.max(56,o.Height or 92)
local shell=UI.frame(s,body,'TextAreaShell',UDim2.new(1,0,0,h))shell.LayoutOrder
=2 UI.surface(s,shell,Theme.Radius.Control)local box=Flux.create(s.owner,
'TextBox',shell,function(b:TextBox)b.Name='Input'b.BackgroundTransparency=1 b.
Text=''b.PlaceholderText=o.Placeholder or''b.ClearTextOnFocus=false b.MultiLine=
true b.TextWrapped=true b.Font=Theme.Typography.Body b.FontFace=Theme.Typography
.BodyFace b.TextSize=Theme.Typography.BodySize b.TextXAlignment=Enum.
TextXAlignment.Left b.TextYAlignment=Enum.TextYAlignment.Top b.Size=UDim2.
fromScale(1,1)b.BorderSizePixel=0 b.ClipsDescendants=true end)Flux.create(s.
owner,'UIPadding',box,function(p:UIPadding)p.PaddingLeft=UDim.new(0,11)p.
PaddingRight=UDim.new(0,10)p.PaddingTop=UDim.new(0,8)p.PaddingBottom=UDim.new(0,
8)end)local underline=UI.underline(s,shell)local tint,cancelTint=UI.tween(s,
shell)local focused,hover=false,false UI.onDisabled(s,function()hover=false end)
local function clampLen(text:string):string local limit=o.MaxLength if not limit
then return text end local len=utf8.len(text)if len and len>limit then local
bytePos=utf8.offset(text,limit+1)return if bytePos then text:sub(1,bytePos-1)
else text end return text end local value=clampLen(o.Default or'')box.Text=value
local function updateCounter(text:string)if counter and o.MaxLength then local
count=utf8.len(text)or#text counter.Text=tostring(count)..' / '..tostring(o.
MaxLength)end end updateCounter(value)local function paintFocus(p:typeof(Theme.
Dark),snap:boolean?)local fill=if focused then p.ControlFillFocused elseif hover
then p.ControlFillHover else p.ControlFillDefault if snap then cancelTint()shell
.BackgroundColor3=fill else tint({BackgroundColor3=fill},Theme.Motion.Hover)end
underline(p,focused,UI.isEnabled(s),snap)end local function commit(text:string)
if text==value then return end value=text if o.Callback then o.Callback(text)end
end s.owner:Give(shell.MouseEnter:Connect(function()hover=true paintFocus(UI.
palette(s))end))s.owner:Give(shell.MouseLeave:Connect(function()hover=false
paintFocus(UI.palette(s))end))s.owner:Give(box.Focused:Connect(function()focused
=true paintFocus(UI.palette(s))end))s.owner:Give(box.FocusLost:Connect(function(
)focused=false paintFocus(UI.palette(s))local nextText=clampLen(box.Text)if
nextText~=box.Text then box.Text=nextText end updateCounter(nextText)commit(
nextText)end))s.owner:Give(box:GetPropertyChangedSignal('Text'):Connect(function
()local nextText=clampLen(box.Text)if nextText~=box.Text then box.Text=nextText
return end updateCounter(nextText)if not o.Finished then commit(nextText)end end
))UI.paint(s,function(p)box.TextColor3=p.TextPrimary box.PlaceholderColor3=p.
TextSecondary paintFocus(p,true)end)return{GetValue=function(_:unknown):string
return value end,SetValue=function(_,text:string)if s.owner:IsDestroyed()then
return end local nextText=clampLen(text)box.Text=nextText updateCounter(nextText
)commit(nextText)end,Destroy=function(_:unknown)s.owner:Destroy()end}end return
table.freeze({new=new,password=password,textArea=textArea})end function
__DARKLUA_BUNDLE_MODULES.V():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache.V if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.V=v end
return v.c end end do local function __modImpl()local function parse(text:string
,pretty:boolean?):(string?,string?)local pos=1 local output:{string}={}local
function emit(token:string)if pretty then table.insert(output,token)end end
local function newline(depth:number)if pretty then emit('\n'..string.rep('  ',
depth))end end local function skip()pos=text:find('[^ \t\r\n]',pos)or#text+1 end
local function take(token:string):boolean if text:sub(pos,pos+#token-1)~=token
then return false end pos+=#token emit(token)return true end local function
quoted()local start=pos if text:sub(pos,pos)~='"'then error(
'Expected a quoted key',0)end pos+=1 while true do pos=text:find('[%z\1-\31"\\]'
,pos)or#text+1 local c=text:sub(pos,pos)if c=='"'then emit(text:sub(start,pos))
pos+=1 return end if c~='\\'then error(
'Unclosed string or unescaped control character',0)end pos+=1 if text:sub(pos,
pos)=='u'then if not text:match('^%x%x%x%x',pos+1)then error(
'Invalid Unicode escape',0)end pos+=5 elseif text:match('^["\\/bfnrt]',pos)then
pos+=1 else error('Invalid escape',0)end end end local function digits()local _,
last=text:find('^%d+',pos)if not last then error('Expected digits',0)end emit(
text:sub(pos,last))pos=last+1 end local function value(depth:number)skip()local
c=text:sub(pos,pos)if c=='{'or c=='['then if depth>=64 then error(
'Nesting exceeds 64 levels',0)end local close=if c=='{'then'}'else']'take(c)
skip()if take(close)then return end repeat skip()newline(depth+1)if c=='{'then
quoted()skip()if not take(':')then error("Expected ':'",0)end emit(' ')end
value(depth+1)skip()until not take(',')newline(depth)if not take(close)then
error("Expected ',' or '"..close.."'",0)end elseif c=='"'then quoted()elseif c==
'-'or c:match('%d')then take('-')if not take('0')then digits()end if take('.')
then digits()end if take('e')or take('E')then if not take('+')then take('-')end
digits()end elseif not(take('true')or take('false')or take('null'))then error(
'Expected a JSON value',0)end end local ok,problem=pcall(function()local _,bad=
utf8.len(text)if bad then pos=bad error('Invalid UTF-8',0)end value(0)skip()if
pos<=#text then error('Unexpected trailing text',0)end end)if not ok then local
prefix=text:sub(1,pos-1):gsub('\r\n','\n'):gsub('\r','\n')local _,count=prefix:
gsub('\n','')local tail=prefix:match('[^\n]*$')or''return nil,string.format(
'Line %d, column %d \u{b7} %s',count+1,(utf8.len(tail)or#tail)+1,tostring(
problem))end return if pretty then table.concat(output)else text,nil end local
function tokens(text:string):{Token__DARKLUA_TYPE_bv}local found:{
Token__DARKLUA_TYPE_bv}={}local pos=1 while true do local start=text:find(
'["%-%d%a]',pos)if not start then return found end local last:number=start local
kind:Kind__DARKLUA_TYPE_bu?=nil if text:sub(start,start)=='"'then local at=start
+1 while true do local stop=text:find('["\\\r\n]',at)if not stop then last=#text
break end local c=text:sub(stop,stop)if c=='\\'and not text:find('^[\r\n]',stop+
1)then at=stop+2 else last=if c=='"'then stop elseif c=='\\'then stop else stop-
1 break end end last=math.min(last,#text)kind=if text:find('^[ \t\r\n]*:',last+1
)then'Key'else'String'else local _,wordEnd=text:find('^[%w_%.%+%-]+',start)last=
wordEnd or start local word=text:sub(start,last)if word=='true'or word=='false'
or word=='null'then kind='Keyword'elseif word:find('^%-?%d+$')or word:find(
'^%-?%d+%.%d+$')or word:find('^%-?%d+[eE][%+%-]?%d+$')or word:find(
'^%-?%d+%.%d+[eE][%+%-]?%d+$')then kind='Number'end end if kind then table.
insert(found,{first=start,last=last,kind=kind})end pos=last+1 end end local
entities={['&']='&amp;',['<']='&lt;',['>']='&gt;',['"']='&quot;',["'"]='&apos;'}
local function rich(text:string,colors:{[Kind__DARKLUA_TYPE_bu]:string}?,from:
number?,to:number?):string local output:{string}={}local a,b=from or 0,to or 0
local function plain(first:number,last:number,color:string?)if first>last then
return end local escaped=text:sub(first,last):gsub('[&<>"\']',entities)table.
insert(output,if color then`<font color="{color}">{escaped}</font>`else escaped)
end local function emit(first:number,last:number,color:string?)if a>=b or last<a
or first>=b then plain(first,last,color)return end plain(first,a-1,color)local
escaped=text:sub(math.max(first,a),math.min(last,b-1)):gsub('[&<>"\']',entities)
table.insert(output,`<font transparency="1">{escaped}</font>`)plain(b,last,color
)end local pos=1 if colors then for _,token in tokens(text)do emit(pos,token.
first-1)emit(token.first,token.last,colors[token.kind])pos=token.last+1 end end
emit(pos,#text)return table.concat(output)end return table.freeze({parse=parse,
tokens=tokens,rich=rich})end function __DARKLUA_BUNDLE_MODULES.W():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.W if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.W=v end return v.c end end do local
function __modImpl()local textService=game:GetService('TextService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local JsonText=__DARKLUA_BUNDLE_MODULES.W()local
Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bw)local saved
=o.Default or'{}'local valid,message=JsonText.parse(saved)assert(valid,message)
local s=UI.row(parent,o.Title,0)s.host.AutomaticSize=Enum.AutomaticSize.Y local
body=UI.frame(s,s.host,'JsonEditor',UDim2.new(1,-32,0,0))body.Position=UDim2.
fromOffset(16,0)body.AutomaticSize=Enum.AutomaticSize.Y UI.list(s,body,8)Flux.
create(s.owner,'UIPadding',body,function(p:UIPadding)p.PaddingTop=UDim.new(0,12)
p.PaddingBottom=UDim.new(0,12)end)local title=UI.label(s,body,o.Title,false,
'JsonTitle')title.FontFace=Theme.Typography.SemiBoldFace UI.wrap(title)if o.
Description and o.Description~=''then local desc=UI.label(s,body,o.Description,
true)desc.LayoutOrder=1 UI.wrap(desc)end local box,shell=UI.field(s,body,
'Enter JSON')shell.LayoutOrder=2 local editorH=math.max(96,o.Height or 168)shell
.Size=UDim2.new(1,0,0,editorH)local scroll=Flux.create(s.owner,'ScrollingFrame',
shell,function(f:ScrollingFrame)f.Name='JsonScroll'f.BackgroundTransparency=1 f.
BorderSizePixel=0 f.Position=UDim2.fromOffset(0,7)f.Size=UDim2.new(1,-4,1,-14)f.
CanvasSize=UDim2.new()f.AutomaticCanvasSize=Enum.AutomaticSize.None f.
ScrollingDirection=Enum.ScrollingDirection.Y end)UI.adaptiveScroll(s,scroll,3)
box.Parent=scroll box.MultiLine=true box.Font=Enum.Font.Code box.TextSize=15 box
.TextYAlignment=Enum.TextYAlignment.Top box.TextWrapped=true box.
ClipsDescendants=false box.AutomaticSize=Enum.AutomaticSize.None box.Size=UDim2.
new(1,-4,0,editorH-14)box.Text=saved local function layer(name:string,order:
number):TextLabel local label=UI.label(s,scroll,'',false,name)label.Active=false
label.ZIndex=order label.RichText=true label.Font=box.Font label.TextSize=box.
TextSize label.TextYAlignment=Enum.TextYAlignment.Top label.TextTruncate=Enum.
TextTruncate.None label.TextWrapped=true label.Size=box.Size UI.padText(s,label,
11,7)return label end local mask=layer('JsonMask',2)local colored=layer(
'JsonColors',3)local status=UI.label(s,body,'',true,'JsonStatus')status.
LayoutOrder=3 UI.wrap(status)local actions=UI.frame(s,body,'JsonActions',UDim2.
new(1,0,0,32))actions.LayoutOrder=4 local function button(text:string,index:
number):TextButton local b=UI.button(s,actions,'Json'..text,index==2,2,2)b.Text=
text b.Size=UDim2.new(1/3,-4,1,0)b.Position=UDim2.new(index/3,index*2,0,0)return
b end local format=button('Format',0)local revert=button('Revert',1)local apply=
button('Apply',2)local function layoutActions()local rawW=if actions.
AbsoluteSize then actions.AbsoluteSize.X/s.ctx.scale()else 0 local stacked=rawW>
0 and rawW<220 if stacked then actions.Size=UDim2.new(1,0,0,32*3+16)for i,b in{
format,revert,apply}do b.Size=UDim2.new(1,0,0,32)b.Position=UDim2.fromOffset(0,(
i-1)*40)end else actions.Size=UDim2.new(1,0,0,32)for i,b in{format,revert,apply}
do b.Size=UDim2.new(1/3,-4,1,0)b.Position=UDim2.new((i-1)/3,(i-1)*2,0,0)end end
end layoutActions()s.owner:Give(actions:GetPropertyChangedSignal('AbsoluteSize')
:Connect(layoutActions))local focused=false local lastMeasureText,lastMeasureW,
lastFontSize,lastMeasuredH='',-1,0,0 local function fontSize():number return
math.max(1,math.floor(box.TextSize*s.ctx.scale()))end local function viewHeight(
):number return if scroll.AbsoluteSize.Y>0 then scroll.AbsoluteSize.Y else(
editorH-14)*s.ctx.scale()end local function wrapWidth():number local sc=s.ctx.
scale()return if scroll.AbsoluteSize.X>0 then math.max(1,math.floor(scroll.
AbsoluteSize.X-22*sc))else 320*sc end local function measureHeight(text:string,
width:number):number local sample=if text==''or text:sub(-1)=='\n'then text..' '
else text return math.ceil(textService:GetTextSize(sample,fontSize(),box.Font,
Vector2.new(width,100000)).Y)end local function syncHeight()local w=wrapWidth()
local text=box.Text if text~=lastMeasureText or w~=lastMeasureW or fontSize()~=
lastFontSize then lastMeasureText=text lastMeasureW=w lastFontSize=fontSize()
lastMeasuredH=measureHeight(text,w)end local scale=s.ctx.scale()local contentH=
math.ceil(math.max(viewHeight(),lastMeasuredH+8*scale)/scale)box.Size=UDim2.new(
1,-4,0,contentH)mask.Size=box.Size colored.Size=box.Size scroll.CanvasSize=UDim2
.fromOffset(0,contentH)end local function followCaret()if not focused then
return end local cursor=box.CursorPosition if not cursor or cursor<1 then return
end local prefix=box.Text:sub(1,cursor-1)local lh=fontSize()local bottom=if
prefix==''then lh else measureHeight(prefix,wrapWidth())local top=math.max(0,
bottom-lh)local vh=viewHeight()local scale=s.ctx.scale()local curY=scroll.
CanvasPosition.Y local maxY=math.max(0,scroll.CanvasSize.Y.Offset*scale-vh)if
bottom+4*scale>curY+vh then scroll.CanvasPosition=Vector2.new(0,math.clamp(
bottom+4*scale-vh,0,maxY))elseif top<curY then scroll.CanvasPosition=Vector2.
new(0,math.clamp(top,0,maxY))end end local COLOR_LIMIT=16000 local function
highlight()local p=UI.palette(s)local text=box.Text local usable=text~=''and#
text<=COLOR_LIMIT and UI.isEnabled(s)mask.Visible=usable and focused colored.
Visible=usable box.TextTransparency=if usable and not focused then 1 else 0 if
not usable then return end local colors=p.Syntax local first,last=box.
CursorPosition or-1,box.SelectionStart or-1 if not focused or first<1 or last<1
then first,last=0,0 elseif first>last then first,last=last,first end colored.
TextColor3=p.TextPrimary colored.Text=JsonText.rich(text,{Key='#'..colors.Key:
ToHex(),String='#'..colors.String:ToHex(),Number='#'..colors.Number:ToHex(),
Keyword='#'..colors.Keyword:ToHex()},first,last)if focused then mask.TextColor3=
p.ControlFillFocused mask.Text=JsonText.rich(text,nil,first,last)end end local
function update()syncHeight()highlight()local _,problem=JsonText.parse(box.Text)
local dirty=box.Text~=saved local p=UI.palette(s)status.Text=problem or(if dirty
then'Valid JSON \u{b7} Unapplied changes'else'Valid JSON')status.TextColor3=if
problem then p.StatusError else p.TextSecondary format.Interactable=problem==nil
revert.Interactable=dirty apply.Interactable=dirty and problem==nil followCaret(
)end UI.paint(s,update)s.owner:Give(scroll:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(function()syncHeight()followCaret()end))s.owner:Give(box
.Focused:Connect(function()focused=true highlight()followCaret()end))s.owner:
Give(box.FocusLost:Connect(function()focused=false highlight()end))local
selecting=false local function selectionChanged()local now=focused and(box.
SelectionStart or-1)>0 and box.SelectionStart~=box.CursorPosition if now or
selecting then selecting=now highlight()end end s.owner:Give(box:
GetPropertyChangedSignal('SelectionStart'):Connect(selectionChanged))s.owner:
Give(box:GetPropertyChangedSignal('CursorPosition'):Connect(function()
selectionChanged()followCaret()end))s.owner:Give(box:GetPropertyChangedSignal(
'Text'):Connect(update))local function draft(text:string)box.Text=text scroll.
CanvasPosition=Vector2.zero update()end local function commit(text:string):(
boolean,string?)local _,problem=JsonText.parse(text)if problem then return false
,problem end local changed=saved~=text saved=text draft(text)if changed and o.
Callback then o.Callback(text)end return true,nil end local function pretty():(
boolean,string?)local formatted,problem=JsonText.parse(box.Text,true)if not
formatted then return false,problem end draft(formatted)return true,nil end s.
owner:Give(format.Activated:Connect(function()pretty()end))s.owner:Give(revert.
Activated:Connect(function()draft(saved)end))s.owner:Give(apply.Activated:
Connect(function()commit(box.Text)end))return{GetValue=function(_:unknown)return
saved end,SetValue=function(_:unknown,text:string)return commit(text)end,
GetDraft=function(_:unknown)return box.Text end,SetDraft=function(_:unknown,text
:string)draft(text)end,Validate=function(_:unknown)local result,reason=JsonText.
parse(box.Text)return result~=nil,reason end,Format=function(_:unknown)return
pretty()end,Apply=function(_:unknown)return commit(box.Text)end,Revert=function(
_:unknown)draft(saved)end,Destroy=function(_:unknown)s.owner:Destroy()end}end
return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.X():typeof(
__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.X if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.X=v end return v.c end end do local
function __modImpl()local input=game:GetService('UserInputService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local UI=__DARKLUA_BUNDLE_MODULES.i()local keyNames:
{[string]:string}={MouseButton1='Left mouse button',MouseButton2=
'Right mouse button',MouseButton3='Middle mouse button',Return='Enter',Escape=
'Esc',LeftControl='Left Ctrl',RightControl='Right Ctrl',LeftSuper='Left Windows'
,RightSuper='Right Windows',Zero='0',One='1',Two='2',Three='3',Four='4',Five='5'
,Six='6',Seven='7',Eight='8',Nine='9'}local function describe(key:
Key__DARKLUA_TYPE_bx):string local name=key.Name return keyNames[name]or(name:
gsub('(%l)(%u)','%1 %2'))end local function identify(i:InputObject):
Key__DARKLUA_TYPE_bx?local kind=i.UserInputType if kind==Enum.UserInputType.
Keyboard and i.KeyCode.Value~=0 then return i.KeyCode end if kind==Enum.
UserInputType.MouseButton1 or kind==Enum.UserInputType.MouseButton2 or kind==
Enum.UserInputType.MouseButton3 then return kind end return nil end local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_by)local s=UI.
row(parent,o.Title,60,o.Icon,o.Description)local keySig,setKey=Flux.signal(o.
Default::Key__DARKLUA_TYPE_bx?)local capturingSig,setCapturing=Flux.signal(false
)local b=UI.button(s,s.host,'Bind',false,nil,nil,function(p)return if
capturingSig()then p.AccentFillDefault else nil end)local over=UI.pointer(s,b)
local active,down=false,false local function widthFor(maxW:number):number local
label=if capturingSig()then'Press a key...'else(if keySig()then describe(keySig(
)::Key__DARKLUA_TYPE_bx)else'Click to bind')local size=UI.measure(label,b.
TextSize,b.FontFace,Vector2.new(1000,34))return math.min(math.max(math.ceil(size
.X)+24,64),maxW)end local refresh=UI.trailing(s,b,widthFor)Flux.effect(s.owner,
function()local listening=capturingSig()local current=keySig()b.Text=if
listening then'Press a key...'else(if current then describe(current)else
'Click to bind')refresh()end)local function change(value:boolean)if active==
value then return end active=value if o.Callback then o.Callback(value)end end
local function release()down=false if o.Mode=='Hold'then change(false)end end
local function cancel()s.ctx.capture=nil setCapturing(false)end local function
set(v:Key__DARKLUA_TYPE_bx?)down=false setKey(v)if s.ctx.capture==cancel then
cancel()end change(false)end s.owner:Give(b.Activated:Connect(function()UI.
dismiss(s.ctx)release()s.ctx.capture=cancel setCapturing(true)end))s.owner:Give(
input.InputBegan:Connect(function(i,processed)local k=identify(i)if s.ctx.
capture then if s.ctx.capture==cancel and k then s.ctx.capturedInput=i local
clicked=k.EnumType==Enum.UserInputType if k==Enum.KeyCode.Escape or k==Enum.
UserInputType.MouseButton1 or(clicked and not over())then cancel()else local
previous=keySig()local recorded:Key__DARKLUA_TYPE_bx?=if k==Enum.KeyCode.
Backspace then nil else k set(recorded)if o.Changed and recorded~=previous then
o.Changed(recorded)end end end return end if i==s.ctx.capturedInput or processed
or s.ctx.popup or not UI.isEnabled(s)or down or not k or k~=keySig()or input:
GetFocusedTextBox()then return end down=true change(if o.Mode=='Hold'then true
else not active)end))s.owner:Give(input.InputEnded:Connect(function(i)if down
and identify(i)==keySig()then release()end end))s.owner:Give(input.
WindowFocusReleased:Connect(function()if s.ctx.capture==cancel then cancel()end
release()end))s.owner:Give(function()if s.ctx.capture==cancel then s.ctx.capture
=nil end release()end)UI.onDisabled(s,function()if s.ctx.capture==cancel then
cancel()end release()end)return{SetValue=function(_,v:Key__DARKLUA_TYPE_bx?)set(
v)end,GetValue=function(_self:unknown)return keySig()end,Destroy=function(_self:
unknown)s.owner:Destroy()end}end return table.freeze({new=new,identify=identify}
)end function __DARKLUA_BUNDLE_MODULES.Y():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.Y if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.Y=v end return v.c end end do local function
__modImpl()local input=game:GetService('UserInputService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Slider=__DARKLUA_BUNDLE_MODULES.U()local
function checkerboard(s:Scope__DARKLUA_TYPE_E,parent:GuiObject,cols:number,rows:
number)local grid=UI.frame(s,parent,'Checker',UDim2.fromScale(1,1))grid.
ClipsDescendants=true UI.round(s,grid,Theme.Radius.Control)local cells:{{frame:
Frame,alt:boolean}}={}for r=0,rows-1 do for c=0,cols-1 do local tile=UI.frame(s,
grid,'Tile',UDim2.fromScale(1/cols,1/rows))tile.Position=UDim2.fromScale(c/cols,
r/rows)tile.BackgroundTransparency=0 table.insert(cells,{frame=tile,alt=(r+c)%2
==1})end end UI.paint(s,function(p)local isDark=p.IsDark local a=if isDark then
Color3.fromRGB(70,70,70)else Color3.fromRGB(224,224,224)local b=if isDark then
Color3.fromRGB(48,48,48)else Color3.fromRGB(255,255,255)for _,cell in cells do
cell.frame.BackgroundColor3=if cell.alt then b else a end end)return grid end
local function hueSequence():ColorSequence return ColorSequence.new({
ColorSequenceKeypoint.new(0,Color3.fromHSV(0,1,1)),ColorSequenceKeypoint.new(1/6
,Color3.fromHSV(1/6,1,1)),ColorSequenceKeypoint.new(2/6,Color3.fromHSV(2/6,1,1))
,ColorSequenceKeypoint.new(3/6,Color3.fromHSV(3/6,1,1)),ColorSequenceKeypoint.
new(4/6,Color3.fromHSV(4/6,1,1)),ColorSequenceKeypoint.new(5/6,Color3.fromHSV(5/
6,1,1)),ColorSequenceKeypoint.new(1,Color3.fromHSV(1,1,1))})end local function
colorState(initial:Color3,initialAlpha:number,allowAlpha:boolean,callback:((
Color3,number)->())?)local initH,initS,initV=initial:ToHSV()local colorSig,
setColor=Flux.signal(initial)local alphaSig,setAlpha=Flux.signal(initialAlpha)
local hsvSig,setHSV=Flux.signal({h=initH,s=initS,v=initV})local function update(
c:Color3,a:number?,fromHSV:boolean?,silent:boolean?)local prevC,prevA=colorSig()
,alphaSig()local t=if allowAlpha then math.clamp(a or prevA,0,1)else 0 local
changed=c~=prevC or t~=prevA if not fromHSV then local nh,ns,nv=c:ToHSV()setHSV(
{h=nh,s=ns,v=nv})end setColor(c)setAlpha(t)if changed and not silent and
callback then callback(c,t)end end return{color=colorSig,alpha=alphaSig,hsv=
hsvSig,setHSV=setHSV,update=update}end local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bz):Handle__DARKLUA_TYPE_bA local
s=UI.row(parent,o.Title,60,o.Icon,o.Description)local b=UI.button(s,s.host,o.
ButtonText or'Color',false,36,10)UI.trailing(s,b)b.TextXAlignment=Enum.
TextXAlignment.Left local swatchBase=UI.frame(s,b,'SwatchWrap',UDim2.fromOffset(
20,20))swatchBase.AnchorPoint=Vector2.new(0,0.5)swatchBase.Position=UDim2.new(0,
-28,0.5,0)UI.round(s,swatchBase,Theme.Radius.Control)if o.Transparency~=nil then
checkerboard(s,swatchBase,4,4)end local swatch=UI.frame(s,swatchBase,'Swatch',
UDim2.fromScale(1,1))UI.surface(s,swatch,Theme.Radius.Control)local value=
colorState(o.Default or Color3.new(1,1,1),math.clamp(o.Transparency or 0,0,1),o.
Transparency~=nil,o.Callback)Flux.effect(s.owner,function()local c=value.color()
local t=value.alpha()swatch.BackgroundColor3=c swatch.BackgroundTransparency=t b
.Text=o.ButtonText or('#'..string.upper(c:ToHex()))end)s.owner:Give(b.Activated:
Connect(function()local height=(if o.Transparency~=nil then 482 else 424)+(if o.
Confirm then 40 else 0)local pop=UI.popup(s,b,312,height,{pad=10})if pop.owner:
IsDestroyed()then return end local draft=if o.Confirm then colorState(value.
color(),value.alpha(),o.Transparency~=nil,nil)else value local colorSig,alphaSig
,hsvSig,setHSV,edit=draft.color,draft.alpha,draft.hsv,draft.setHSV,draft.update
local scroll=UI.scroll(pop,pop.host)if o.Confirm then local done=UI.button(pop,
scroll,'Done',true)done.LayoutOrder=12 pop.owner:Give(done.Activated:Connect(
function()local chosen,t=colorSig(),alphaSig()pop.owner:Destroy()value.update(
chosen,t)end))end local listLayout=scroll:FindFirstChildOfClass('UIListLayout')
if listLayout then listLayout.Padding=UDim.new(0,6)end Flux.create(pop.owner,
'UIPadding',scroll,function(p:UIPadding)p.PaddingLeft=UDim.new(0,6)p.
PaddingRight=UDim.new(0,6)p.PaddingTop=UDim.new(0,6)p.PaddingBottom=UDim.new(0,6
)end)local spectrum=UI.frame(pop,scroll,'ColorSpectrum',UDim2.new(1,0,0,136))
spectrum.LayoutOrder=0 spectrum.BackgroundTransparency=0 spectrum.Active=true
local spectrumStroke=UI.surface(pop,spectrum,Theme.Radius.Control)local satLayer
=UI.frame(pop,spectrum,'Saturation',UDim2.fromScale(1,1))satLayer.
BackgroundColor3=Color3.new(1,1,1)satLayer.BackgroundTransparency=0 UI.round(pop
,satLayer,Theme.Radius.Control)Flux.create(pop.owner,'UIGradient',satLayer,
function(g:UIGradient)g.Transparency=NumberSequence.new(0,1)end)local valLayer=
UI.frame(pop,spectrum,'Value',UDim2.fromScale(1,1))valLayer.BackgroundColor3=
Color3.new(0,0,0)valLayer.BackgroundTransparency=0 UI.round(pop,valLayer,Theme.
Radius.Control)Flux.create(pop.owner,'UIGradient',valLayer,function(g:UIGradient
)g.Rotation=90 g.Transparency=NumberSequence.new(1,0)end)local reticle=UI.frame(
pop,spectrum,'SpectrumThumb',UDim2.fromOffset(14,14))reticle.AnchorPoint=Vector2
.new(0.5,0.5)reticle.BackgroundTransparency=0 reticle.ZIndex=3 UI.round(pop,
reticle,'Pill')local reticleStroke=UI.hairline(pop.owner,reticle,s.ctx.scale)
reticleStroke.Thickness=2/s.ctx.scale()local topBar=UI.frame(pop,scroll,'TopBar'
,UDim2.new(1,0,0,32))topBar.LayoutOrder=1 local previewWrap=UI.frame(pop,topBar,
'PreviewWrap',UDim2.new(1,-108,1,0))UI.round(pop,previewWrap,Theme.Radius.
Control)if o.Transparency~=nil then checkerboard(pop,previewWrap,16,4)end local
preview=UI.frame(pop,previewWrap,'Preview',UDim2.fromScale(1,1))UI.surface(pop,
preview,Theme.Radius.Control)local hexBox,hexShell=UI.field(pop,topBar,'#RRGGBB'
)hexShell.Size=UDim2.fromOffset(100,32)hexShell.Position=UDim2.new(1,-100,0,0)
hexBox.TextSize=Theme.Typography.BodySize local hexFocused=false pop.owner:Give(
hexBox.Focused:Connect(function()hexFocused=true end))pop.owner:Give(hexBox.
FocusLost:Connect(function()hexFocused=false local cleaned=string.gsub(string.
gsub(hexBox.Text,'^%s+',''),'%s+$','')cleaned=string.gsub(cleaned,'^#','')if#
cleaned==6 and string.match(cleaned,'^%x+$')then local ok,parsed=pcall(Color3.
fromHex,cleaned)if ok then edit(parsed,alphaSig())return end end hexBox.Text='#'
..string.upper(colorSig():ToHex())end))local modeRow=UI.frame(pop,scroll,
'ModeRow',UDim2.new(1,0,0,32))modeRow.LayoutOrder=2 local rgbSig,setRGB=Flux.
signal(false)local function isHSV():boolean return not rgbSig()end local hsvBtn=
UI.button(pop,modeRow,'HSV',false,0,0,nil,isHSV)hsvBtn.Size=UDim2.new(0.5,-3,1,0
)hsvBtn.Position=UDim2.fromOffset(0,0)local rgbBtn=UI.button(pop,modeRow,'RGB',
false,0,0,nil,rgbSig)rgbBtn.Size=UDim2.new(0.5,-3,1,0)rgbBtn.Position=UDim2.new(
0.5,3,0,0)pop.owner:Give(hsvBtn.Activated:Connect(function()setRGB(false)end))
pop.owner:Give(rgbBtn.Activated:Connect(function()setRGB(true)end))local groups:
{Frame}={}local sliders:{[number]:typeof(Slider.track(pop,topBar,{Title='',Min=0
,Max=1}))}={}local function channel(index:number,title:string,max:number,
callback:(number)->(),hasGrad:boolean)local host=UI.frame(pop,scroll,title,UDim2
.new(1,0,0,52))host.LayoutOrder=index+2 groups[index]=host local slider=Slider.
track(pop,host,{Title=title,Min=0,Max=max,Callback=callback},false,if hasGrad
then{trackHeight=6,hideFill=true,gradient=function()end}else nil)sliders[index]=
slider end local function commitHSV(h:number,sat:number,v:number)setHSV({h=h,s=
sat,v=v})edit(Color3.fromHSV(h,sat,v),alphaSig(),true)end local spectrumDrag:
InputObject?=nil local function moveSpectrum(key:InputObject)local sz=spectrum.
AbsoluteSize if sz.X<=0 or sz.Y<=0 then return end local sat=math.clamp((key.
Position.X-spectrum.AbsolutePosition.X)/sz.X,0,1)local val=math.clamp(1-(key.
Position.Y-spectrum.AbsolutePosition.Y)/sz.Y,0,1)commitHSV(hsvSig().h,sat,val)
end pop.owner:Give(spectrum.InputBegan:Connect(function(key)if not spectrumDrag
and(key.UserInputType==Enum.UserInputType.Touch or key.UserInputType==Enum.
UserInputType.MouseButton1)then spectrumDrag=key moveSpectrum(key)end end))pop.
owner:Give(input.InputChanged:Connect(function(key)local d=spectrumDrag if d and
(key==d or(d.UserInputType==Enum.UserInputType.MouseButton1 and key.
UserInputType==Enum.UserInputType.MouseMovement))then moveSpectrum(key)end end))
pop.owner:Give(input.InputEnded:Connect(function(key)local d=spectrumDrag if d
and(key==d or(d.UserInputType==Enum.UserInputType.MouseButton1 and key.
UserInputType==Enum.UserInputType.MouseButton1))then spectrumDrag=nil end end))
pop.owner:Give(input.WindowFocusReleased:Connect(function()spectrumDrag=nil end)
)channel(1,'Hue',360,function(n)local cur=hsvSig()commitHSV(n/360,cur.s,cur.v)
end,true)channel(2,'Saturation (%)',100,function(n)local cur=hsvSig()commitHSV(
cur.h,n/100,cur.v)end,true)channel(3,'Value (%)',100,function(n)local cur=
hsvSig()commitHSV(cur.h,cur.s,n/100)end,true)channel(4,'Red',255,function(n)
local c=colorSig()edit(Color3.new(n/255,c.G,c.B))end,true)channel(5,'Green',255,
function(n)local c=colorSig()edit(Color3.new(c.R,n/255,c.B))end,true)channel(6,
'Blue',255,function(n)local c=colorSig()edit(Color3.new(c.R,c.G,n/255))end,true)
if o.Transparency~=nil then channel(7,'Transparency (%)',100,function(n)edit(
colorSig(),n/100,true)end,true)local alphaTrack=sliders[7]:GetTrack()local
dragHost=alphaTrack.Parent if dragHost then local bg=checkerboard(pop,dragHost::
GuiObject,28,2)bg.AnchorPoint=alphaTrack.AnchorPoint bg.Position=alphaTrack.
Position bg.Size=alphaTrack.Size bg.ZIndex=1 UI.round(pop,bg,'Pill')alphaTrack.
ZIndex=2 end sliders[7]:SetTrackTransparency(NumberSequence.new(0,1))end sliders
[1]:SetGradient(hueSequence())Flux.effect(pop.owner,function()local c=colorSig()
local a=alphaSig()local hsv=hsvSig()local rgb=rgbSig()local p=UI.palette(s)
spectrum.BackgroundColor3=Color3.fromHSV(hsv.h,1,1)spectrumStroke.Color=p.
StrokeDefault reticle.Position=UDim2.fromScale(hsv.s,1-hsv.v)reticle.
BackgroundColor3=c reticleStroke.Thickness=2/s.ctx.scale()reticleStroke.Color=
Theme.accentInk(c)preview.BackgroundColor3=c preview.BackgroundTransparency=a if
not hexFocused then hexBox.Text='#'..string.upper(c:ToHex())end for i,frame in
groups do frame.Visible=i==7 or(i>3)==rgb end local values={hsv.h*360,hsv.s*100,
hsv.v*100,c.R*255,c.G*255,c.B*255,a*100}for i,slider in sliders do slider:
SetValue(values[i],true)end sliders[1]:SetDotColor(Color3.fromHSV(hsv.h,1,1))
sliders[2]:SetGradient(ColorSequence.new(Color3.fromHSV(hsv.h,0,hsv.v),Color3.
fromHSV(hsv.h,1,hsv.v)))sliders[2]:SetDotColor(c)sliders[3]:SetGradient(
ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(hsv.h,hsv.s,1)))sliders[3]:
SetDotColor(c)sliders[4]:SetGradient(ColorSequence.new(Color3.new(0,c.G,c.B),
Color3.new(1,c.G,c.B)))sliders[4]:SetDotColor(c)sliders[5]:SetGradient(
ColorSequence.new(Color3.new(c.R,0,c.B),Color3.new(c.R,1,c.B)))sliders[5]:
SetDotColor(c)sliders[6]:SetGradient(ColorSequence.new(Color3.new(c.R,c.G,0),
Color3.new(c.R,c.G,1)))sliders[6]:SetDotColor(c)if sliders[7]then sliders[7]:
SetGradient(ColorSequence.new(c,c))sliders[7]:SetDotColor(c)end end)end))return{
SetValue=function(_,c:Color3,t:number?,silent:boolean?)value.update(c,t,false,
silent)end,GetValue=function(_self:unknown)return value.color(),value.alpha()end
,Destroy=function(_self:unknown)s.owner:Destroy()end}end local function palette(
parent:Scope__DARKLUA_TYPE_E,o:PaletteOptions__DARKLUA_TYPE_bB):
PaletteHandle__DARKLUA_TYPE_bC assert(#o.Colors>0,'ColorPalette requires colors'
)local s=UI.row(parent,o.Title,0)local title=UI.label(s,s.host,o.Title,false)
title.Position=UDim2.fromOffset(16,10)title.Size=UDim2.new(1,-32,0,20)local
sample:Frame?=nil local hex:TextLabel?=nil if o.ShowAccent then title.Size=UDim2
.new(1,-134,0,20)local sp=UI.frame(s,s.host,'ResolvedAccent',UDim2.fromOffset(16
,16))sp.Position=UDim2.new(1,-109,0,12)UI.surface(s,sp,Theme.Radius.Control)
local hx=UI.label(s,s.host,'',true,'ResolvedHex')hx.Position=UDim2.new(1,-88,0,
10)hx.Size=UDim2.fromOffset(72,20)hx.TextXAlignment=Enum.TextXAlignment.Right UI
.paint(s,function(p)sp.BackgroundColor3=p.AccentFillDefault hx.Text='#'..string.
upper(p.AccentFillDefault:ToHex())end)UI.tooltip(s,sp,
'Accent used by this theme')sample,hex=sp,hx end local read,write=Flux.signal(o.
Default)local tiles:{TextButton}={}local function set(color:Color3?,silent:
boolean?)if s.owner:IsDestroyed()or read()==color then return end write(color)if
not silent and color and o.Callback then o.Callback(color)end end local recents,
setRecents=Flux.signal({}::{Color3})local recentTiles:{TextButton}={}local
recentLabel=if o.ShowRecent then UI.label(s,s.host,'Recent colors',false,
'RecentLabel')else nil local function swatch(name:string,initial:Color3,index:
number?):TextButton local function current():Color3 return if index then
recents()[index]or initial else initial end local tile=Flux.create(s.owner,
'TextButton',s.host,function(b:TextButton)b.Name=name b.AutoButtonColor=false b.
BackgroundColor3=initial b.BorderSizePixel=0 b.Text=''b.Size=UDim2.fromOffset(36
,36)end)UI.round(s,tile,Theme.Radius.Control)UI.focusRing(s,tile,Theme.Radius.
Control)local border=UI.hairline(s.owner,tile,s.ctx.scale)local outline=UI.
frame(s,tile,'SelectionOutline',UDim2.new(1,6,1,6))outline.Position=UDim2.
fromOffset(-3,-3)UI.round(s,outline,Theme.Radius.Control+2)local selection=UI.
hairline(s.owner,outline,s.ctx.scale)UI.paint(s,function(p)selection.Color=p.
TextPrimary end)local check=UI.glyph(s,tile,'check',10,10,function()return Theme
.accentInk(current())end,16)local hover,down=false,false local animate=UI.tween(
s,tile)local function paint()local color=current()local ink=Theme.accentInk(
color)tile.Visible=not index or index<=#recents()check.Visible=read()==color
outline.Visible=check.Visible border.Color=ink border.Transparency=if hover then
0.2 else 0.84 animate({BackgroundColor3=color:Lerp(ink,if down then 0.16 elseif
hover then 0.08 else 0)})end Flux.effect(s.owner,paint)s.owner:Give(tile.
MouseEnter:Connect(function()hover=true paint()end))s.owner:Give(tile.MouseLeave
:Connect(function()hover=false down=false paint()end))s.owner:Give(tile.
MouseButton1Down:Connect(function()down=true paint()end))s.owner:Give(tile.
MouseButton1Up:Connect(function()down=false paint()end))s.owner:Give(tile.
Activated:Connect(function()set(current())end))return tile end for i,entry in o.
Colors do tiles[i]=swatch('Swatch_'..entry.Name,entry.Color,nil)UI.tooltip(s,
tiles[i],entry.Name)end if recentLabel then for i=1,6 do recentTiles[i]=swatch(
'Recent_'..i,o.Colors[1].Color,i)UI.tooltip(s,recentTiles[i],function()local c=
recents()[i]return if c then'#'..string.upper(c:ToHex())else''end)end end local
function layout()local rawW=s.host.AbsoluteSize.X/s.ctx.scale()local width=rawW-
32 local compactHeader=sample~=nil and rawW>0 and rawW<230 if sample and hex
then if compactHeader then title.Size=UDim2.new(1,-32,0,20)sample.Position=UDim2
.fromOffset(16,34)hex.Position=UDim2.fromOffset(38,32)hex.TextXAlignment=Enum.
TextXAlignment.Left else title.Size=UDim2.new(1,-134,0,20)sample.Position=UDim2.
new(1,-109,0,12)hex.Position=UDim2.new(1,-88,0,10)hex.TextXAlignment=Enum.
TextXAlignment.Right end end local topY=if compactHeader then 58 else 36 local
columns=math.clamp(math.floor((width+6)/42),1,math.min(8,#tiles))for i,tile in
tiles do tile.Position=UDim2.fromOffset(16+(i-1)%columns*42,topY+math.floor((i-1
)/columns)*42)end local bottom=topY+math.ceil(#tiles/columns)*42 if recentLabel
then local count=#recents()recentLabel.Visible=count>0 recentLabel.Position=
UDim2.fromOffset(16,bottom+4)if count>0 then local cols=math.clamp(math.floor((
width+6)/42),1,6)bottom+=30 for i,tile in recentTiles do tile.Position=UDim2.
fromOffset(16+(i-1)%cols*42,bottom+math.floor((i-1)/cols)*42)end bottom+=math.
ceil(count/cols)*42 end end s.host.Size=UDim2.new(1,0,0,bottom+8)end Flux.
effect(s.owner,layout)s.owner:Give(s.host:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(layout))return{SetRecentColors=function(_,colors:{Color3
})local values:{Color3}={}for i=1,math.min(6,#colors)do values[i]=colors[i]end
setRecents(values)end,GetValue=function(_:unknown)return read()end,SetValue=
function(_:unknown,color:Color3?,silent:boolean?)set(color,silent)end,Destroy=
function(_:unknown)s.owner:Destroy()end}end return table.freeze({new=new,palette
=palette})end function __DARKLUA_BUNDLE_MODULES.Z():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.Z if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.Z=v end return v.c end end do local function
__modImpl()local UI=__DARKLUA_BUNDLE_MODULES.i()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local
defaults:{Name__DARKLUA_TYPE_e}={'Light','Dark','Aquatic','Desert','Dusk',
'Night sky'}local function miniature(s:Scope__DARKLUA_TYPE_E,button:TextButton,
name:Name__DARKLUA_TYPE_e,selected:()->Name__DARKLUA_TYPE_e)local function block
(host:GuiObject,id:string,x:number,y:number,w:number,h:number,r:number):Frame
local f=UI.frame(s,host,id,UDim2.fromScale(w,h))f.Position=UDim2.fromScale(x,y)f
.BackgroundTransparency=0 UI.round(s,f,r)return f end local panel=UI.frame(s,
button,'PreviewWindow',UDim2.new(1,-12,1,-36))panel.Position=UDim2.fromOffset(6,
6)panel.BackgroundTransparency=0 UI.round(s,panel,6)local outline=UI.frame(s,
panel,'PreviewBorder',UDim2.fromScale(1,1))outline.ZIndex=2 UI.round(s,outline,6
)local rim=UI.hairline(s.owner,outline,s.ctx.scale)local title=block(panel,
'PreviewCaption',0,0,1,0.21,6)local dot=block(panel,'PreviewIcon',0.06,0.08,0.08
,0.06,2)local page=block(panel,'PreviewPage',0.29,0.23,0.71,0.77,6)local item=
block(panel,'PreviewSelection',0.04,0.34,0.2,0.1,2)local line=block(panel,
'PreviewNavigation',0.05,0.53,0.14,0.05,2)local heading=block(page,
'PreviewHeading',0.1,0.14,0.46,0.09,2)local card=block(page,'PreviewCard',0.09,
0.35,0.81,0.46,3)local border=UI.hairline(s.owner,card,s.ctx.scale)local text=
block(card,'PreviewText',0.09,0.4,0.38,0.16,2)local action=block(card,
'PreviewAction',0.6,0.26,0.32,0.48,3)local label=UI.label(s,button,name,false,
'ThemeName')label.TextXAlignment=Enum.TextXAlignment.Center label.Position=UDim2
.new(0,0,1,-27)label.Size=UDim2.new(1,0,0,24)local badge=UI.frame(s,button,
'ThemeCheck',UDim2.fromOffset(20,20))badge.Position=UDim2.new(1,-25,0,5)badge.
ZIndex=3 badge.BackgroundTransparency=0 UI.round(s,badge,'Pill')UI.glyph(s,badge
,'check',4,4,function(p)return p.TextOnAccent end,12)local stroke=Flux.create(s.
owner,'UIStroke',button,function(line:UIStroke)line.ApplyStrokeMode=Enum.
ApplyStrokeMode.Border end)UI.paint(s,function(p)local preview=s.ctx.preview
local q,accented,alpha=Theme.Palettes[name],false,0 if preview then q,accented,
alpha=preview(name)end panel.BackgroundColor3=q.LayerFillAlt title.
BackgroundColor3=if accented then q.AccentBase else panel.BackgroundColor3 dot.
BackgroundColor3=if accented then Theme.accentInk(q.AccentBase)else q.
TextPrimary rim.Color=if accented then q.AccentBase elseif q.IsContrast then q.
DialogStroke else q.StrokeStrong page.BackgroundColor3=q.LayerFillDefault page.
BackgroundTransparency=alpha*0.6 card.BackgroundColor3=q.CardFillDefault border.
Color=q.CardStroke heading.BackgroundColor3=q.TextPrimary text.BackgroundColor3=
q.TextSecondary item.BackgroundColor3=q.AccentFillDefault line.BackgroundColor3=
q.TextSecondary action.BackgroundColor3=q.AccentFillDefault badge.Visible=
selected()==name badge.BackgroundColor3=p.AccentFillDefault stroke.Color=if
badge.Visible then p.AccentFillDefault else p.StrokeDefault stroke.Thickness=(if
badge.Visible then 2 else 1)/s.ctx.scale()end)end local function new(parent:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_bD):Handle__DARKLUA_TYPE_bE local
names=table.clone(o.Themes or defaults)local initial:Name__DARKLUA_TYPE_e=o.
Default or names[1]assert(#names>0 and Theme.Palettes[initial],
'Expected a theme')for i,name in names do assert(Theme.Palettes[name]and table.
find(names,name)==i,'Invalid or duplicate theme')end local s=UI.row(parent,o.
Title,0)local read,write=Flux.signal(initial)local function set(name:
Name__DARKLUA_TYPE_e,silent:boolean?)if s.owner:IsDestroyed()or read()==name
then return end assert(Theme.Palettes[name],'Unknown theme')write(name)if not
silent and o.Callback then o.Callback(name)end end local tiles:{TextButton}={}
local input=game:GetService('UserInputService')local gui=game:GetService(
'GuiService')s.owner:Give(input.InputBegan:Connect(function(key:InputObject,
processed:boolean)if processed or input:GetFocusedTextBox()or s.ctx.popup or not
s.ctx.canUseShortcuts()then return end if key.KeyCode~=Enum.KeyCode.Return and
key.KeyCode~=Enum.KeyCode.Space and key.KeyCode~=Enum.KeyCode.ButtonA then
return end for i,tile in tiles do if gui.SelectedObject==tile and UI.visibleIn(
tile,s.ctx.view)then set(names[i])return end end end))for i,name in names do
local tile=UI.ghostButton(s,s.host,'Theme_'..name,UDim2.new())tiles[i]=tile
miniature(s,tile,name,read)s.owner:Give(tile.Activated:Connect(function()set(
name)end))end local function layout()local width=math.max(1,s.host.AbsoluteSize.
X/s.ctx.scale()-32)local cols=math.clamp(math.floor((width+12)/124),1,math.min(3
,#tiles))local step=math.floor((width+12)/cols)for i,tile in tiles do tile.Size=
UDim2.fromOffset(math.max(1,step-12),112)tile.Position=UDim2.fromOffset(16+((i-1
)%cols)*step,16+math.floor((i-1)/cols)*124)tile.NextSelectionLeft=if(i-1)%cols>0
then tiles[i-1]else nil::any tile.NextSelectionRight=if i%cols>0 then tiles[i+1]
else nil::any tile.NextSelectionUp=tiles[i-cols]tile.NextSelectionDown=tiles[i+
cols]end s.host.Size=UDim2.new(1,0,0,20+math.ceil(#tiles/cols)*124)end Flux.
effect(s.owner,layout)s.owner:Give(s.host:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(layout))return{GetValue=function(_)return read()end,
SetValue=function(_,name,silent)set(name,silent)end,Destroy=function()s.owner:
Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES._():typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES
.cache._ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache._=v end
return v.c end end do local function __modImpl()local DataGrid=
__DARKLUA_BUNDLE_MODULES.o()local Splitter=__DARKLUA_BUNDLE_MODULES.q()local
Toolbar=__DARKLUA_BUNDLE_MODULES.u()local TextBlock=__DARKLUA_BUNDLE_MODULES.v()
local PropertyGrid=__DARKLUA_BUNDLE_MODULES.p()local Gestures=
__DARKLUA_BUNDLE_MODULES.w()local ScrollViewer=__DARKLUA_BUNDLE_MODULES.x()local
Identity=__DARKLUA_BUNDLE_MODULES.l()local Flux=__DARKLUA_BUNDLE_MODULES.h()
local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=__DARKLUA_BUNDLE_MODULES.i()
local Gallery=__DARKLUA_BUNDLE_MODULES.y()local SelectorBar=
__DARKLUA_BUNDLE_MODULES.z()local Pickers=__DARKLUA_BUNDLE_MODULES.A()local
AutoSuggest=__DARKLUA_BUNDLE_MODULES.r()local BreadcrumbBar=
__DARKLUA_BUNDLE_MODULES.B()local CommandBar=__DARKLUA_BUNDLE_MODULES.C()local
NavigationExtras=__DARKLUA_BUNDLE_MODULES.D()local RangeSlider=
__DARKLUA_BUNDLE_MODULES.E()local TreeView=__DARKLUA_BUNDLE_MODULES.G()local
TagBox=__DARKLUA_BUNDLE_MODULES.H()local ListView=__DARKLUA_BUNDLE_MODULES.I()
local LogView=__DARKLUA_BUNDLE_MODULES.J()local TabView=__DARKLUA_BUNDLE_MODULES
.K()local SplitView=__DARKLUA_BUNDLE_MODULES.L()local ItemsRepeater=
__DARKLUA_BUNDLE_MODULES.M()local Actions=__DARKLUA_BUNDLE_MODULES.k()local
InfoBar=__DARKLUA_BUNDLE_MODULES.O()local Choice=__DARKLUA_BUNDLE_MODULES.P()
local Feedback=__DARKLUA_BUNDLE_MODULES.Q()local NumberBox=
__DARKLUA_BUNDLE_MODULES.R()local Paragraph=__DARKLUA_BUNDLE_MODULES.S()local
Button=__DARKLUA_BUNDLE_MODULES.T()local Toggle=__DARKLUA_BUNDLE_MODULES.s()
local Slider=__DARKLUA_BUNDLE_MODULES.U()local Dropdown=__DARKLUA_BUNDLE_MODULES
.t()local Input=__DARKLUA_BUNDLE_MODULES.V()local JsonEditor=
__DARKLUA_BUNDLE_MODULES.X()local Keybind=__DARKLUA_BUNDLE_MODULES.Y()local
ColorPicker=__DARKLUA_BUNDLE_MODULES.Z()local ThemePicker=
__DARKLUA_BUNDLE_MODULES._()local _Maid=__DARKLUA_BUNDLE_MODULES.d()local
function decorate(s:Scope__DARKLUA_TYPE_E,o:HintOptions__DARKLUA_TYPE_bL?)local
target=s.lastControl s.lastControl=nil if not target or not o then return end if
o.Tooltip then UI.tooltip(target,target.host,o.Tooltip,o.TooltipPlacement)end
local items=o.ContextFlyout if items then target.owner:Give(target.host.
InputBegan:Connect(function(e)if e.UserInputType==Enum.UserInputType.
MouseButton2 then Actions.menuFlyout(target,{Items=items,Position=Vector2.new(e.
Position.X,e.Position.Y)})end end))end end local function row<T>(handle:T):T&
RowHandle__DARKLUA_TYPE_bO return handle::any end local function visible<T>(
handle:T):T&VisibleHandle__DARKLUA_TYPE_bN return handle::any end local function
withState<T>(s:Scope__DARKLUA_TYPE_E,handle:T,o:any):T local row=s.lastRow s.
lastRow=nil if row and type(o)=='table'and o.Disabled==true then row.setEnabled(
false)end if row and type(handle)=='table'then local h:any=handle if h.
SetVisible==nil then h.SetVisible=function(_:unknown,visible:boolean)row.
setVisible(visible)end end if h.IsVisible==nil then h.IsVisible=function(_:
unknown):boolean return row.isVisible()end end if h.SetEnabled==nil then h.
SetEnabled=function(_:unknown,value:boolean)row.setEnabled(value)end h.IsEnabled
=function(_:unknown):boolean return row.isEnabled()end end end return handle end
local function trailing(s:Scope__DARKLUA_TYPE_E,build:
TrailingBuilder__DARKLUA_TYPE_bF?,action:string?,inset:number?):Frame local
mount=UI.frame(s,s.host,'SettingsControl',UDim2.new())UI.trailing(s,mount,
function(maxW:number)return if action then math.max(64,UI.textWidth(action)+24)
else maxW-(inset or 16)+16 end,inset)if build then build(mount,s.owner,function(
paint)UI.paint(s,paint)end)end return mount end local function settingsCard(
parent:Scope__DARKLUA_TYPE_E,o:SettingsCardOptions__DARKLUA_TYPE_bG):
SettingsCardHandle__DARKLUA_TYPE_bH assert(not(o.Action and o.Trailing),
'Choose either Action or Trailing')local clickable=o.Clickable==true assert(not(
o.Action and clickable),'Choose either Action or Clickable')local plain=
clickable and not o.Trailing local row=UI.row(parent,o.Title,60,o.Icon,o.
Description,plain,if plain then 48 else nil)if clickable then local surface=UI.
ghostButton(row,row.host,'SettingsCardButton',UDim2.fromScale(1,1))surface.
ZIndex=0 local bleed=row.bleed if bleed then Flux.effect(row.owner,function()
local left,right=bleed()surface.Position=UDim2.fromOffset(-left,0)surface.Size=
UDim2.new(1,left+right,1,0)end)end local chevron=UI.icon(row,row.host,o.
ActionIcon or'chevronRight',0,0,nil,12)if chevron then chevron.Name='ActionIcon'
chevron.AnchorPoint=Vector2.new(1,0.5)chevron.Position=UDim2.new(1,-18,0.5,0)end
row.owner:Give(surface.Activated:Connect(function()if o.Callback then o.
Callback()end end))end local mount=if plain then UI.frame(row,row.host,
'SettingsControl',UDim2.new())else trailing(row,o.Trailing,o.Action,if clickable
then 42 else nil)if o.Action then local button=UI.button(row,mount,o.Action,
false)button.Size=UDim2.fromScale(1,1)row.owner:Give(button.Activated:Connect(
function()if o.Callback then o.Callback()end end))end return{Content=mount,
Destroy=function()row.owner:Destroy()end}end local function controls(s:
Scope__DARKLUA_TYPE_E)local result={AddSettingsCard=function(_,o:
SettingsCardOptions__DARKLUA_TYPE_bG&ControlOptions__DARKLUA_TYPE_bM)return row(
settingsCard(s,o))end,AddThemePicker=function(_,o:Options__DARKLUA_TYPE_bD&
ControlOptions__DARKLUA_TYPE_bM)return row(ThemePicker.new(s,o))end,
AddSwipeControl=function(_,o:SwipeOptions__DARKLUA_TYPE_as&
ControlOptions__DARKLUA_TYPE_bM)return row(Gestures.swipe(s,o))end,
AddSemanticZoom=function(_,o:ZoomOptions__DARKLUA_TYPE_au&
ControlOptions__DARKLUA_TYPE_bM)return row(Gestures.zoom(s,o))end,
AddRepeatButton=function(_,o:RepeatOptions__DARKLUA_TYPE_aq&
ControlOptions__DARKLUA_TYPE_bM)return row(Gestures.repeatButton(s,o))end,
AddScrollViewer=function(_,o:Options__DARKLUA_TYPE_ax&
ControlOptions__DARKLUA_TYPE_bM)return row(ScrollViewer.new(s,o))end,
AddPropertyGrid=function(_,o:Options__DARKLUA_TYPE_8&
ControlOptions__DARKLUA_TYPE_bM)return row(PropertyGrid.new(s,o))end,
AddTextBlock=function(_,o:Options__DARKLUA_TYPE_ao&
ControlOptions__DARKLUA_TYPE_bM)return row(TextBlock.new(s,o))end,
AddSelectableTextBlock=function(_,o:Options__DARKLUA_TYPE_ao&
ControlOptions__DARKLUA_TYPE_bM)return row(TextBlock.new(s,o,true))end,
AddToolbar=function(_,o:Options__DARKLUA_TYPE_al&ControlOptions__DARKLUA_TYPE_bM
)return visible(Toolbar.new(s,o))end,AddDataGrid=function(_,o:
Options__DARKLUA_TYPE_4&HintOptions__DARKLUA_TYPE_bL)return row(DataGrid.new(s,o
))end,AddPersonPicture=function(_,o:PersonOptions__DARKLUA_TYPE_V&
ControlOptions__DARKLUA_TYPE_bM)return row(Identity.person(s,o))end,AddInfoBadge
=function(_,o:BadgeOptions__DARKLUA_TYPE_U&ControlOptions__DARKLUA_TYPE_bM)
return row(Identity.info(s,o))end,AddGridView=function(_,o:
Options__DARKLUA_TYPE_aA&ControlOptions__DARKLUA_TYPE_bM)return row(Gallery.new(
s,o,false))end,AddFlipView=function(_,o:Options__DARKLUA_TYPE_aA&
ControlOptions__DARKLUA_TYPE_bM)return row(Gallery.new(s,o,true))end,
AddCalendarView=function(_,o:Options__DARKLUA_TYPE_aC&
ControlOptions__DARKLUA_TYPE_bM)return row(Pickers.inline(s,o))end,AddDatePicker
=function(_,o:Options__DARKLUA_TYPE_aC&ControlOptions__DARKLUA_TYPE_bM)return
row(Pickers.new(s,o,true,true))end,AddCalendarDatePicker=function(_,o:
Options__DARKLUA_TYPE_aC&ControlOptions__DARKLUA_TYPE_bM)return row(Pickers.new(
s,o,true))end,AddTimePicker=function(_,o:Options__DARKLUA_TYPE_aC&
ControlOptions__DARKLUA_TYPE_bM)return row(Pickers.new(s,o,false))end,
AddSelectorBar=function(_,o:Options__DARKLUA_TYPE_aB&
ControlOptions__DARKLUA_TYPE_bM)return row(SelectorBar.new(s,o))end,
AddDropDownButton=function(_,o:MenuOptions__DARKLUA_TYPE_Q&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.dropdown(s,o))end,
AddToggleButton=function(_,options:ToggleOptions__DARKLUA_TYPE_J&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.toggle(s,options))end,
AddMenuBar=function(_,options:BarOptions__DARKLUA_TYPE_P&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.bar(s,options))end,
AddToggleSplitButton=function(_,options:ToggleSplitOptions__DARKLUA_TYPE_R&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.toggleSplit(s,options))end,
AddSplitButton=function(_,options:SplitOptions__DARKLUA_TYPE_O&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.split(s,options))end,
AddHyperlinkButton=function(_,options:LinkOptions__DARKLUA_TYPE_K&
ControlOptions__DARKLUA_TYPE_bM)return row(Actions.link(s,options))end,
AddInfoBar=function(_,options:Options__DARKLUA_TYPE_bc&
ControlOptions__DARKLUA_TYPE_bM)return row(InfoBar.new(s,options))end,
AddCheckBox=function(_,options:CheckOptions__DARKLUA_TYPE_be&
ControlOptions__DARKLUA_TYPE_bM)return row(Choice.check(s,options))end,
AddRadioButtons=function(_,options:RadioOptions__DARKLUA_TYPE_bf&
ControlOptions__DARKLUA_TYPE_bM)return row(Choice.radio(s,options))end,
AddNumberBox=function(_,options:Options__DARKLUA_TYPE_bk&
ControlOptions__DARKLUA_TYPE_bM)return row(NumberBox.new(s,options))end,
AddRatingControl=function(_,options:RatingOptions__DARKLUA_TYPE_bj&
ControlOptions__DARKLUA_TYPE_bM)return row(Feedback.rating(s,options))end,
AddProgressBar=function(_,options:ProgressOptions__DARKLUA_TYPE_bh&
ControlOptions__DARKLUA_TYPE_bM)return row(Feedback.progress(s,options))end,
AddProgressRing=function(_,options:RingOptions__DARKLUA_TYPE_bi&
ControlOptions__DARKLUA_TYPE_bM)return row(Feedback.progressRing(s,options))end,
AddPasswordBox=function(_,options:PasswordOptions__DARKLUA_TYPE_bs&
ControlOptions__DARKLUA_TYPE_bM)return row(Input.password(s,options))end,
AddJsonEditor=function(_,options:Options__DARKLUA_TYPE_bw&
ControlOptions__DARKLUA_TYPE_bM)return row(JsonEditor.new(s,options))end,
AddTextArea=function(_,options:TextAreaOptions__DARKLUA_TYPE_bt&
ControlOptions__DARKLUA_TYPE_bM)return row(Input.textArea(s,options))end,
AddListView=function(_,options:Options__DARKLUA_TYPE_aV&
ControlOptions__DARKLUA_TYPE_bM)return row(ListView.new(s,options))end,
AddLogView=function(_,options:Options__DARKLUA_TYPE_aY&
ControlOptions__DARKLUA_TYPE_bM)return row(LogView.new(s,options))end,AddTabView
=function(_,options:Options__DARKLUA_TYPE_a2&ControlOptions__DARKLUA_TYPE_bM)
return row(TabView.new(s,options))end,AddSplitView=function(_,options:
Options__DARKLUA_TYPE_a5&ControlOptions__DARKLUA_TYPE_bM)return row(SplitView.
new(s,options))end,AddItemsRepeater=function(_,options:Options__DARKLUA_TYPE_a7<
any>&ControlOptions__DARKLUA_TYPE_bM)return row(ItemsRepeater.new(s,options))end
,AddAutoSuggestBox=function(_,options:Options__DARKLUA_TYPE_ac&
ControlOptions__DARKLUA_TYPE_bM)return row(AutoSuggest.new(s,options))end,
AddBreadcrumbBar=function(_,options:Options__DARKLUA_TYPE_aF&
ControlOptions__DARKLUA_TYPE_bM)return row(BreadcrumbBar.new(s,options))end,
AddCommandBar=function(_,options:Options__DARKLUA_TYPE_aI&
ControlOptions__DARKLUA_TYPE_bM)return visible(CommandBar.new(s,options))end,
AddPipsPager=function(_,options:PipsOptions__DARKLUA_TYPE_aK&
ControlOptions__DARKLUA_TYPE_bM)return row(NavigationExtras.pipsPager(s,options)
)end,AddSegmented=function(_,options:SegmentedOptions__DARKLUA_TYPE_aM&
ControlOptions__DARKLUA_TYPE_bM)return row(NavigationExtras.segmented(s,options)
)end,AddRangeSlider=function(_,options:Options__DARKLUA_TYPE_aN&
ControlOptions__DARKLUA_TYPE_bM)return row(RangeSlider.new(s,options))end,
AddTreeView=function(_,options:Options__DARKLUA_TYPE_aR&
ControlOptions__DARKLUA_TYPE_bM)return row(TreeView.new(s,options))end,AddTagBox
=function(_,options:Options__DARKLUA_TYPE_aT&ControlOptions__DARKLUA_TYPE_bM)
return row(TagBox.new(s,options))end,AddParagraph=function(_,options:
Options__DARKLUA_TYPE_bm&ControlOptions__DARKLUA_TYPE_bM)return row(Paragraph.
new(s,options))end,AddDivider=function(_,options:(
DividerOptions__DARKLUA_TYPE_bn&ControlOptions__DARKLUA_TYPE_bM)?)return row(
Paragraph.divider(s,options))end,AddButton=function(_,options:
Options__DARKLUA_TYPE_bo&ControlOptions__DARKLUA_TYPE_bM)return row(Button.new(s
,options))end,AddToggle=function(_,options:Options__DARKLUA_TYPE_ae&
ControlOptions__DARKLUA_TYPE_bM)return row(Toggle.new(s,options))end,AddSlider=
function(_,options:Options__DARKLUA_TYPE_bp&ControlOptions__DARKLUA_TYPE_bM)
return row(Slider.new(s,options))end,AddDropdown=function(_self:unknown,options:
Options__DARKLUA_TYPE_ai&ControlOptions__DARKLUA_TYPE_bM)return row(Dropdown.
new(s,options))end,AddInput=function(_,options:Options__DARKLUA_TYPE_br&
ControlOptions__DARKLUA_TYPE_bM)return row(Input.new(s,options))end,AddKeybind=
function(_,options:Options__DARKLUA_TYPE_by&ControlOptions__DARKLUA_TYPE_bM)
return row(Keybind.new(s,options))end,AddColorPalette=function(_,options:
PaletteOptions__DARKLUA_TYPE_bB&ControlOptions__DARKLUA_TYPE_bM)return row(
ColorPicker.palette(s,options))end,AddColorPicker=function(_,options:
Options__DARKLUA_TYPE_bz&ControlOptions__DARKLUA_TYPE_bM)return row(ColorPicker.
new(s,options))end,Destroy=function(_self:unknown)s.owner:Destroy()end}local raw
:any=result for key,fn in raw do if type(key)=='string'and string.sub(key,1,3)==
'Add'then raw[key]=function(self:unknown,...:any)s.lastRow=nil local handle=(fn
::(unknown,...unknown)->unknown)(self,...)decorate(s,...)return withState(s,
handle,(...))end end end return result end local function splitter(s:
Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_aa&ControlOptions__DARKLUA_TYPE_bM
)s.lastRow=nil local handle,pane=Splitter.new(s,o)decorate(s,o)return withState(
s,setmetatable({Controls=function(_:unknown,frame:Frame)return controls(pane(
frame))end},{__index=handle}),o)end local function withSplitters(s:
Scope__DARKLUA_TYPE_E)return setmetatable({AddSplitter=function(_:unknown,o:
Options__DARKLUA_TYPE_aa&ControlOptions__DARKLUA_TYPE_bM)return splitter(s,o)end
,AddGridSplitter=function(_:unknown,o:Options__DARKLUA_TYPE_aa&
ControlOptions__DARKLUA_TYPE_bM)return splitter(s,o)end},{__index=controls(s)})
end local CHEVRON_WIDTH=36 local ITEM_INDENT=42 local function expander(parent:
Scope__DARKLUA_TYPE_E,o:ExpanderOptions__DARKLUA_TYPE_bK,settings:boolean?)local
s=UI.row(parent,o.Title,0)local header=UI.plainButton(s,s.host,'Expand_'..o.
Title,UDim2.new(1,-8,0,48))header.Position=UDim2.fromOffset(4,4)local hover,down
=UI.pointer(s,header)local measured:GuiObject?=nil if(settings or o.Trailing)and
not o.HeaderBuilder then local host=UI.frame(s,s.host,'SettingsHeader',UDim2.
new(1,-CHEVRON_WIDTH,0,0))local row=UI.row(UI.child(s,host),o.Title,60,o.Icon,o.
Description,not o.Trailing,16,nil,nil,parent.cards==true)measured=row.host if o.
Trailing then trailing(row,o.Trailing)end elseif o.HeaderBuilder then local
content=UI.frame(s,header,'CustomHeader',UDim2.new(1,-54,1,0))content.Position=
UDim2.fromOffset(12,0)o.HeaderBuilder(content)else local icon=UI.icon(s,header,o
.Icon,14,14,nil,20)local inset=if icon then 54 else 12 local title=UI.label(s,
header,o.Title,false)title.Position=UDim2.fromOffset(inset,0)title.Size=UDim2.
new(1,-inset-42,1,0)title.TextWrapped=true if o.Description then title.Position=
UDim2.fromOffset(inset,4)title.Size=UDim2.new(1,-inset-42,0,20)local caption=UI.
label(s,header,o.Description,true)caption.TextSize=Theme.Typography.CaptionSize
caption.Position=UDim2.fromOffset(inset,24)caption.Size=UDim2.new(1,-inset-42,0,
18)end end local plate=UI.frame(s,header,'ChevronPlate',UDim2.fromOffset(32,32))
plate.AnchorPoint=Vector2.new(1,0.5)plate.Position=UDim2.new(1,-4,0.5,0)UI.
round(s,plate,Theme.Radius.Control)UI.paint(s,function(p)plate.BackgroundColor3=
if down()then p.SubtleFillPressed else p.SubtleFillHover plate.
BackgroundTransparency=if down()then p.SubtleFillPressedTransparency elseif
hover()then p.SubtleFillHoverTransparency else 1 end)local arrow=UI.glyph(s,
plate,'down',10,10,nil,12)local clip=UI.frame(s,s.host,'ExpanderClip',UDim2.new(
1,0,0,0))if parent.cards then local corner=UI.corner(s.owner,clip,Theme.Radius.
Control)corner.TopLeftRadius=UDim.new(0,0)corner.TopRightRadius=UDim.new(0,0)end
clip.Position=UDim2.fromOffset(0,56)clip.ClipsDescendants=true local line=UI.
cardDivider(s,clip,'ExpanderRule')line.ZIndex=2 clip.BackgroundTransparency=0.48
UI.paint(s,function(p)clip.BackgroundColor3=p.LayerFillDefault end)local body=UI
.frame(s,clip,'ExpandedContent',UDim2.new(1,0,0,0))local bleed:(()->(number,
number))?=nil if settings then local leftInset,setLeft=Flux.signal(0)local
rightInset,setRight=Flux.signal(0)local function place()local width=s.host.
AbsoluteSize.X/s.ctx.scale()local left=if width>=350+CHEVRON_WIDTH then
ITEM_INDENT else 0 local right=if width>=420 then CHEVRON_WIDTH else 0 setLeft(
left)setRight(right)body.Position=UDim2.fromOffset(left,0)body.Size=UDim2.new(1,
-left-right,0,0)end Flux.effect(s.owner,place)s.owner:Give(s.host:
GetPropertyChangedSignal('AbsoluteSize'):Connect(place))bleed=function()return
leftInset(),rightInset()end end body.AutomaticSize=Enum.AutomaticSize.Y local
list=UI.list(s,body,0)local child:Scope__DARKLUA_TYPE_E={host=body,owner=s.owner
,ctx=s.ctx,dividers={},enabled=s.enabled,bleed=bleed}local opened=o.Default==
true local amount=if opened then 1 else 0 local function layout()local height=
math.round((list.AbsoluteContentSize or Vector2.zero).Y/s.ctx.scale()*amount)
clip.Size=UDim2.new(1,0,0,height)clip.Visible=amount>0 local top=if measured
then measured.Size.Y.Offset else 56 if measured then header.Size=UDim2.new(1,-8,
0,top-8)clip.Position=UDim2.fromOffset(0,top)end s.host.Size=UDim2.new(1,0,0,top
+height)arrow.Rotation=180*amount end if measured then s.owner:Give(measured:
GetPropertyChangedSignal('Size'):Connect(layout))end s.owner:Give(list:
GetPropertyChangedSignal('AbsoluteContentSize'):Connect(layout))Flux.effect(s.
owner,layout)local move=UI.transition(s.owner,amount,function(t)amount=t layout(
)end,false,s.ctx.motion)local function set(v:boolean)if opened==v or s.owner:
IsDestroyed()then return end local anchor=s.ctx.popupAnchor if not v and anchor
and anchor:IsDescendantOf(body)then UI.dismiss(s.ctx)end opened=v move(if v then
1 else 0,if v then Theme.Motion.Slide else Theme.Motion.Control)if o.Callback
then o.Callback(v)end end s.owner:Give(header.Activated:Connect(function()set(
not opened)end))return{Content=withSplitters(child),GetValue=function(_:unknown)
return opened end,SetValue=function(_,v:boolean)set(v)end,Destroy=function(_:
unknown)s.owner:Destroy()end}end local function new(parent:Scope__DARKLUA_TYPE_E
,o:Options__DARKLUA_TYPE_bJ?,column:(()->GuiObject)?)local s=UI.child(parent)s.
ctx.sequence+=1 local group=UI.frame(s,parent.host,'Section',UDim2.new(1,0,0,0))
if column then Flux.effect(s.owner,function()group.Parent=column()end)end group.
AutomaticSize=Enum.AutomaticSize.Y group.LayoutOrder=s.ctx.sequence Flux.create(
s.owner,'UISizeConstraint',group,function(c:UISizeConstraint)c.MaxSize=Vector2.
new(if s.page and s.page.wide then 100000 else 1000,100000)end)UI.list(s,group,8
)local title=if o then o.Title else nil local description=if o then o.
Description else nil if(title and title~='')or(description and description~='')
then local head=UI.frame(s,group,'Header',UDim2.new(1,0,0,0))head.AutomaticSize=
Enum.AutomaticSize.Y head.LayoutOrder=0 UI.list(s,head,2)Flux.create(s.owner,
'UIPadding',head,function(p:UIPadding)p.PaddingBottom=UDim.new(0,2)end)if title
and title~=''then local header=UI.label(s,head,title,false)header.FontFace=Theme
.Typography.SemiBoldFace header.TextSize=Theme.Typography.SectionSize UI.wrap(
header)end if description and description~=''then local desc=UI.label(s,head,
description,true,'SectionDescription')desc.LayoutOrder=1 UI.wrap(desc)end end
local layout:Layout__DARKLUA_TYPE_bI=(if o then o.Layout else nil)or(if s.page
and s.page.wide then'Group'else'Cards')assert(layout=='Cards'or layout=='Group',
'Section Layout must be Cards or Group')if layout=='Cards'then local rows=UI.
frame(s,group,'CardRows',UDim2.new(1,0,0,0))rows.LayoutOrder=1 rows.
AutomaticSize=Enum.AutomaticSize.Y UI.list(s,rows,4)s.cards=true s.host=rows
else local card=UI.frame(s,group,'Card',UDim2.new(1,0,0,0))card.LayoutOrder=1
card.AutomaticSize=Enum.AutomaticSize.Y UI.round(s,card,Theme.Radius.Surface)
card.BackgroundTransparency=0 local rows=UI.frame(s,card,'CardRows',UDim2.new(1,
0,0,0))rows.AutomaticSize=Enum.AutomaticSize.Y UI.list(s,rows,0)local border=UI.
frame(s,card,'CardBorder',UDim2.fromScale(1,1))border.ZIndex=2 UI.round(s,border
,Theme.Radius.Surface)local stroke=UI.hairline(s.owner,border,s.ctx.scale)s.
dividers={}UI.paint(s,function(p)card.BackgroundColor3=p.CardFillDefault stroke.
Color=p.CardStroke end)s.host=rows end return setmetatable({AddSettingsExpander=
function(_:unknown,options:SettingsExpanderOptions__DARKLUA_TYPE_bQ&
ControlOptions__DARKLUA_TYPE_bM)s.lastRow=nil local handle=row(expander(s,
options,true))decorate(s,options)return withState(s,handle,options)end,
AddExpander=function(_:unknown,options:ExpanderOptions__DARKLUA_TYPE_bK&
ControlOptions__DARKLUA_TYPE_bM)s.lastRow=nil local handle=row(expander(s,
options))decorate(s,options)return withState(s,handle,options)end},{__index=
withSplitters(s)})end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.aa():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.aa if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.aa=v end return v.c end end end type
Section__DARKLUA_TYPE_bR=typeof(__DARKLUA_BUNDLE_MODULES.aa().new(nil::any,nil))
type SettingsExpanderHandle__DARKLUA_TYPE_bS=typeof(((nil::any)::
Section__DARKLUA_TYPE_bR):AddSettingsExpander({Title=''}))type
Palette__DARKLUA_TYPE_bT=typeof(table.freeze((nil::any)::Palette__DARKLUA_TYPE_c
))type BadgeKind__DARKLUA_TYPE_bU=BadgeKind__DARKLUA_TYPE_S type
BadgeValue__DARKLUA_TYPE_bV=BadgeValue__DARKLUA_TYPE_T type
Options__DARKLUA_TYPE_bW={Title:string,Icon:string?,Badge:
BadgeValue__DARKLUA_TYPE_bV?,BadgeKind:BadgeKind__DARKLUA_TYPE_bU?,Columns:
number?,Footer:boolean?,FullWidth:boolean?}type Tab__DARKLUA_TYPE_bX={Content:
ScrollingFrame,AddSection:(self:Tab__DARKLUA_TYPE_bX,options:
Options__DARKLUA_TYPE_bJ?)->Section__DARKLUA_TYPE_bR,SetBadge:(self:
Tab__DARKLUA_TYPE_bX,value:BadgeValue__DARKLUA_TYPE_bV,kind:
BadgeKind__DARKLUA_TYPE_bU?)->(),GetBadge:(self:Tab__DARKLUA_TYPE_bX)->(
BadgeValue__DARKLUA_TYPE_bV,BadgeKind__DARKLUA_TYPE_bU),Select:(self:
Tab__DARKLUA_TYPE_bX)->(),IsSelected:(self:Tab__DARKLUA_TYPE_bX)->boolean,
Destroy:(self:Tab__DARKLUA_TYPE_bX)->()}type GroupOptions__DARKLUA_TYPE_bY={
Title:string,Icon:string?,Expanded:boolean?,Page:boolean?,Columns:number?,
FullWidth:boolean?}type Group__DARKLUA_TYPE_bZ={Page:Tab__DARKLUA_TYPE_bX?,
AddTab:(self:Group__DARKLUA_TYPE_bZ,options:Options__DARKLUA_TYPE_bW)->
Tab__DARKLUA_TYPE_bX,AddGroup:(self:Group__DARKLUA_TYPE_bZ,options:
GroupOptions__DARKLUA_TYPE_bY)->Group__DARKLUA_TYPE_bZ,SetExpanded:(self:
Group__DARKLUA_TYPE_bZ,value:boolean)->(),IsExpanded:(self:
Group__DARKLUA_TYPE_bZ)->boolean,Destroy:(self:Group__DARKLUA_TYPE_bZ)->()}type
Header__DARKLUA_TYPE_b_={SetTitle:(self:Header__DARKLUA_TYPE_b_,title:string)->(
),Destroy:(self:Header__DARKLUA_TYPE_b_)->()}type Separator__DARKLUA_TYPE_b0={
Destroy:(self:Separator__DARKLUA_TYPE_b0)->()}type Page__DARKLUA_TYPE_b1={Title:
string,Group:string?,Tab:Tab__DARKLUA_TYPE_bX}type Item__DARKLUA_TYPE_b2={button
:TextButton,setActive:(boolean)->(),setIndent:(number)->(),setBadge:(
BadgeValue__DARKLUA_TYPE_bV,BadgeKind__DARKLUA_TYPE_bU)->()}type
Node__DARKLUA_TYPE_b3={button:GuiObject,entry:any?,group:any?}type
GroupEntry__DARKLUA_TYPE_b4={owner:Maid__DARKLUA_TYPE_s,item:
Item__DARKLUA_TYPE_b2,title:string,icon:string?,parent:
GroupEntry__DARKLUA_TYPE_b4?,children:{Node__DARKLUA_TYPE_b3},page:any?,handle:
any,pageToggle:GuiObject?,expanded:boolean,amount:number,chevron:Frame,closed:
Frame,opened:Frame,move:(number,number,number?)->()}type Entry__DARKLUA_TYPE_b5=
{button:TextButton,handle:Tab__DARKLUA_TYPE_bX,owner:Maid__DARKLUA_TYPE_s,title:
string,icon:string?,group:GroupEntry__DARKLUA_TYPE_b4?,own:
GroupEntry__DARKLUA_TYPE_b4?}type Top__DARKLUA_TYPE_b6={button:TextButton,title:
string,entry:Entry__DARKLUA_TYPE_b5?,group:GroupEntry__DARKLUA_TYPE_b4?}type
Kind__DARKLUA_TYPE_b7='Info'|'Success'|'Warning'|'Error'type
Segment__DARKLUA_TYPE_b8={Text:string?,Icon:string?,Progress:number?,Busy:
boolean?,Kind:Kind__DARKLUA_TYPE_b7?,Tooltip:string?,Separator:boolean?,Width:(
number|'Auto')?}type Options__DARKLUA_TYPE_b9={Segments:{
Segment__DARKLUA_TYPE_b8}}type Handle__DARKLUA_TYPE_ca={SetSegments:(unknown,{
Segment__DARKLUA_TYPE_b8})->(),Destroy:(unknown)->()}type Cell__DARKLUA_TYPE_cb=
{key:string,scope:Scope__DARKLUA_TYPE_E,frame:Frame,update:(
Segment__DARKLUA_TYPE_b8)->()}type Action__DARKLUA_TYPE_cc={Title:string,
Callback:(()->())?}type Options__DARKLUA_TYPE_cd={Title:string,Content:string,
Icon:string?,Anchor:GuiObject?,TailVisible:boolean?,Placement:('Top'|'Bottom'|
'Left'|'Right'|'Center'|'Auto'|'TopLeft'|'TopRight'|'BottomLeft'|'BottomRight'|
'LeftTop'|'LeftBottom'|'RightTop'|'RightBottom')?,Primary:
Action__DARKLUA_TYPE_cc?,Secondary:Action__DARKLUA_TYPE_cc?}type
Action__DARKLUA_TYPE_ce={Title:string,Callback:(()->())?}type
Options__DARKLUA_TYPE_cf={Title:string,Content:string,Primary:
Action__DARKLUA_TYPE_ce,Secondary:Action__DARKLUA_TYPE_ce?,Close:
Action__DARKLUA_TYPE_ce?,Default:('Primary'|'Secondary'|'Close')?}type
Options__DARKLUA_TYPE_cg={Placeholder:string?,Suggestions:{string}?,Callback:((
string)->())?,QuerySubmitted:((string)->())?}type Config__DARKLUA_TYPE_ch={
header:Frame,drag:Frame,options:Options__DARKLUA_TYPE_cg,pages:()->{
Page__DARKLUA_TYPE_b1},onNavigate:()->(),title:TextLabel,ink:(typeof(Theme.Dark)
)->Color3,backing:(typeof(Theme.Dark))->Color3,inset:number,leading:number,
captions:number,capture:(Frame)->()}type Handle__DARKLUA_TYPE_ci={layout:(number
)->()}type Backdrop__DARKLUA_TYPE_cj='Solid'|'Mica'|'Acrylic'type
Motion__DARKLUA_TYPE_ck='Full'|'Reduced'|'Off'type Channels__DARKLUA_TYPE_cl={
number}type Settings__DARKLUA_TYPE_cm={Theme:Name__DARKLUA_TYPE_e,Accent:(
Channels__DARKLUA_TYPE_cl|{[string]:Channels__DARKLUA_TYPE_cl})?,AccentTitleBar:
boolean,Backdrop:Backdrop__DARKLUA_TYPE_cj,GlassBlur:boolean?,
TransparencyEffects:boolean?,Motion:Motion__DARKLUA_TYPE_ck?,Scale:number?,
RecentColors:{string}?}type Gesture__DARKLUA_TYPE_cw={input:InputObject,edge:
Vector2?,start:Vector2,pos:Vector2,size:Vector2}type
AppearanceSettings__DARKLUA_TYPE_cn=Settings__DARKLUA_TYPE_cm type
Backdrop__DARKLUA_TYPE_co=Backdrop__DARKLUA_TYPE_cj type
SearchOptions__DARKLUA_TYPE_cp=Options__DARKLUA_TYPE_cg type
FlyoutOptions__DARKLUA_TYPE_cq={Anchor:GuiObject,Width:number?,Height:number?,
Build:(content:Frame,close:()->())->(),Paint:((Frame,typeof(Theme.Dark))->())?}
type Placement__DARKLUA_TYPE_cr={X:number?,Y:number?,Width:number,Height:number,
Maximized:boolean?}type NotificationPosition__DARKLUA_TYPE_cs=
Position__DARKLUA_TYPE_a9 type Options__DARKLUA_TYPE_ct={Parent:Instance?,Title:
string,Subtitle:string?,Icon:string?,Theme:Name__DARKLUA_TYPE_e?,Accent:
Accent__DARKLUA_TYPE_b?,AccentTitleBar:boolean?,Acrylic:boolean?,GlassBlur:
boolean?,Backdrop:Backdrop__DARKLUA_TYPE_cj?,TransparencyEffects:boolean?,
AppearanceChanged:((Settings__DARKLUA_TYPE_cm)->())?,Size:Vector2?,Scale:number?
,Motion:MotionMode__DARKLUA_TYPE_x?,DisplayOrder:number?,ToggleKey:(Enum.KeyCode
|Enum.UserInputType)?,NotificationPosition:Position__DARKLUA_TYPE_a9?,
PlacementChanged:((Placement__DARKLUA_TYPE_cr)->())?,Resizable:boolean?,
SidebarCollapsed:boolean?,NavigationMode:('Left'|'Top')?,Search:(boolean|
SearchOptions__DARKLUA_TYPE_cp)?,BackButton:boolean?,Profile:{Name:string,Detail
:string,Image:string?}?}type Window__DARKLUA_TYPE_cu={Content:Frame,Notify:(self
:Window__DARKLUA_TYPE_cu,config:Options__DARKLUA_TYPE_a8)->
Handle__DARKLUA_TYPE_F,Dialog:(self:Window__DARKLUA_TYPE_cu,config:
Options__DARKLUA_TYPE_cf)->Handle__DARKLUA_TYPE_F,TeachingTip:(self:
Window__DARKLUA_TYPE_cu,config:Options__DARKLUA_TYPE_cd)->Handle__DARKLUA_TYPE_F
,MenuFlyout:(self:Window__DARKLUA_TYPE_cu,config:
MenuFlyoutOptions__DARKLUA_TYPE_N)->Handle__DARKLUA_TYPE_F,CommandBarFlyout:(
self:Window__DARKLUA_TYPE_cu,config:FlyoutOptions__DARKLUA_TYPE_aJ)->
Handle__DARKLUA_TYPE_F,Flyout:(self:Window__DARKLUA_TYPE_cu,config:
FlyoutOptions__DARKLUA_TYPE_cq)->Handle__DARKLUA_TYPE_F,AddAccelerator:(self:
Window__DARKLUA_TYPE_cu,chord:string,callback:()->())->Handle__DARKLUA_TYPE_F,
GoBack:(self:Window__DARKLUA_TYPE_cu)->boolean,CanGoBack:(self:
Window__DARKLUA_TYPE_cu)->boolean,Navigation:Frame,AddStatusBar:(
Window__DARKLUA_TYPE_cu,Options__DARKLUA_TYPE_b9)->Handle__DARKLUA_TYPE_ca,
AddTab:(self:Window__DARKLUA_TYPE_cu,options:Options__DARKLUA_TYPE_bW)->
Tab__DARKLUA_TYPE_bX,AddGroup:(self:Window__DARKLUA_TYPE_cu,options:
GroupOptions__DARKLUA_TYPE_bY)->Group__DARKLUA_TYPE_bZ,AddHeader:(self:
Window__DARKLUA_TYPE_cu,title:string)->Header__DARKLUA_TYPE_b_,AddSeparator:(
self:Window__DARKLUA_TYPE_cu)->Separator__DARKLUA_TYPE_b0,SelectTab:(self:
Window__DARKLUA_TYPE_cu,target:number|string|Tab__DARKLUA_TYPE_bX)->boolean,
GetSelectedTab:(self:Window__DARKLUA_TYPE_cu)->Tab__DARKLUA_TYPE_bX?,SetMotion:(
self:Window__DARKLUA_TYPE_cu,mode:MotionMode__DARKLUA_TYPE_x)->(),GetAppearance:
(self:Window__DARKLUA_TYPE_cu)->Settings__DARKLUA_TYPE_cm,ApplyAppearance:(self:
Window__DARKLUA_TYPE_cu,settings:Settings__DARKLUA_TYPE_cm)->(),GetPalette:(self
:Window__DARKLUA_TYPE_cu)->typeof(Theme.Dark),GetTransparencyEffects:(self:
Window__DARKLUA_TYPE_cu)->boolean,GetMotion:(self:Window__DARKLUA_TYPE_cu)->
MotionMode__DARKLUA_TYPE_x,SetScale:(self:Window__DARKLUA_TYPE_cu,factor:number?
)->(),GetScale:(self:Window__DARKLUA_TYPE_cu)->number,SetTheme:(self:
Window__DARKLUA_TYPE_cu,name:Name__DARKLUA_TYPE_e)->(),GetTheme:(self:
Window__DARKLUA_TYPE_cu)->Name__DARKLUA_TYPE_e,SetAccent:(self:
Window__DARKLUA_TYPE_cu,color:Accent__DARKLUA_TYPE_b?)->(),GetAccent:(self:
Window__DARKLUA_TYPE_cu)->Color3,GetResolvedAccent:(self:Window__DARKLUA_TYPE_cu
)->Color3,SetAccentTitleBar:(self:Window__DARKLUA_TYPE_cu,enabled:boolean)->(),
GetAccentTitleBar:(self:Window__DARKLUA_TYPE_cu)->boolean,SetTitle:(self:
Window__DARKLUA_TYPE_cu,title:string)->(),SetVisible:(self:
Window__DARKLUA_TYPE_cu,value:boolean)->(),IsVisible:(self:
Window__DARKLUA_TYPE_cu)->boolean,SetMinimized:(self:Window__DARKLUA_TYPE_cu,
value:boolean)->(),SetSidebarCollapsed:(self:Window__DARKLUA_TYPE_cu,value:
boolean)->(),SetToggleKey:(self:Window__DARKLUA_TYPE_cu,key:(Enum.KeyCode|Enum.
UserInputType)?)->(),GetToggleKey:(self:Window__DARKLUA_TYPE_cu)->(Enum.KeyCode|
Enum.UserInputType)?,SetNotificationPosition:(self:Window__DARKLUA_TYPE_cu,
position:Position__DARKLUA_TYPE_a9)->(),GetPlacement:(self:
Window__DARKLUA_TYPE_cu)->Placement__DARKLUA_TYPE_cr,SetPlacement:(self:
Window__DARKLUA_TYPE_cu,placement:Placement__DARKLUA_TYPE_cr)->(),Destroy:(self:
Window__DARKLUA_TYPE_cu)->()}type FocusEntry__DARKLUA_TYPE_cv={setActive:(
boolean)->(),gui:ScreenGui,base:number}do do local function __modImpl()local
Actions=__DARKLUA_BUNDLE_MODULES.k()local Identity=__DARKLUA_BUNDLE_MODULES.l()
local Section=__DARKLUA_BUNDLE_MODULES.aa()local UI=__DARKLUA_BUNDLE_MODULES.i()
local _Maid=__DARKLUA_BUNDLE_MODULES.d()local Flux=__DARKLUA_BUNDLE_MODULES.h()
local Theme=__DARKLUA_BUNDLE_MODULES.a()local Layout=__DARKLUA_BUNDLE_MODULES.f(
)local create=Flux.create local motion=Theme.Motion local ITEM_HEIGHT=36 local
ITEM_GAP=4 local ITEM_STRIDE=ITEM_HEIGHT+ITEM_GAP local HEADER_HEIGHT=40 local
SEPARATOR_HEIGHT=8 local INDENT=28 local OPEN_WIDTH=140 local function depthOf(
group:GroupEntry__DARKLUA_TYPE_b4?):number local depth=0 while group do depth+=1
group=group.parent end return depth end local function indentFor(group:
GroupEntry__DARKLUA_TYPE_b4?,icon:string?):number return(depthOf(group)-(if icon
and icon~=''then 0 else 1))*INDENT end local function list(owner:
Maid__DARKLUA_TYPE_s,parent:Frame,name:string,inset:number,gap:number):
ScrollingFrame local scroll=create(owner,'ScrollingFrame',parent,function(s:
ScrollingFrame)s.Name=name s.BackgroundTransparency=1 s.BorderSizePixel=0 s.
Position=UDim2.fromOffset(inset,inset)s.Size=UDim2.new(1,-2*inset,1,-2*inset)s.
ScrollingDirection=Enum.ScrollingDirection.Y s.CanvasSize=UDim2.fromOffset(0,0)s
.AutomaticCanvasSize=Enum.AutomaticSize.Y s.Visible=false end)create(owner,
'UIListLayout',scroll,function(layout:UIListLayout)layout.SortOrder=Enum.
SortOrder.LayoutOrder layout.Padding=UDim.new(0,gap)end)return scroll end local
function attach(parent:Maid__DARKLUA_TYPE_s,navigation:Frame,content:Frame,ctx:
Context__DARKLUA_TYPE_z,profile:boolean,onInvoke:()->(),horizontal:boolean?)
local rail=list(parent,navigation,'TabList',4,ITEM_GAP)local footer=list(parent,
navigation,'FooterItems',4,ITEM_GAP)rail.Selectable=false footer.Selectable=
false local railPad=create(parent,'UIPadding',rail,function()end)local footCount
=0 if horizontal then for _,bar in{rail,footer}do bar.ScrollingDirection=Enum.
ScrollingDirection.X bar.AutomaticCanvasSize=Enum.AutomaticSize.X local layout=
bar:FindFirstChildOfClass('UIListLayout')if layout then layout.FillDirection=
Enum.FillDirection.Horizontal end end end local navScope:Scope__DARKLUA_TYPE_E={
owner=parent,ctx=ctx,host=navigation}local lane=UI.frame(navScope,navigation,
'IndicatorLane',rail.Size)lane.ClipsDescendants=true lane.ZIndex=3 local pill=UI
.frame(navScope,lane,'Indicator',UDim2.fromOffset(3,16))pill.AnchorPoint=Vector2
.new(0,0.5)pill.BackgroundTransparency=0 pill.Visible=false UI.round(navScope,
pill,'Pill')local tooltip=create(parent,'TextLabel',ctx.view,function(l:
TextLabel)l.Name='NavTooltip'l.Visible=false l.Active=false l.ZIndex=90 l.
BackgroundTransparency=0 l.BorderSizePixel=0 l.Font=Theme.Typography.Body l.
FontFace=Theme.Typography.BodyFace l.TextSize=Theme.Typography.CaptionSize l.
TextXAlignment=Enum.TextXAlignment.Center l.Size=UDim2.fromOffset(64,28)end)UI.
corner(parent,tooltip,Theme.Radius.Control)UI.tooltipShadow({owner=parent,ctx=
ctx,host=navigation},tooltip)local tooltipStroke=UI.hairline(parent,tooltip,ctx.
scale)local tooltipOwner:Entry__DARKLUA_TYPE_b5?=nil local function hideTooltip(
ownerEntry:Entry__DARKLUA_TYPE_b5?)if ownerEntry==nil or tooltipOwner==
ownerEntry then tooltipOwner=nil tooltip.Visible=false end end local function
showTooltip(ownerEntry:Entry__DARKLUA_TYPE_b5,button:TextButton,labelText:string
)local factor=ctx.scale()if navigation.AbsoluteSize.X/factor>=OPEN_WIDTH then
hideTooltip(ownerEntry)return end tooltipOwner=ownerEntry tooltip.Text=labelText
local bounds=UI.measure(labelText,tooltip.TextSize,tooltip.FontFace,Vector2.new(
320,28))local w=math.max(40,math.ceil(bounds.X)+18)local viewSize=ctx.view.
AbsoluteSize/factor local x=(button.AbsolutePosition.X+button.AbsoluteSize.X-ctx
.view.AbsolutePosition.X)/factor+8 local y=(button.AbsolutePosition.Y+button.
AbsoluteSize.Y*0.5-ctx.view.AbsolutePosition.Y)/factor-14 tooltip.Size=UDim2.
fromOffset(w,28)tooltip.Position=Layout.pixels(Vector2.new(math.clamp(x,4,math.
max(4,viewSize.X-w-4)),math.clamp(y,4,math.max(4,viewSize.Y-32))),ctx.view.
AbsoluteSize,factor)tooltip.Visible=true end local entries:{
Entry__DARKLUA_TYPE_b5}={}local groups:{GroupEntry__DARKLUA_TYPE_b4}={}local
tops:{Top__DARKLUA_TYPE_b6}={}local rows:{GuiObject}={}local roots:{
Node__DARKLUA_TYPE_b3}={}local function renumber()local order=0 local function
walk(nodes:{Node__DARKLUA_TYPE_b3})for _,node in nodes do order+=1 node.button.
LayoutOrder=order local group:GroupEntry__DARKLUA_TYPE_b4?=node.group if group
then walk(group.children)end end end walk(roots)end local function addNode(owner
:Maid__DARKLUA_TYPE_s,group:GroupEntry__DARKLUA_TYPE_b4?,node:
Node__DARKLUA_TYPE_b3)local siblings=if group then group.children else roots
table.insert(siblings,node)owner:Give(function()local index=table.find(siblings,
node)if index then table.remove(siblings,index)end end)renumber()end local
current,choose=Flux.signal(nil::Entry__DARKLUA_TYPE_b5?)local history:{
Entry__DARKLUA_TYPE_b5}={}local canGoBack,setCanGoBack=Flux.signal(false)local
returning=false local function syncHistory()while#history>0 and history[#history
]==current()do table.remove(history)end setCanGoBack(#history>0)end local
function paneOpen():boolean return navigation.AbsoluteSize.X/ctx.scale()>=
OPEN_WIDTH end local function anchor(entry:Entry__DARKLUA_TYPE_b5):TextButton
local button,group=entry.button,entry.group while group and(horizontal or button
.Visible==false)do button,group=group.item.button,group.parent end return button
end local function childItems(group:GroupEntry__DARKLUA_TYPE_b4):{
MenuItem__DARKLUA_TYPE_M}local items:{MenuItem__DARKLUA_TYPE_M}={}local function
pageItem(entry:Entry__DARKLUA_TYPE_b5)table.insert(items,{Title=entry.title,Icon
=entry.icon,Callback=function()entry.handle:Select()onInvoke()end})end if group.
page then pageItem(group.page)if#group.children>0 then table.insert(items,{
Separator=true})end end for _,node in group.children do local sub:
GroupEntry__DARKLUA_TYPE_b4?=node.group if node.entry then pageItem(node.entry)
elseif sub then local nested=childItems(sub)if#nested>0 then table.insert(items,
{Title=sub.title,Icon=sub.icon,Items=nested})end end end return items end local
overflow:{MenuItem__DARKLUA_TYPE_M}={}local natural:{[GuiObject]:number}={}local
more:TextButton?=nil if horizontal then local button=UI.ghostButton(navScope,
navigation,'NavigationOverflow',UDim2.fromOffset(36,36))UI.glyph(navScope,button
,'more',10,10,nil,16)UI.tooltip(navScope,button,'More pages')parent:Give(button.
Activated:Connect(function()if#overflow>0 then Actions.menuFlyout(navScope,{
Anchor=button,Items=overflow})end end))more=button end local function
positionRail()local width=navigation.AbsoluteSize.X/ctx.scale()local collapsed=
width<OPEN_WIDTH local fraction=math.clamp((width-Layout.Rail)/(176-Layout.Rail)
,0,1)local top=if profile then 8+math.round(56*fraction)else 8 local edge=4+math
.round(4*fraction)rail.Position=UDim2.fromOffset(edge,top)footer.Visible=
footCount>0 local wanted=footCount*ITEM_STRIDE if horizontal then wanted=0 for _
,v in entries do if v.button.Parent==footer then wanted+=natural[v.button]+
ITEM_GAP end end end local reserve=math.min(wanted,math.floor((if horizontal
then width else navigation.AbsoluteSize.Y/ctx.scale())*0.45))if horizontal and
more then local endPad=if profile then 52 else 4 local space=math.max(0,width-
endPad-reserve-4)local buttons:{Top__DARKLUA_TYPE_b6}={}for _,v in tops do if v.
button.Parent==rail then table.insert(buttons,v)end end local total=-ITEM_GAP
for _,v in buttons do total+=natural[v.button]+ITEM_GAP end local usable=math.
max(1,space-(if total>space then 40 else 0))local selected=current()local active
:number?=nil if selected then local shownBy=anchor(selected)for i,v in buttons
do if v.button==shownBy then active=i end end end local fits:{[number]:boolean}=
{}local filled=0 local function fill(kept:number?)table.clear(fits)filled=0 if
kept then fits[kept]=true filled=natural[buttons[kept].button]+ITEM_GAP end for
i,v in buttons do if i~=kept then local wide=natural[v.button]if filled+wide>
usable then break end fits[i]=true filled+=wide+ITEM_GAP end end end fill(nil)if
#buttons>0 and(next(fits)==nil or(active and not fits[active]))then fill(active
or 1)end table.clear(overflow)for i,v in buttons do local shown=fits[i]==true v.
button.Visible=shown v.button.Size=UDim2.fromOffset(math.min(natural[v.button],
usable),ITEM_HEIGHT)if not shown then local entry,group=v.entry,v.group if group
and group.page and#group.children==0 then entry,group=group.page,nil end local
target:Entry__DARKLUA_TYPE_b5?=entry table.insert(overflow,{Title=v.title,Items=
if group then childItems(group)else nil,Callback=if target then function()target
.handle:Select()onInvoke()end else nil})end end more.Visible=#overflow>0 more.
Position=UDim2.fromOffset(4+math.min(filled,usable),6)rail.Position=UDim2.
fromOffset(4,6)rail.Size=UDim2.new(0,usable,1,-12)footer.Position=UDim2.new(1,-
reserve-endPad,0,6)footer.Size=UDim2.new(0,reserve,1,-12)else local below=if
footCount>0 then 8+reserve else 0 railPad.PaddingBottom=UDim.new(0,if footCount>
0 then 0 else 8)rail.Size=UDim2.new(1,-edge*2,1,-top-below)footer.Position=UDim2
.new(0,edge,1,-reserve-8)footer.Size=UDim2.new(1,-edge*2,0,reserve)end lane.
Position=rail.Position lane.Size=if footCount>0 then UDim2.new(1,-edge*2,1,if
horizontal then-12 else-top-8)else rail.Size if not collapsed or width<Layout.
Rail then hideTooltip(nil)end end positionRail()parent:Give(navigation:
GetPropertyChangedSignal('AbsoluteSize'):Connect(positionRail))rail.Visible=true
UI.adaptiveScroll(navScope,rail,2)UI.adaptiveScroll(navScope,footer,2)local
offset,travel=0,0 local function placeIndicator()local item=current()pill.
Visible=item~=nil if item then local button=anchor(item)if horizontal then pill.
Size=UDim2.fromOffset(16,3)pill.Position=UDim2.fromOffset(math.round((button.
AbsolutePosition.X-rail.AbsolutePosition.X)/ctx.scale()+(button.Size.X.Offset-16
)/2),ITEM_HEIGHT-2)return end local y=(button.AbsolutePosition.Y-rail.
AbsolutePosition.Y)/ctx.scale()pill.Position=UDim2.fromOffset(0,math.round(y+
ITEM_HEIGHT/2+offset))end end local moveIndicator=UI.transition(parent,1,
function(t)offset=travel*(1-t)local stretch=math.min(math.abs(travel)*0.55,28)*4
*t*(1-t)pill.Size=UDim2.fromOffset(3,16+math.round(stretch))placeIndicator()end,
false,ctx.motion)Flux.effect(parent,function()local p=ctx.palette()pill.
BackgroundColor3=p.AccentFillDefault UI.paintFlyout(p,tooltip,tooltipStroke)
tooltip.TextColor3=p.TextPrimary end)local function refreshGroups()local open=
not horizontal and paneOpen()local selected=current()for _,group in groups do
local amount,around=1,group::GroupEntry__DARKLUA_TYPE_b4?while around do amount
*=around.amount around=around.parent end for _,child in group.children do child.
button.Visible=open and amount>0 child.button.Size=UDim2.new(1,0,0,math.round(
ITEM_HEIGHT*amount))end end local shownBy=if selected then anchor(selected)else
nil for _,group in groups do group.chevron.Visible=(horizontal==true or open)and
(group.page==nil or#group.children>0)if group.pageToggle then group.pageToggle.
Visible=group.chevron.Visible end group.opened.Visible=horizontal==true or group
.expanded group.closed.Visible=not group.opened.Visible group.item.setActive(
shownBy==group.item.button)end placeIndicator()end local function reveal()local
selected=current()if not selected then return end local button=anchor(selected)
local target=if button.Parent==footer then footer else rail if horizontal and
target==rail then positionRail()rail.CanvasPosition=Vector2.zero return end
local before=0 if target==footer then for _,v in entries do if v==selected then
break end if v.button.Parent==footer then before+=if horizontal then natural[v.
button]+ITEM_GAP else ITEM_STRIDE end end else for _,row in rows do if row.
Visible~=false and row.LayoutOrder<button.LayoutOrder then before+=row.Size.Y.
Offset+ITEM_GAP end end end if horizontal then local x=before*ctx.scale()local
limit=x+natural[button]*ctx.scale()-target.AbsoluteSize.X target.CanvasPosition=
Vector2.new(math.max(0,math.clamp(target.CanvasPosition.X,math.min(x,limit),x)),
0)return end local height=target.AbsoluteSize.Y if height<=0 then return end
local top=before*ctx.scale()local bottom=top+ITEM_HEIGHT*ctx.scale()if target==
rail then bottom+=railPad.PaddingBottom.Offset*ctx.scale()end local y=target.
CanvasPosition.Y if top<y or bottom>y+height then target.CanvasPosition=Vector2.
new(0,if top<y then top else bottom-height)end end local function selectEntry(
item:Entry__DARKLUA_TYPE_b5)if current()==item or parent:IsDestroyed()or item.
owner:IsDestroyed()then return end if current()then UI.dismiss(ctx)end local
previous=current()if previous then local group=item.group while group do if not
group.expanded then group.expanded=true group.move(1,0)end group=group.parent
end end travel=if previous then(anchor(previous).AbsolutePosition.Y-anchor(item)
.AbsolutePosition.Y)/ctx.scale()+offset else 0 local guiService=game:GetService(
'GuiService')local selected=guiService.SelectedObject if selected then local
last=game:GetService('UserInputService'):GetLastInputType().Name local pointer=
last:find('^Mouse')~=nil or last=='Touch'if selected==ctx.pointerFocus or(
pointer and selected:IsDescendantOf(ctx.view))then guiService.SelectedObject=nil
ctx.pointerFocus=nil end end if previous and not returning then table.insert(
history,previous)if#history>50 then table.remove(history,1)end end choose(item)
syncHistory()refreshGroups()moveIndicator(1,if travel~=0 then motion.Slide else
0,0)reveal()end parent:Give(footer:GetPropertyChangedSignal('AbsoluteSize'):
Connect(reveal))parent:Give(rail:GetPropertyChangedSignal('AbsoluteSize'):
Connect(reveal))parent:Give(rail:GetPropertyChangedSignal('AbsoluteCanvasSize'):
Connect(reveal))parent:Give(function()choose(nil)table.clear(entries)table.
clear(groups)table.clear(tops)table.clear(rows)table.clear(roots)table.clear(
history)end)local function track(owner:Maid__DARKLUA_TYPE_s,row:GuiObject)table.
insert(rows,row)owner:Give(function()local index=table.find(rows,row)if index
then table.remove(rows,index)end end)end local function addTop(owner:
Maid__DARKLUA_TYPE_s,top:Top__DARKLUA_TYPE_b6)table.insert(tops,top)owner:Give(
function()local index=table.find(tops,top)if index then table.remove(tops,index)
end end)end local function navItem(owner:Maid__DARKLUA_TYPE_s,list_:
ScrollingFrame,label:string,icon:string?,nested:boolean,trailing:number):
Item__DARKLUA_TYPE_b2 local scope:Scope__DARKLUA_TYPE_E={owner=owner,ctx=ctx,
host=content}local active,hover,pressed=false,false,false local indent=0 local
hasIcon=icon~=nil and icon~=''local inset=if horizontal and not hasIcon then 12
else 40 local pressedSig,setPressedSig=Flux.signal(false)local button=create(
owner,'TextButton',list_,function(b:TextButton)b.Name=label b.Size=UDim2.new(1,0
,0,ITEM_HEIGHT)b.AutoButtonColor=false b.BorderSizePixel=0 b.
BackgroundTransparency=1 b.Text=''b.ClipsDescendants=true end)UI.corner(owner,
button,Theme.Radius.Control)UI.focusRing(scope,button,Theme.Radius.Control)local
function text(value:string,initial:boolean)return create(owner,'TextLabel',
button,function(l:TextLabel)l.Name=if initial then'Initial'else'Label'l.
BackgroundTransparency=1 l.Position=UDim2.fromOffset(if initial then 0 else
inset,0)l.Size=if initial then UDim2.fromOffset(40,ITEM_HEIGHT)else UDim2.new(1,
-inset-8,1,0)l.Font=if initial then Theme.Typography.Heading else Theme.
Typography.Body l.FontFace=if initial then Theme.Typography.SemiBoldFace else
Theme.Typography.BodyFace l.TextSize=Theme.Typography.BodySize l.TextXAlignment=
if initial then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left l.
TextTruncate=Enum.TextTruncate.AtEnd l.Text=value end)end local title=text(label
,false)local badgeValue:BadgeValue__DARKLUA_TYPE_bV=nil local badgeKind:
BadgeKind__DARKLUA_TYPE_bU='Accent'local badge,drawBadge=Identity.badge(scope,
button)local function paintBadge()local collapsed=navigation.AbsoluteSize.X/ctx.
scale()<=Layout.Rail+48 local width=drawBadge(badgeValue,badgeKind,collapsed)
local used=indent+trailing+inset-40 if horizontal then natural[button]=inset+UI.
textWidth(label)+14+trailing+(if badgeValue==nil then 0 elseif badgeValue=='dot'
then 16 else width+8)end if badgeValue==nil then title.Size=UDim2.new(1,-(48+
used),1,0)elseif badgeValue=='dot'then badge.AnchorPoint=if collapsed then
Vector2.new(0.5,0.5)else Vector2.new(1,0.5)badge.Position=if collapsed then
UDim2.fromOffset(29,10)else UDim2.new(1,-12-trailing,0.5,0)title.Size=UDim2.new(
1,-(68+used),1,0)else badge.AnchorPoint=if collapsed then Vector2.new(1,0)else
Vector2.new(1,0.5)badge.Position=if collapsed then UDim2.new(1,-2,0,4)else UDim2
.new(1,-8-trailing,0.5,0)title.Size=UDim2.new(1,-(56+width+used),1,0)end end
local normalGlyph:Frame?=nil local filledGlyph:Frame?=nil local image:ImageLabel
?=nil local initialLabel:TextLabel?=nil if icon and icon~=''and(icon:sub(1,6)==
'vitra:'or UI.isGlyphName(icon))then local function ink(p:
Palette__DARKLUA_TYPE_bT)return if pressedSig()then p.TextSecondary else p.
TextPrimary end normalGlyph=UI.glyph(scope,button,icon,12,10,ink,16)local filled
=UI.filledGlyph(icon)if filled then filledGlyph=UI.glyph(scope,button,filled,12,
10,ink,16)end elseif icon and icon~=''then image=create(owner,'ImageLabel',
button,function(i:ImageLabel)i.Name='Icon'i.BackgroundTransparency=1 i.Position=
UDim2.fromOffset(12,10)i.Size=UDim2.fromOffset(16,16)i.ScaleType=Enum.ScaleType.
Fit i.Image=icon end)elseif not nested and not horizontal then local first=utf8.
codepoint(label,1)initialLabel=text(string.upper(utf8.char(first)),true)end
local function resize()local width=navigation.AbsoluteSize.X/ctx.scale()title.
Visible=width>Layout.Rail+48 title.TextTransparency=1-math.clamp((width-96)/64,0
,1)paintBadge()end resize()owner:Give(navigation:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(resize))local lastPalette:Palette__DARKLUA_TYPE_bT?=nil
local tint,cancelTint=UI.tween(scope,button)local function update(p:
Palette__DARKLUA_TYPE_bT,snap:boolean?)local color=if pressed then p.
TextSecondary else p.TextPrimary title.TextColor3=color if image then image.
ImageColor3=color end if initialLabel then initialLabel.TextColor3=color end if
normalGlyph and filledGlyph then normalGlyph.Visible=not active filledGlyph.
Visible=active end paintBadge()local tertiary=if active then hover and not
pressed else pressed local goalColor=if tertiary then p.SubtleFillPressed else p
.SubtleFillHover local goalTrans=if active or hover or pressed then(if tertiary
then p.SubtleFillPressedTransparency else p.SubtleFillHoverTransparency)else 1
if snap then cancelTint()button.BackgroundColor3=goalColor button.
BackgroundTransparency=goalTrans else tint({BackgroundColor3=goalColor,
BackgroundTransparency=goalTrans},if pressed then motion.Press else motion.Hover
)end end local entry:Item__DARKLUA_TYPE_b2={button=button,setActive=function(
value:boolean)active=value update(ctx.palette())end,setIndent=function(value:
number)indent=value title.Position=UDim2.fromOffset(40+value,0)local glyph:
GuiObject?=normalGlyph or image if glyph then glyph.Position=UDim2.fromOffset(12
+value,10)end if filledGlyph then filledGlyph.Position=UDim2.fromOffset(12+value
,10)end if initialLabel then initialLabel.Position=UDim2.fromOffset(value,0)end
paintBadge()end,setBadge=function(value:BadgeValue__DARKLUA_TYPE_bV,kind:
BadgeKind__DARKLUA_TYPE_bU)badgeValue,badgeKind=value,kind paintBadge()if
horizontal then positionRail()end end}if horizontal then owner:Give(function()
natural[button]=nil end)end owner:Give(button.Activated:Connect(function()
hideTooltip(entry::any)end))owner:Give(button.MouseEnter:Connect(function()hover
=true update(ctx.palette())showTooltip(entry::any,button,label)end))owner:Give(
button.MouseLeave:Connect(function()hover,pressed=false,false setPressedSig(
false)update(ctx.palette())hideTooltip(entry::any)end))owner:Give(button.
MouseButton1Down:Connect(function()pressed=true setPressedSig(true)update(ctx.
palette())end))owner:Give(button.MouseButton1Up:Connect(function()pressed=false
setPressedSig(false)update(ctx.palette())end))UI.paint(scope,function(p)local
snap=lastPalette~=nil and lastPalette~=p lastPalette=p update(p,snap or(not
hover and not pressed and not active))end)return entry end local function build(
owner:Maid__DARKLUA_TYPE_s,options:Options__DARKLUA_TYPE_bW,group:
GroupEntry__DARKLUA_TYPE_b4?,own:GroupEntry__DARKLUA_TYPE_b4?):
Entry__DARKLUA_TYPE_b5 local scope:Scope__DARKLUA_TYPE_E={owner=owner,ctx=ctx,
host=content}local page=list(owner,content,options.Title,24,Theme.Space.Page)UI.
adaptiveScroll(scope,page,3)UI.focusRing(scope,page,Theme.Radius.Control)local
sectionHost:GuiObject=page local secondHost:(()->GuiObject)?=nil local setWide:(
(boolean)->())?=nil local sectionCount=0 if options.Columns==2 then local
columns=UI.frame(scope,page,'Columns',UDim2.new(1,0,0,0))columns.AutomaticSize=
Enum.AutomaticSize.Y UI.list(scope,columns,16).FillDirection=Enum.FillDirection.
Horizontal local function stack(order:number)local frame=UI.frame(scope,columns,
'Column'..order,UDim2.new(0.5,-8,0,0))frame.LayoutOrder=order frame.
AutomaticSize=Enum.AutomaticSize.Y UI.list(scope,frame,Theme.Space.Page)return
frame end local left,right=stack(1),stack(2)local wide,writeWide=Flux.signal(
false)sectionHost=left secondHost=function()return if wide()then right else left
end setWide=writeWide Flux.effect(owner,function()right.Visible=wide()left.Size=
if wide()then UDim2.new(0.5,-8,0,0)else UDim2.new(1,0,0,0)end)end local pagePad=
create(owner,'UIPadding',page,function(p:UIPadding)p.PaddingLeft=UDim.new(0,2)p.
PaddingTop=UDim.new(0,2)p.PaddingRight=UDim.new(0,17)p.PaddingBottom=UDim.new(0,
20)end)local pageInfo:Page__DARKLUA_TYPE_B={view=page,list=page:
FindFirstChildOfClass('UIListLayout')::UIListLayout,inset=function()return
pagePad.PaddingTop.Offset+pagePad.PaddingBottom.Offset end,wide=options.
FullWidth}local heading=UI.label(scope,content,options.Title,false,'PageTitle')
heading.Visible=false heading.FontFace=Theme.Typography.SemiBoldFace local
padLeft,topY,titleY=22,68,18 local active=false local fade=UI.frame(scope,
content,'PageFade',UDim2.new(1,-4,1,-4))fade.Position=UDim2.fromOffset(2,2)fade.
ZIndex=3 fade.Visible=false UI.round(scope,fade,Theme.Radius.Surface)local rule=
UI.frame(scope,content,'HeaderDivider',UDim2.new())rule.Visible=false local
function scrollState()local amount=math.clamp(page.CanvasPosition.Y/(12*ctx.
scale()),0,1)rule.Visible=active and amount>0 rule.BackgroundTransparency=1-
amount end owner:Give(page:GetPropertyChangedSignal('CanvasPosition'):Connect(
scrollState))local progress=1 local function place(progressValue:number)progress
=progressValue local shift=math.round((1-progress)*(if topY<50 then 12 else 28))
heading.Position=UDim2.fromOffset(padLeft+2,titleY+math.round(shift*0.4))page.
Position=UDim2.fromOffset(padLeft,topY+shift)fade.BackgroundTransparency=
progress fade.Visible=active and progress<1 end local enter=UI.transition(owner,
1,place,false,ctx.motion)local function layoutPage()local cw=content.
AbsoluteSize.X/ctx.scale()local compact=cw>0 and cw<420 local short=content.
AbsoluteSize.Y/ctx.scale()<340 local gutter=if compact then 14 elseif cw<640
then Theme.Space.Page else 36 local margin=if options.FullWidth then gutter else
math.max(gutter,math.floor((cw-1000)/2))if setWide then setWide(cw-2*margin>=792
)end local top=if short then 6 elseif compact then 12 else 18 local titleHeight=
if short then 28 else 36 heading.TextSize=if short then Theme.Typography.
HeadingSize else Theme.Typography.TitleSize titleY=top heading.Size=UDim2.new(1,
-2*margin,0,titleHeight)padLeft=margin-2 topY=top+titleHeight+(if short then 6
else 14)pagePad.PaddingRight=UDim.new(0,margin-4)pagePad.PaddingBottom=UDim.new(
0,if compact then 16 else 20)rule.Position=UDim2.fromOffset(0,topY-1)rule.Size=
UDim2.new(1,0,0,1)place(progress)page.Size=UDim2.new(1,-padLeft-4,1,-topY)end
layoutPage()owner:Give(content:GetPropertyChangedSignal('AbsoluteSize'):Connect(
layoutPage))local inFooter=options.Footer==true and group==nil and own==nil if
inFooter then footCount+=1 positionRail()owner:Give(function()footCount-=1 if
not parent:IsDestroyed()then positionRail()end end)end local nav=if own then own
.item else navItem(owner,if inFooter then footer else rail,options.Title,options
.Icon,group~=nil,0)local button=nav.button local badgeValue:
BadgeValue__DARKLUA_TYPE_bV=options.Badge local badgeKind:
BadgeKind__DARKLUA_TYPE_bU=options.BadgeKind or'Accent'nav.setBadge(badgeValue,
badgeKind)if group and not own and not horizontal then nav.setIndent(indentFor(
group,options.Icon))end UI.paint(scope,function(p)fade.BackgroundColor3=p.
LayerFillDefault rule.BackgroundColor3=p.Divider end)local function activate(
value:boolean)active=value page.Visible=value heading.Visible=value scrollState(
)enter(1,if value then motion.Slide else 0,0)nav.setActive(value)end local item:
Entry__DARKLUA_TYPE_b5 local handle:Tab__DARKLUA_TYPE_bX={Content=page,
AddSection=function(_self:Tab__DARKLUA_TYPE_bX,config:Options__DARKLUA_TYPE_bJ?)
sectionCount+=1 local column=if sectionCount%2==0 then secondHost else nil
return Section.new({owner=owner,host=sectionHost,ctx=ctx,page=pageInfo},config,
column)end,SetBadge=function(_self:Tab__DARKLUA_TYPE_bX,value:
BadgeValue__DARKLUA_TYPE_bV,kind:BadgeKind__DARKLUA_TYPE_bU?)if owner:
IsDestroyed()then return end badgeValue=value if kind then badgeKind=kind end
nav.setBadge(badgeValue,badgeKind)end,GetBadge=function(_self:
Tab__DARKLUA_TYPE_bX)return badgeValue,badgeKind end,Select=function(_self:
Tab__DARKLUA_TYPE_bX)selectEntry(item)end,IsSelected=function(_self:
Tab__DARKLUA_TYPE_bX)return current()==item end,Destroy=function(_self:
Tab__DARKLUA_TYPE_bX)local index=table.find(entries,item)if not index then
return end table.remove(entries,index)if own then own.page=nil nav.setActive(
false)nav.setBadge(nil,'Accent')end local wasSelected=current()==item if
wasSelected then choose(nil)moveIndicator(1,0)end hideTooltip(nav::any)for i=#
history,1,-1 do if history[i]==item then table.remove(history,i)end end
syncHistory()owner:Destroy()refreshGroups()if horizontal then positionRail()end
if wasSelected and#entries>0 then selectEntry(entries[math.min(index,#entries)])
end end}item={handle=handle,owner=owner,button=button,title=options.Title,icon=
options.Icon,group=group,own=own}if own then own.page=item else addNode(owner,
group,{button=button,entry=item})if not inFooter then track(owner,button)if not
group then addTop(owner,{button=button,title=options.Title,entry=item})end end
end owner:Give(button:GetPropertyChangedSignal('AbsolutePosition'):Connect(
function()if active then placeIndicator()end end))Flux.effect(owner,function()
local nextActive=current()==item if nextActive~=active then activate(nextActive)
end end)if not own then owner:Give(button.Activated:Connect(function()handle:
Select()onInvoke()end))end return item end local function add(options:
Options__DARKLUA_TYPE_bW,group:GroupEntry__DARKLUA_TYPE_b4?,own:
GroupEntry__DARKLUA_TYPE_b4?):Tab__DARKLUA_TYPE_bX assert(not parent:
IsDestroyed(),'Cannot add a tab to a destroyed window')assert(string.find(
options.Title,'%S'),'Tab requires a nonempty Title')local owner=(if own then own
.owner else parent):Fork()local ok,item=pcall(build,owner,options,group,own)if
not ok then owner:Destroy()error(item,2)end table.insert(entries,item)
refreshGroups()if horizontal then positionRail()end if not current()then
selectEntry(item)end return item.handle end local function buildGroup(owner:
Maid__DARKLUA_TYPE_s,options:GroupOptions__DARKLUA_TYPE_bY,inside:
GroupEntry__DARKLUA_TYPE_b4?):GroupEntry__DARKLUA_TYPE_b4 local scope:
Scope__DARKLUA_TYPE_E={owner=owner,ctx=ctx,host=navigation}local nav=navItem(
owner,rail,options.Title,options.Icon,inside~=nil,20)if inside and not
horizontal then nav.setIndent(indentFor(inside,options.Icon))end local
pageToggle:TextButton?=nil if options.Page and not horizontal then local hit=UI.
ghostButton(scope,nav.button,'ChevronToggle',UDim2.fromOffset(28,28))hit.
Position=UDim2.new(1,-32,0.5,-14)hit.Selectable=false pageToggle=hit end local
chevron=UI.frame(scope,pageToggle or nav.button,'Chevron',UDim2.fromOffset(12,12
))chevron.Position=if pageToggle then UDim2.fromOffset(8,8)else UDim2.new(1,-24,
0.5,-6)local closed=UI.glyph(scope,chevron,'down',0,0,nil,12)local opened=UI.
glyph(scope,chevron,'up',0,0,nil,12)local expanded=options.Expanded==true local
group:GroupEntry__DARKLUA_TYPE_b4={owner=owner,item=nav,title=options.Title,icon
=options.Icon,parent=inside,children={},page=nil,handle=nil,pageToggle=
pageToggle,expanded=expanded,amount=if expanded then 1 else 0,chevron=chevron,
closed=closed,opened=opened,move=function()end}group.move=UI.transition(owner,
group.amount,function(value)group.amount=value refreshGroups()end,false,ctx.
motion)addNode(owner,inside,{button=nav.button,group=group})track(owner,nav.
button)if not inside then addTop(owner,{button=nav.button,title=options.Title,
group=group})end local function flip()group.expanded=not group.expanded group.
move(if group.expanded then 1 else 0,motion.Control)refreshGroups()reveal()end
if pageToggle then owner:Give(pageToggle.Activated:Connect(flip))end owner:Give(
nav.button.Activated:Connect(function()local page:Entry__DARKLUA_TYPE_b5?=group.
page if horizontal or not paneOpen()then if page and#group.children==0 then page
.handle:Select()onInvoke()return end local items=childItems(group)if#items>0
then Actions.menuFlyout(navScope,{Anchor=nav.button,AlignLeft=true,Items=items})
end return end if page and current()~=page then page.handle:Select()if#group.
children==0 then onInvoke()elseif not group.expanded then flip()end return end
flip()end))owner:Give(nav.button:GetPropertyChangedSignal('AbsolutePosition'):
Connect(placeIndicator))return group end local function within(entry:
Entry__DARKLUA_TYPE_b5,group:GroupEntry__DARKLUA_TYPE_b4):boolean if entry.own==
group then return true end local around=entry.group while around and around~=
group do around=around.parent end return around==group end local function
addGroup(options:GroupOptions__DARKLUA_TYPE_bY,inside:
GroupEntry__DARKLUA_TYPE_b4?):Group__DARKLUA_TYPE_bZ assert(not parent:
IsDestroyed(),'Cannot add a group to a destroyed window')assert(string.find(
options.Title,'%S'),'Group requires a nonempty Title')local owner=(if inside
then inside.owner else parent):Fork()local ok,group=pcall(buildGroup,owner,
options,inside)if not ok then owner:Destroy()error(group,2)end table.insert(
groups,group)local page:Tab__DARKLUA_TYPE_bX?=nil if options.Page then page=add(
{Title=options.Title,Icon=options.Icon,Columns=options.Columns,FullWidth=options
.FullWidth},inside,group)end refreshGroups()if horizontal then positionRail()end
local function set(value:boolean)if owner:IsDestroyed()or group.expanded==value
then return end group.expanded=value group.move(if value then 1 else 0,motion.
Control)refreshGroups()end local function destroy()if not table.find(groups,
group)then return end local selected=current()if selected and within(selected,
group)then for _,entry in entries do if not within(entry,group)then selectEntry(
entry)break end end end for i=#group.children,1,-1 do local node=group.children[
i]if node then if node.entry then node.entry.handle:Destroy()else node.group.
handle:Destroy()end end end if group.page then group.page.handle:Destroy()end
table.remove(groups,table.find(groups,group)::number)owner:Destroy()
refreshGroups()if horizontal then positionRail()end end local handle:
Group__DARKLUA_TYPE_bZ={Page=page,AddTab=function(_self:Group__DARKLUA_TYPE_bZ,
config:Options__DARKLUA_TYPE_bW):Tab__DARKLUA_TYPE_bX assert(not owner:
IsDestroyed(),'Cannot add a tab to a destroyed group')return add(config,group)
end,AddGroup=function(_self:Group__DARKLUA_TYPE_bZ,config:
GroupOptions__DARKLUA_TYPE_bY):Group__DARKLUA_TYPE_bZ assert(not owner:
IsDestroyed(),'Cannot add a group to a destroyed group')return addGroup(config,
group)end,SetExpanded=function(_self:Group__DARKLUA_TYPE_bZ,value:boolean)set(
value)end,IsExpanded=function(_self:Group__DARKLUA_TYPE_bZ)return group.expanded
end,Destroy=function(_self:Group__DARKLUA_TYPE_bZ)destroy()end}group.handle=
handle return handle end local function addDecoration(name:string,height:number,
make:(Maid__DARKLUA_TYPE_s,Scope__DARKLUA_TYPE_E,Frame)->())assert(not parent:
IsDestroyed(),'Cannot add to a destroyed window')local owner=parent:Fork()local
scope:Scope__DARKLUA_TYPE_E={owner=owner,ctx=ctx,host=navigation}local row=UI.
frame(scope,rail,name,UDim2.new(1,0,0,height))addNode(owner,nil,{button=row})
make(owner,scope,row)local function resize()row.Visible=not horizontal and
paneOpen()end resize()owner:Give(navigation:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(resize))track(owner,row)return owner end local function
addHeader(title:string):Header__DARKLUA_TYPE_b_ local label:TextLabel local
owner=addDecoration('NavigationHeader',HEADER_HEIGHT,function(_,scope,row)label=
UI.label(scope,row,title,false,'HeaderText')label.FontFace=Theme.Typography.
SemiBoldFace label.Position=UDim2.fromOffset(12,4)label.Size=UDim2.new(1,-20,1,-
4)UI.paint(scope,function(p)label.TextColor3=p.TextSecondary end)end)return{
SetTitle=function(_self:Header__DARKLUA_TYPE_b_,value:string)if not owner:
IsDestroyed()then label.Text=value end end,Destroy=function(_self:
Header__DARKLUA_TYPE_b_)owner:Destroy()end}end local function addSeparator():
Separator__DARKLUA_TYPE_b0 local owner=addDecoration('NavigationSeparator',
SEPARATOR_HEIGHT,function(_,scope,row)local line=UI.frame(scope,row,'Rule',UDim2
.new(1,0,0,1))line.Position=UDim2.fromOffset(0,3)line.BackgroundTransparency=0
UI.paint(scope,function(p)line.BackgroundColor3=p.Divider end)end)return{Destroy
=function(_self:Separator__DARKLUA_TYPE_b0)owner:Destroy()end}end local function
pages():{Page__DARKLUA_TYPE_b1}local result:{Page__DARKLUA_TYPE_b1}={}for _,
entry in entries do local names:{string}={}local group=entry.group while group
do table.insert(names,1,group.title)group=group.parent end table.insert(result,{
Title=entry.title,Group=if#names>0 then table.concat(names,' \u{203a} ')else nil
,Tab=entry.handle})end return result end parent:Give(navigation:
GetPropertyChangedSignal('AbsoluteSize'):Connect(refreshGroups))local function
selectTab(target:number|string|Tab__DARKLUA_TYPE_bX):boolean if parent:
IsDestroyed()then return false end if type(target)=='number'then local entry=
entries[target]if not entry then return false end selectEntry(entry)return true
elseif type(target)=='string'then for _,entry in entries do if entry.handle.
Content.Name==target then selectEntry(entry)return true end end return false end
for _,entry in entries do if entry.handle==target then selectEntry(entry)return
true end end return false end local function goBack():boolean local target=table
.remove(history)if not target or parent:IsDestroyed()then return false end
returning=true selectEntry(target)returning=false syncHistory()return true end
local function getSelectedTab():Tab__DARKLUA_TYPE_bX?local entry=current()return
if entry then entry.handle else nil end local function getSelectedButton():
TextButton?local selected=current()return if selected then anchor(selected)else
nil end return{addTab=function(options:Options__DARKLUA_TYPE_bW):
Tab__DARKLUA_TYPE_bX return add(options)end,selectTab=selectTab,getSelectedTab=
getSelectedTab,getSelectedButton=getSelectedButton,addGroup=addGroup,addHeader=
addHeader,addSeparator=addSeparator,pages=pages,goBack=goBack,canGoBack=
canGoBack}end return table.freeze({attach=attach})end function
__DARKLUA_BUNDLE_MODULES.ab():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ab if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ab=v end return v.c end end do local function
__modImpl()local TweenService=game:GetService('TweenService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local kindIcons:{[string]:string}={Info='info',
Success='checkCircle',Warning='warning',Error='errorCircle'}local function
iconFor(v:Segment__DARKLUA_TYPE_b8):string return v.Icon or(if v.Kind then
kindIcons[v.Kind]else'')end local function signature(v:Segment__DARKLUA_TYPE_b8)
:string if v.Separator then return'|'end return iconFor(v)..'/'..(v.Kind or'')..
(if v.Busy then'/busy'elseif v.Progress then'/bar'else'')end local function
build(parent:Scope__DARKLUA_TYPE_E,host:Frame,key:string,v:
Segment__DARKLUA_TYPE_b8):Cell__DARKLUA_TYPE_cb local s=UI.child(parent,host)
local frame=UI.frame(s,host,'Segment',UDim2.new())frame.ClipsDescendants=true if
v.Separator then local line=UI.frame(s,frame,'Separator',UDim2.fromOffset(1,16))
line.Position=UDim2.new(0.5,0,0,8)line.BackgroundTransparency=0 UI.paint(s,
function(p)line.BackgroundColor3=p.Divider end)return{key=key,scope=s,frame=
frame,update=function()end}end local kind=v.Kind local icon=UI.icon(s,frame,
iconFor(v),12,8,function(p)return UI.toneColor(p,kind or'Secondary')end,16)local
x=if icon then 34 else 12 local label=UI.label(s,frame,'',true)label.Position=
UDim2.fromOffset(x,0)label.Size=UDim2.new(1,-x-8,1,0)local fill:Frame?=nil if v.
Busy or v.Progress then local bar=UI.frame(s,frame,'Progress',UDim2.new(0,0,0,2)
)bar.Position=UDim2.new(0,0,1,-2)bar.BackgroundTransparency=0 UI.round(s,bar,
'Pill')UI.paint(s,function(p)bar.BackgroundColor3=if kind then UI.toneColor(p,
kind)else p.AccentFillDefault end)fill=bar if v.Busy then bar.Size=UDim2.new(
0.35,0,0,2)local slide:Tween?=nil local function stop()if slide then slide:
Cancel()slide:Destroy()slide=nil end end s.owner:Give(stop)Flux.effect(s.owner,
function()stop()if s.ctx.continuousMotion and not s.ctx.continuousMotion()then
bar.Position=UDim2.new(0.325,0,1,-2)return end bar.Position=UDim2.new(-0.35,0,1,
-2)local tween=TweenService:Create(bar,TweenInfo.new(1.1,Enum.EasingStyle.Cubic,
Enum.EasingDirection.InOut,-1),{Position=UDim2.new(1,0,1,-2)})slide=tween tween:
Play()end)end end local tip:string?=nil UI.tooltip(s,frame,function()return tip
or(if label.TextFits==false then label.Text else'')end,'Top')return{key=key,
scope=s,frame=frame,update=function(segment)tip=segment.Tooltip label.Text=
segment.Text or''if fill and not segment.Busy then fill.Size=UDim2.new(math.
clamp(segment.Progress or 0,0,1),0,0,2)end end}end local HEIGHT=32 local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_b9,closed:()->
()):Handle__DARKLUA_TYPE_ca local s=UI.child(parent)s.owner:Give(closed)local
host=UI.frame(s,parent.host,'StatusBar',UDim2.new(1,0,0,HEIGHT))host.Position=
UDim2.new(0,0,1,-HEIGHT)host.ClipsDescendants=true host.ZIndex=5 local top=UI.
frame(s,host,'Top',UDim2.new(1,0,0,1))top.BackgroundTransparency=0 UI.paint(s,
function(p)top.BackgroundColor3=p.LayerStroke top.Size=UDim2.fromScale(1,Theme.
StrokeWidth/s.ctx.scale()/HEIGHT)end)local cells:{Cell__DARKLUA_TYPE_cb}={}local
function width(v:Segment__DARKLUA_TYPE_b8):number?if v.Width=='Auto'then local
content=UI.textWidth(v.Text or'',Theme.Typography.CaptionSize)return math.ceil((
content+(if iconFor(v)~=''then 34 else 12)+12)/8)*8 elseif type(v.Width)==
'number'then return v.Width end return if v.Separator then 12 else nil end local
function update(_:unknown,segments:{Segment__DARKLUA_TYPE_b8})if s.owner:
IsDestroyed()then return end while#cells>#segments do local cell=table.remove(
cells)if cell then cell.scope.owner:Destroy()end end local widths:{number|false}
={}local units,fixed=0,0 for i,v in segments do local w=width(v)widths[i]=w or
false if w then fixed+=w else units+=1 end end local fraction,offset=0,0 for i,v
in segments do local key=signature(v)local cell=cells[i]if not cell or cell.key
~=key then if cell then cell.scope.owner:Destroy()end cell=build(s,host,key,v)
cells[i]=cell end cell.update(v)local w=widths[i]local f=if w then 0 else 1/math
.max(1,units)local dx=if w then w else-fixed*f cell.frame.Size=UDim2.new(f,dx,1,
0)cell.frame.Position=UDim2.new(fraction,offset,0,0)fraction+=f offset+=dx end
end update(nil,o.Segments)return{SetSegments=update,Destroy=function(_)s.owner:
Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.ac():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ac if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ac=v end return v.c end end do local function
__modImpl()local input=game:GetService('UserInputService')local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Layout=__DARKLUA_BUNDLE_MODULES.f()local
function new(parent:Scope__DARKLUA_TYPE_E,o:Options__DARKLUA_TYPE_cd)local s=UI.
child(parent)local width=320 local hasIcon=o.Icon~=nil and o.Icon~=''local
titleW=width-(if hasIcon then 88 else 60)local bodyW=width-24 local titleH=math.
ceil(UI.measure(o.Title,Theme.Typography.BodySize,Theme.Typography.Heading,
Vector2.new(titleW,1000)).Y)local bodyH=math.ceil(UI.measure(o.Content,Theme.
Typography.BodySize,Theme.Typography.Body,Vector2.new(bodyW,2000)).Y)local
hasButtons=o.Primary~=nil or o.Secondary~=nil local height=16+math.max(20,titleH
)+6+bodyH+14+(if hasButtons then 44 else 0)s.surface='Flyout'local overlay=UI.
frame(s,s.ctx.view,'TeachingTipOverlay',UDim2.fromScale(1,1))overlay.ZIndex=92
local card=UI.frame(s,overlay,'TeachingTip',UDim2.fromOffset(width,height))card.
Active=true card.ZIndex=2 local tail=UI.frame(s,card,'TeachingTipTail',UDim2.
fromOffset(12,12))tail.AnchorPoint=Vector2.new(0.5,0.5)tail.Rotation=45 tail.
BackgroundTransparency=0 tail.Visible=false local stroke=UI.surface(s,card,Theme
.Radius.Surface)UI.shadow(s,overlay,card,Theme.Radius.Surface,1)UI.paint(s,
function(p)UI.paintFlyout(p,card,stroke)tail.BackgroundColor3=p.
FlyoutFillDefault end)local headerTop=14 if hasIcon then UI.icon(s,card,o.Icon,
12,headerTop+2,function(p)return p.AccentText end,16)end local title=UI.label(s,
card,o.Title,false,'TipTitle')title.FontFace=Theme.Typography.SemiBoldFace title
.Position=UDim2.fromOffset(if hasIcon then 40 else 12,headerTop)title.Size=UDim2
.fromOffset(titleW,math.max(20,titleH))UI.wrap(title)local body=UI.label(s,card,
o.Content,true,'TipBody')body.TextSize=Theme.Typography.BodySize body.Position=
UDim2.fromOffset(12,headerTop+math.max(20,titleH)+6)body.Size=UDim2.fromOffset(
bodyW,bodyH)UI.wrap(body)local close=UI.ghostButton(s,card,'CloseTip',UDim2.
fromOffset(32,32))close.Position=UDim2.new(1,-36,0,4)UI.glyph(s,close,'close',8,
8,function(p)return p.TextSecondary end,16)UI.tooltip(s,close,'Close tip')s.
owner:Give(close.Activated:Connect(function()s.owner:Destroy()end))if hasButtons
then local primary=o.Primary local secondary=o.Secondary local both=primary~=nil
and secondary~=nil local function addBtn(cfg:Action__DARKLUA_TYPE_cc,isPrimary:
boolean,xScale:number,xOffset:number)local btn=UI.button(s,card,cfg.Title,
isPrimary,8,8)btn.Size=if both then UDim2.new(0.5,-16,0,32)else UDim2.new(1,-24,
0,32)btn.Position=UDim2.new(xScale,xOffset,1,-44)s.owner:Give(btn.Activated:
Connect(function()if s.owner:IsDestroyed()then return end s.owner:Destroy()if
cfg.Callback then cfg.Callback()end end))end if primary then addBtn(primary,true
,0,12)end if secondary then addBtn(secondary,false,if both then 0.5 else 0,if
both then 4 else 12)end end local animate,cancelAnimate=UI.tween(s,card)local
entering=true local function place()local f=s.ctx.scale()local viewSize=s.ctx.
view.AbsoluteSize/f local w=math.min(width,math.max(120,viewSize.X-16))local h=
math.min(height,math.max(80,viewSize.Y-16))local x,y=(viewSize.X-w)/2,viewSize.Y
-h-18 local travel=Vector2.new(0,12)local anchor=o.Anchor local placement=o.
Placement or'Auto'local target=Vector2.zero local side=''if placement=='Center'
then y=(viewSize.Y-h)/2 elseif anchor and anchor.AbsoluteSize.X>0 and anchor.
AbsoluteSize.Y>0 then local pos=(anchor.AbsolutePosition-s.ctx.view.
AbsolutePosition)/f local size=anchor.AbsoluteSize/f target=pos+size/2 local
left,right=pos.X-w-12,pos.X+size.X+12 local above,below=pos.Y-h-12,pos.Y+size.Y+
12 local horizontal=placement:match('^Left')or placement:match('^Right')if
horizontal and(left>=8 or right+w<=viewSize.X-8)then local before=(horizontal==
'Left'and left>=8)or right+w>viewSize.X-8 x=if before then left else right y=if
placement:match('Top$')then target.Y-h+24 elseif placement:match('Bottom$')then
target.Y-24 else target.Y-h/2 side=if before then'Left'else'Right'travel=Vector2
.new(if before then 8 else-8,0)else local up=(placement:match('^Top')~=nil or
below+h>viewSize.Y-8)and above>=8 y=if up then above else below x=if placement:
match('Left$')then target.X-w+24 elseif placement:match('Right$')then target.X-
24 else target.X-w/2 side=if up then'Top'else'Bottom'travel=Vector2.new(0,if up
then 8 else-8)end end local goalPos=Vector2.new(math.clamp(x,8,math.max(8,
viewSize.X-w-8)),math.clamp(y,8,math.max(8,viewSize.Y-h-8)))tail.Visible=side~=
''and o.TailVisible~=false local relative=target-goalPos if side=='Left'or side
=='Right'then tail.Position=UDim2.fromOffset(if side=='Left'then w else 0,math.
clamp(relative.Y,18,h-18))else tail.Position=UDim2.fromOffset(math.clamp(
relative.X,18,w-18),if side=='Top'then h else 0)end card.Size=Layout.pixels(
Vector2.new(w,h),s.ctx.view.AbsoluteSize,f)local goal=Layout.pixels(goalPos,s.
ctx.view.AbsoluteSize,f)if entering then entering=false card.Position=Layout.
pixels(goalPos+travel,s.ctx.view.AbsoluteSize,f)animate({Position=goal},Theme.
Motion.Slide)else cancelAnimate()card.Position=goal end end Flux.effect(s.owner,
place)s.owner:Give(s.ctx.view:GetPropertyChangedSignal('AbsoluteSize'):Connect(
place))if o.Anchor then s.owner:Give(o.Anchor:GetPropertyChangedSignal(
'AbsolutePosition'):Connect(place))s.owner:Give(o.Anchor:
GetPropertyChangedSignal('AbsoluteSize'):Connect(place))local anchor=o.Anchor
local node:Instance?=anchor while node and node~=s.ctx.view do if node:IsA(
'GuiObject')then s.owner:Give(node:GetPropertyChangedSignal('Visible'):Connect(
function()if not UI.visibleIn(anchor,s.ctx.view)then s.owner:Destroy()end end))
end node=node.Parent end end s.owner:Give(input.InputBegan:Connect(function(key)
if key.KeyCode==Enum.KeyCode.Escape then s.owner:Destroy()end end))return{
Destroy=function(_:unknown)s.owner:Destroy()end}end return table.freeze({new=new
})end function __DARKLUA_BUNDLE_MODULES.ad():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ad if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ad=v end return v.c end end do local function
__modImpl()local input=game:GetService('UserInputService')local guiService=game:
GetService('GuiService')local Theme=__DARKLUA_BUNDLE_MODULES.a()local UI=
__DARKLUA_BUNDLE_MODULES.i()local function new(parent:Scope__DARKLUA_TYPE_E,o:
Options__DARKLUA_TYPE_cf)local actions:{{name:string,config:
Action__DARKLUA_TYPE_ce}}={{name='Primary',config=o.Primary}}if o.Secondary then
table.insert(actions,{name='Secondary',config=o.Secondary})end if o.Close then
table.insert(actions,{name='Close',config=o.Close})end local count=#actions
local slots=math.max(2,count)local function measure(text:string,size:number,font
:Enum.Font,width:number):Vector2 return UI.measure(text,size,font,Vector2.new(
width,10000))end local button=0 for _,entry in actions do button=math.max(button
,UI.textWidth(entry.config.Title)+24)end local natural=math.max(measure(o.Title,
Theme.Typography.HeadingSize,Theme.Typography.Heading,500).X,measure(o.Content,
Theme.Typography.BodySize,Theme.Typography.Body,500).X,button*slots+8*(slots-1))
local dialogWidth=math.clamp(math.ceil(natural)+52,320,548)local innerW=
dialogWidth-48 local titleBounds=measure(o.Title,Theme.Typography.HeadingSize,
Theme.Typography.Heading,innerW)local bodyBounds=measure(o.Content,Theme.
Typography.BodySize,Theme.Typography.Body,innerW)local footerH=80 local totalH=
math.clamp(math.ceil(titleBounds.Y)+12+math.ceil(bodyBounds.Y)+52+footerH,184,
756)local s=UI.popup(parent,nil,dialogWidth,totalH,{pad=0,modal=true,escaped=
function()local close=o.Close if close and close.Callback then close.Callback()
end end})local scroll=UI.scroll(s,s.host)scroll.Position=UDim2.fromOffset(24,24)
scroll.Size=UDim2.new(1,-48,1,-(footerH+48))local layout=scroll:
FindFirstChildOfClass('UIListLayout')if layout then layout.Padding=UDim.new(0,12
)end local title=UI.label(s,scroll,o.Title,false)title.FontFace=Theme.Typography
.SemiBoldFace title.TextSize=Theme.Typography.HeadingSize UI.wrap(title)local
body=UI.label(s,scroll,o.Content,false,'DialogBody')body.LayoutOrder=1 UI.wrap(
body)local divider=UI.frame(s,s.host,'Divider',UDim2.new(1,0,0,1))divider.
AnchorPoint=Vector2.new(0,1)divider.Position=UDim2.new(0,0,1,-footerH)divider.
BackgroundTransparency=0 local footer=UI.frame(s,s.host,'Footer',UDim2.new(1,0,0
,footerH))footer.AnchorPoint=Vector2.new(0,1)footer.Position=UDim2.fromScale(0,1
)footer.BackgroundTransparency=0 local footerCorner=UI.corner(s.owner,footer,
Theme.Radius.Surface)footerCorner.TopLeftRadius=UDim.new(0,0)footerCorner.
TopRightRadius=UDim.new(0,0)local function sizeDivider()local h=math.max(1,if s.
host.AbsoluteSize.Y>0 then s.host.AbsoluteSize.Y/s.ctx.scale()else totalH)local
inset=if UI.hasInnerStroke then Theme.StrokeWidth/s.ctx.scale()else 0 footer.
Position=UDim2.new(0,inset,1,-inset)footer.Size=UDim2.new(1,-2*inset,0,footerH-
inset)divider.Position=UDim2.new(0,inset,1,-footerH)divider.Size=UDim2.new(1,-2*
inset,(Theme.StrokeWidth/s.ctx.scale())/h,0)end UI.paint(s,function(p)divider.
BackgroundColor3=p.CardStroke sizeDivider()footer.BackgroundColor3=p.
LayerFillAlt end)s.owner:Give(s.host:GetPropertyChangedSignal('AbsoluteSize'):
Connect(sizeDivider))local function run(config:Action__DARKLUA_TYPE_ce)if s.
owner:IsDestroyed()then return end s.owner:Destroy()if config.Callback then
config.Callback()end end local trim=(48+8*(slots-1))/slots local preferred:
TextButton?=nil local preferredAction=o.Primary for i,entry in actions do local
isDefault=entry.name==(o.Default or'Primary')local b=UI.button(s,footer,entry.
config.Title,isDefault)b.AnchorPoint=Vector2.new(0,0.5)local column=if count==1
then 1 else i-1 b.Size=UDim2.new(1/slots,-math.round(trim),0,UI.controlHeight())
b.Position=UDim2.new(column/slots,math.round(24-column*(trim-8)),0.5,0)s.owner:
Give(b.Activated:Connect(function()run(entry.config)end))if isDefault or not
preferred then preferred,preferredAction=b,entry.config end end if o.Default
then s.owner:Give(input.InputBegan:Connect(function(key,processed)if not
processed and key.KeyCode==Enum.KeyCode.Return and not guiService.SelectedObject
then run(preferredAction)end end))end UI.trapFocus(s.owner,s.ctx,s.overlay::
Frame,function()return preferred end,nil)return{Destroy=function(_self:unknown)s
.owner:Destroy()end}end return table.freeze({new=new})end function
__DARKLUA_BUNDLE_MODULES.ae():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ae if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ae=v end return v.c end end do local function
__modImpl()local input=game:GetService('UserInputService')local AutoSuggest=
__DARKLUA_BUNDLE_MODULES.r()local Tab=__DARKLUA_BUNDLE_MODULES.ab()local UI=
__DARKLUA_BUNDLE_MODULES.i()local Theme=__DARKLUA_BUNDLE_MODULES.a()local Layout
=__DARKLUA_BUNDLE_MODULES.f()local MAX_WIDTH=360 local MIN_WIDTH=160 local
HEIGHT=32 local function new(parent:Scope__DARKLUA_TYPE_E,config:
Config__DARKLUA_TYPE_ch):Handle__DARKLUA_TYPE_ci local s=UI.child(parent,config.
header)local options=config.options local box,shell=UI.field(s,config.header,
options.Placeholder or'Search',nil,true,nil,'search',config.backing)shell.Name=
'TitleSearch'box.Name='TitleSearchInput'local toggle=UI.ghostButton(s,config.
header,'TitleSearchButton',UDim2.fromOffset(40,36))UI.glyph(s,toggle,'search',12
,10,config.ink,16)UI.tooltip(s,toggle,'Search')local rest=UI.frame(s,config.
header,'DragRegionEnd',UDim2.new())rest.Active=true config.capture(rest)local
function entries():({string},{[string]:Tab__DARKLUA_TYPE_bX})local labels:{
string}={}local targets:{[string]:Tab__DARKLUA_TYPE_bX}={}for _,page in config.
pages()do local label=page.Title if targets[label]and page.Group then label=page
.Group..' \u{203a} '..label end if not targets[label]then targets[label]=page.
Tab table.insert(labels,label)end end for _,extra in options.Suggestions or{}do
if not table.find(labels,extra)then table.insert(labels,extra)end end return
labels,targets end local function navigate(text:string)local needle=string.
lower(string.match(text,'^%s*(.-)%s*$')or'')if needle==''then return end local
labels,targets=entries()local found:string?=nil for _,label in labels do local
lower=string.lower(label)if lower==needle then found=label break elseif not
found and targets[label]and string.find(lower,needle,1,true)then found=label end
end local target=if found then targets[found]else nil if target then target:
Select()config.onNavigate()end end AutoSuggest.attach(s,box,shell,{Items=
function()return(entries())end,ShowEmpty=true,Callback=options.Callback,
QuerySubmitted=function(text:string)navigate(text)if options.QuerySubmitted then
options.QuerySubmitted(text)end end})local compact,opened=false,false local
lastWidth=0 local measured,titleWidth='',0 local function layout(width:number)
lastWidth=width local title=config.title if title.Text~=measured then measured=
title.Text titleWidth=UI.measure(measured,title.TextSize,Theme.Typography.Body,
Vector2.new(10000,20)).X end local right=width-config.captions-8 local left=
config.leading+config.inset+math.min(titleWidth,width*0.25)+16 local wanted=math
.clamp(width*0.4,200,MAX_WIDTH)local x=math.round(math.clamp((width-wanted)/2,
left,math.max(left,right-wanted)))local w=math.floor(math.min(wanted,right-x))
compact=w<MIN_WIDTH if not compact then opened=false elseif opened then x=config
.leading w=math.max(0,math.floor(math.min(MAX_WIDTH,right-x)))end shell.Visible=
not compact or opened shell.Position=UDim2.fromOffset(x,(Layout.Header-HEIGHT)/2
)shell.Size=UDim2.fromOffset(w,HEIGHT)toggle.Visible=compact and not opened
toggle.Position=UDim2.fromOffset(right-36,(Layout.Header-36)/2)config.drag.
Visible=not opened local edge=if compact then right-40 else x-8 config.drag.Size
=UDim2.fromOffset(math.max(0,edge-config.leading),Layout.Header)rest.Visible=not
compact rest.Position=UDim2.fromOffset(x+w,0)rest.Size=UDim2.fromOffset(math.
max(0,right+8-x-w),Layout.Header)end local function focus()if compact and not
opened then opened=true layout(lastWidth)end box:CaptureFocus()end s.owner:Give(
toggle.Activated:Connect(focus))local closing:thread?=nil local function
cancelClose()if closing then task.cancel(closing)closing=nil end end s.owner:
Give(cancelClose)s.owner:Give(box.Focused:Connect(cancelClose))s.owner:Give(box.
FocusLost:Connect(function()if not opened then return end cancelClose()closing=
task.delay(0.15,function()closing=nil if not s.owner:IsDestroyed()and not box:
IsFocused()then opened=false layout(lastWidth)end end)end))s.owner:Give(input.
InputBegan:Connect(function(key,processed)if processed or key.KeyCode~=Enum.
KeyCode.F or input:GetFocusedTextBox()then return end if(input:IsKeyDown(Enum.
KeyCode.LeftControl)or input:IsKeyDown(Enum.KeyCode.RightControl))and s.ctx.
canUseShortcuts()and not s.ctx.popup then focus()end end))return{layout=layout}
end return table.freeze({new=new})end function __DARKLUA_BUNDLE_MODULES.af():
typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.af if not v then v={c=
__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.af=v end return v.c end end do local
function __modImpl()local Theme=__DARKLUA_BUNDLE_MODULES.a()local _Maid=
__DARKLUA_BUNDLE_MODULES.d()local GuiService=game:GetService('GuiService')local
stops={'AccentDark3','AccentDark2','AccentDark1','Accent','AccentLight1',
'AccentLight2','AccentLight3'}local function sameAccent(a:
FrozenAccent__DARKLUA_TYPE_g?,b:FrozenAccent__DARKLUA_TYPE_g?):boolean if a==b
then return true end if type(a)~='table'or type(b)~='table'then return false end
for _,key in stops do if(a::any)[key]~=(b::any)[key]then return false end end
return true end local function channels(c:Color3):Channels__DARKLUA_TYPE_cl
return{c.R,c.G,c.B}end local function encode(c:FrozenAccent__DARKLUA_TYPE_g?):(
Channels__DARKLUA_TYPE_cl|{[string]:Channels__DARKLUA_TYPE_cl})?if type(c)~=
'table'then return if c then channels(c)else nil end local result:{[string]:
Channels__DARKLUA_TYPE_cl}={}for _,key in stops do result[key]=channels((c::any)
[key])end return result end local function color(values:
Channels__DARKLUA_TYPE_cl):Color3 assert(type(values)=='table'and#values==3,
'Expected RGB channels')for i=1,3 do local v=values[i]assert(type(v)=='number'
and v>=0 and v<=1,'Invalid color channel')end return Color3.new(values[1],values
[2],values[3])end local function validate(s:Settings__DARKLUA_TYPE_cm):(
FrozenAccent__DARKLUA_TYPE_g?,{string})assert(Theme.Palettes[s.Theme]and type(s.
AccentTitleBar)=='boolean','Invalid theme or title bar')assert(s.Backdrop==
'Mica'or s.Backdrop=='Acrylic'or s.Backdrop=='Solid','Invalid backdrop')assert(s
.GlassBlur==nil or type(s.GlassBlur)=='boolean','Invalid glass option')assert(s.
TransparencyEffects==nil or type(s.TransparencyEffects)=='boolean',
'Invalid transparency')assert(s.Motion==nil or s.Motion=='Full'or s.Motion==
'Reduced'or s.Motion=='Off','Invalid motion mode')assert(s.Scale==nil or(type(s.
Scale)=='number'and math.abs(s.Scale)<math.huge),'Invalid scale')local recent:{
string}={}if s.RecentColors then assert(type(s.RecentColors)=='table'and#s.
RecentColors<=6,'Invalid recent colors')for _,hex in ipairs(s.RecentColors)do
assert(type(hex)=='string'and#hex==6 and hex:match('^%x+$'),
'Invalid recent color')table.insert(recent,hex)end end local value=s.Accent if
value==nil then return nil,recent end assert(type(value)=='table',
'Invalid accent')if(value::any).Accent then local ramp:{[string]:Color3}={}for _
,key in stops do ramp[key]=color((value::any)[key])end return Theme.
snapshotAccent(ramp::any),recent end return color(value::
Channels__DARKLUA_TYPE_cl),recent end local function observe(owner:
Maid__DARKLUA_TYPE_s,key:string,update:(any)->())local function refresh()local
ok,value=pcall(function()return(GuiService::any)[key]end)if ok and value~=nil
and not owner:IsDestroyed()then update(value)return true end return false end if
refresh()then pcall(function()owner:Give(GuiService:GetPropertyChangedSignal(key
):Connect(function()refresh()end))end)end end return table.freeze({sameAccent=
sameAccent,encode=encode,validate=validate,observe=observe})end function
__DARKLUA_BUNDLE_MODULES.ag():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ag if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ag=v end return v.c end end do local function
__modImpl()local Maid=__DARKLUA_BUNDLE_MODULES.d()local Flux=
__DARKLUA_BUNDLE_MODULES.h()local Workspace=game:GetService('Workspace')local
Lighting=game:GetService('Lighting')local RunService=game:GetService(
'RunService')local UserInput=game:GetService('UserInputService')local surfaces:{
[Frame]:boolean}={}local session:Maid__DARKLUA_TYPE_s?=nil local owned:{[
Instance]:boolean}=setmetatable({},{__mode='k'})::any local clearance=0.07 local
far=4096 local deep=0.5 local falloff=0.5 local saturation=0.58 local spill=
Vector2.new(13,7)local shortSpill=Vector2.new(5,5)local shortView=540 local
grain=0.001 local tolerance=1e-5 local function fit(camera:Camera,basis:CFrame,
depth:number,gutter:Vector2,frame:Frame,mesh:BlockMesh):number local function
point(pos:Vector2):Vector3 local direction=basis:VectorToObjectSpace(camera:
ScreenPointToRay(pos.X,pos.Y).Direction)return direction*(-depth/direction.Z)end
local size=frame.AbsoluteSize local inset=Vector2.new(math.min(gutter.X,size.X*
0.1),math.min(gutter.Y,size.Y*0.1))local a=point(frame.AbsolutePosition+inset)
local b=point(frame.AbsolutePosition+size-inset)local scale=Vector3.new(b.X-a.X,
a.Y-b.Y,0)/grain if(mesh.Scale-scale).Magnitude*grain>tolerance then mesh.Scale=
scale end local offset=(a+b)/2 if(mesh.Offset-offset).Magnitude>tolerance then
mesh.Offset=offset end return math.max(a.Magnitude,b.Magnitude,Vector3.new(a.X,b
.Y,a.Z).Magnitude,Vector3.new(b.X,a.Y,a.Z).Magnitude)end local function mount(
owner:Maid__DARKLUA_TYPE_s,camera:Camera)local effect=Flux.create(owner,
'DepthOfFieldEffect',camera,function(v:DepthOfFieldEffect)owned[v]=true v.Name=
'VitraGlass'v.InFocusRadius=0 v.NearIntensity=1 v.FarIntensity=0 end)local
panels:{[Frame]:{part:Part,mesh:BlockMesh}}={}for frame in surfaces do local
part=Flux.create(owner,'Part',effect,function(p:Part)p.Name='AcrylicPane'p.
Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=
false p.Material=Enum.Material.Glass p.Color=Color3.new(1,1,1)p.Transparency=
0.999 p.Size=Vector3.one*grain end)local mesh=Flux.create(owner,'BlockMesh',part
,function(m:BlockMesh)m.Name='AcrylicMesh'end)panels[frame]={part=part,mesh=mesh
}end local focused=-1 local function place()if owner:IsDestroyed()then return
end local basis=camera.CFrame local depth=clearance-camera.NearPlaneZ local at=
basis.Position if math.max(math.abs(at.X),math.abs(at.Y),math.abs(at.Z))>far
then depth=math.max(depth,deep)end local gutter=if camera.ViewportSize.Y<
shortView then shortSpill else spill local reach=0 for frame,pane in panels do
reach=math.max(reach,fit(camera,basis,depth,gutter,frame,pane.mesh))if pane.part
.CFrame~=basis then pane.part.CFrame=basis end end local focus=math.max(0,reach/
saturation-falloff)if math.abs(focus-focused)>0.001 then focused=focus effect.
FocusDistance=focus end end place()owner:Give(RunService.PreRender:Connect(
function()task.defer(place)end))end local function watch(owner:
Maid__DARKLUA_TYPE_s)local active:Maid__DARKLUA_TYPE_s?=nil local function
cameraChanged()if active then active:Destroy()active=nil end local camera=
Workspace.CurrentCamera if not camera then return end local scope=owner:Fork()
active=scope local layer:Maid__DARKLUA_TYPE_s?=nil local function refresh()if
layer then layer:Destroy()layer=nil end if UserInput.VREnabled or Lighting:
FindFirstChildOfClass('DepthOfFieldEffect')or camera:FindFirstChildOfClass(
'DepthOfFieldEffect')then return end local render=scope:Fork()layer=render local
ok=pcall(mount,render,camera)if not ok then render:Destroy()end end local
function changed(child:Instance)if child:IsA('DepthOfFieldEffect')and not owned[
child]then refresh()end end scope:Give(UserInput:GetPropertyChangedSignal(
'VREnabled'):Connect(refresh))for _,host in{camera,Lighting}do scope:Give(host.
ChildAdded:Connect(changed))scope:Give(host.ChildRemoved:Connect(changed))end
refresh()end owner:Give(Workspace:GetPropertyChangedSignal('CurrentCamera'):
Connect(cameraChanged))cameraChanged()end local function rebuild()if session
then session:Destroy()session=nil end if next(surfaces)then local owner=Maid.
new()session=owner watch(owner)end end local function attach(owner:
Maid__DARKLUA_TYPE_s,frame:Frame)if not RunService or not RunService:IsClient()
then return end surfaces[frame]=true owner:Give(function()surfaces[frame]=nil
rebuild()end)rebuild()end return table.freeze({attach=attach})end function
__DARKLUA_BUNDLE_MODULES.ah():typeof(__modImpl())local v=
__DARKLUA_BUNDLE_MODULES.cache.ah if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.ah=v end return v.c end end do local function
__modImpl()local StatusBar=__DARKLUA_BUNDLE_MODULES.ac()local Identity=
__DARKLUA_BUNDLE_MODULES.l()local Players=game:GetService('Players')local Input=
game:GetService('UserInputService')local Tweens=game:GetService('TweenService')
local Tab=__DARKLUA_BUNDLE_MODULES.ab()local UI=__DARKLUA_BUNDLE_MODULES.i()
local Notification=__DARKLUA_BUNDLE_MODULES.N()local Keybind=
__DARKLUA_BUNDLE_MODULES.Y()local Dialog=__DARKLUA_BUNDLE_MODULES.ae()local
TeachingTip=__DARKLUA_BUNDLE_MODULES.ad()local Actions=__DARKLUA_BUNDLE_MODULES.
k()local TitleSearch=__DARKLUA_BUNDLE_MODULES.af()local CommandBar=
__DARKLUA_BUNDLE_MODULES.C()local Maid=__DARKLUA_BUNDLE_MODULES.d()local
Shortcuts=__DARKLUA_BUNDLE_MODULES.j()local Flux=__DARKLUA_BUNDLE_MODULES.h()
local Theme=__DARKLUA_BUNDLE_MODULES.a()local Appearance=
__DARKLUA_BUNDLE_MODULES.ag()local Glass=__DARKLUA_BUNDLE_MODULES.ah()local
Layout=__DARKLUA_BUNDLE_MODULES.f()local motion=Theme.Motion local windows=0
local groups:{[Instance]:{FocusEntry__DARKLUA_TYPE_cv}}=setmetatable({},{__mode=
'k'})::any local function trackFocus(owner:Maid__DARKLUA_TYPE_s,parent:Instance,
shell:Frame,gui:ScreenGui)local stack=groups[parent]or{}local active,setActive=
Flux.signal(true)local entry:FocusEntry__DARKLUA_TYPE_cv={setActive=setActive,
gui=gui,base=gui.DisplayOrder}local function focus(visible:boolean)local index=
table.find(stack,entry)if index then table.remove(stack,index)end if visible
then local slot=#stack+1 while slot>1 and stack[slot-1].base>entry.base do slot
-=1 end table.insert(stack,slot,entry)end local updateActive=visible or active()
local order=-math.huge for i,item in stack do order=math.max(item.base,order+1)
item.gui.DisplayOrder=order if updateActive then item.setActive(if visible then
item==entry else i==#stack)end end if not visible then setActive(false)end end
groups[parent]=stack focus(true)owner:Give(shell.InputBegan:Connect(function(
event)if event.UserInputType==Enum.UserInputType.MouseButton1 or event.
UserInputType==Enum.UserInputType.Touch then focus(true)end end))owner:Give(
function()focus(false)end)return active,focus end local function build(owner:
Maid__DARKLUA_TYPE_s,options:Options__DARKLUA_TYPE_ct):Window__DARKLUA_TYPE_cu
windows+=1 owner:Give(function()windows-=1 end)local parent=options.Parent or
Players.LocalPlayer:WaitForChild('PlayerGui')local themeName:
Name__DARKLUA_TYPE_e=if options.Theme and Theme.Palettes[options.Theme]then
options.Theme else'Dark'local customAccent:FrozenAccent__DARKLUA_TYPE_g?=Theme.
snapshotAccent(options.Accent)local backdrop:Backdrop__DARKLUA_TYPE_cj=options.
Backdrop or(if options.Acrylic then'Acrylic'else'Solid')local transparency=
options.TransparencyEffects local glassEnabled,setGlassEnabled=Flux.signal(
options.GlassBlur==true)local requestedMotion=options.Motion local
prefersReduced=false local preferredAlpha=1 local recent:{string}={}local
revision,setRevision=Flux.signal(0)local function opacityPreference():number if
transparency~=nil then return if transparency then 1 else 0 end return
preferredAlpha end local function material():number if Theme.Palettes[themeName]
.IsContrast or backdrop=='Solid'then return 0 end return opacityPreference()*(if
backdrop=='Mica'then 0.045 else 0.12)end local amount,setAmount=Flux.signal(
material())local acrylicAmount,setAcrylicAmount=Flux.signal(if backdrop==
'Acrylic'then material()*0.55 else 0)local function resolvePalette():typeof(
Theme.Dark)return Theme.withMaterial(Theme.Palettes[themeName],customAccent,
material())end local palette,setPalette=Flux.signal(resolvePalette())local
function updateMaterials()local alpha=material()setAmount(alpha)
setAcrylicAmount(if backdrop=='Acrylic'then alpha*0.55 else 0)setPalette(
resolvePalette())end local function bind(paint:(typeof(Theme.Dark))->())Flux.
effect(owner,function()paint(palette())end)end local mode:
MotionMode__DARKLUA_TYPE_x=options.Motion or'Full'local continuousMotion,
setContinuousMotion=Flux.signal(mode=='Full')local function getMotion():
MotionMode__DARKLUA_TYPE_x return mode end local running:{[Instance]:Tween}={}
owner:Give(function()for _,tween in running do tween:Cancel()tween:Destroy()end
table.clear(running)end)local function animate(target:Instance,duration:number,
goal:{[string]:any})local previous=running[target]if previous then previous:
Cancel()previous:Destroy()end if mode=='Off'then running[target]=nil for key,
value in goal do(target::any)[key]=value end return end local tween=Tweens:
Create(target,TweenInfo.new(duration,motion.Style,motion.Direction),goal)running
[target]=tween tween:Play()end local create=Flux.create local gui=create(owner,
'ScreenGui',nil,function(g:ScreenGui)g.Name='Vitra'g.ResetOnSpawn=false g.
DisplayOrder=options.DisplayOrder or 1 g.ScreenInsets=Enum.ScreenInsets.
CoreUISafeInsets g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling end)local function
frame(container:Instance,name:string):Frame return create(owner,'Frame',
container,function(f:Frame)f.Name=name f.Size=UDim2.fromScale(1,1)f.
BackgroundTransparency=1 f.BorderSizePixel=0 end)end local safe=frame(gui,
'SafeArea')local view=frame(safe,'Canvas')local scaler=create(owner,'UIScale',
view,function(v:UIScale)v.Scale=1 end)local viewport,setViewport=Flux.signal(
safe.AbsoluteSize)local scaleOverride,setScaleOverride=Flux.signal(options.Scale
)local touchOnly=UI.isTouchOnly()local function scale():number return Layout.
scale(viewport(),scaleOverride(),touchOnly)end Flux.effect(owner,function()local
factor=scale()scaler.Scale=factor view.Size=UDim2.fromScale(1/factor,1/factor)
end)local toastGui=create(owner,'ScreenGui',nil,function(g:ScreenGui)g.Name=
'VitraNotifications'g.ResetOnSpawn=false g.DisplayOrder=(options.DisplayOrder or
1)+100 g.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets g.ZIndexBehavior=Enum.
ZIndexBehavior.Sibling end)local toastView=frame(toastGui,'ToastCanvas')local
toastScaler=create(owner,'UIScale',toastView,function(v:UIScale)v.Name=
'ToastScale'end)Flux.effect(owner,function()local factor=scale()toastScaler.
Scale=factor toastView.Size=UDim2.fromScale(1/factor,1/factor)end)local shell=
frame(view,'Window')shell.Active=true shell.ZIndex=2 shell.
BackgroundTransparency=0 local shellCorner=UI.corner(owner,shell,Theme.Radius.
Surface)local active,focus=trackFocus(owner,parent,shell,gui)local isMaximized,
setMaximized=Flux.signal(false)local accented,setAccented=Flux.signal(options.
AccentTitleBar==true)local function captionInk(p:typeof(Theme.Dark))local ink=if
accented()then Theme.accentInk(p.AccentBase)else p.TextPrimary return if active(
)or p.IsContrast then ink else ink:Lerp(if accented()then p.AccentBase else p.
LayerFillAlt,0.38)end local header=frame(shell,'TitleBar')local headerCorner=UI.
corner(owner,header,Theme.Radius.Surface)local outline=frame(shell,
'WindowBorder')outline.ZIndex=5 local outlineCorner=UI.corner(owner,outline,
Theme.Radius.Surface)local rim=UI.hairline(owner,outline,scale)header.Size=UDim2
.new(1,0,0,Layout.Header)local backWidth=if options.BackButton and options.
NavigationMode~='Top'then 40 else 0 local leading=Layout.Rail+backWidth local
drag=frame(header,'DragRegion')drag.Active=true drag.Position=UDim2.fromOffset(
leading,0)drag.Size=UDim2.new(1,(if options.Resizable==false then-144 else-188)-
backWidth,1,0)local hasWindowIcon=options.Icon~=nil and options.Icon~=''local
isGlyphWindowIcon=hasWindowIcon and((options.Icon::string):sub(1,6)=='vitra:'or
UI.isGlyphName(options.Icon::string))local inset=if hasWindowIcon then 28 else 0
if hasWindowIcon and not isGlyphWindowIcon then local icon=options.Icon::string
create(owner,'ImageLabel',drag,function(i:ImageLabel)i.Name='Icon'i.
BackgroundTransparency=1 i.Size=UDim2.fromOffset(16,16)i.Position=UDim2.
fromOffset(0,16)i.Image=icon i.ScaleType=Enum.ScaleType.Fit end)end local
function caption(value:string,secondary:boolean)local label=create(owner,
'TextLabel',drag,function(l:TextLabel)l.Name=if secondary then'Subtitle'else
'Title'l.BackgroundTransparency=1 l.Text=value l.TextTruncate=Enum.TextTruncate.
AtEnd l.TextXAlignment=Enum.TextXAlignment.Left l.Font=Theme.Typography.Body l.
FontFace=if secondary then Theme.Typography.BodyFace else Theme.Typography.
MediumFace l.TextSize=Theme.Typography.CaptionSize l.Position=UDim2.fromOffset(
inset,14)l.Size=UDim2.new(1,-inset,0,20)end)bind(function(p)label.TextColor3=if
secondary and not accented()then p.TextSecondary else captionInk(p)end)return
label end local primary=caption(options.Title,false)if options.Subtitle then
local subtitle=caption(options.Subtitle,true)local subtitleWidth=UI.measure(
options.Subtitle,subtitle.TextSize,Theme.Typography.Body,Vector2.new(10000,20)).
X local separator=frame(drag,'CaptionDivider')separator.BackgroundTransparency=0
separator.Size=UDim2.fromOffset(1,14)bind(function(p)separator.BackgroundColor3=
if accented()then p.AccentBase:Lerp(captionInk(p),0.35)else p.StrokeDefault end)
local function align()local width=math.min(math.ceil(primary.TextBounds.X/scale(
))+2,math.max(0,drag.AbsoluteSize.X/scale()-inset))primary.Size=UDim2.new(1,-
inset,0,20)separator.Position=UDim2.fromOffset(inset+width+9,17)subtitle.
Position=UDim2.fromOffset(inset+width+20,14)subtitle.Visible=drag.AbsoluteSize.X
/scale()>=inset+width+20+subtitleWidth+2 separator.Visible=subtitle.Visible
subtitle.Size=UDim2.new(1,-inset-width-20,0,20)end owner:Give(primary:
GetPropertyChangedSignal('TextBounds'):Connect(align))owner:Give(drag:
GetPropertyChangedSignal('AbsoluteSize'):Connect(align))Flux.effect(owner,align)
end local isTouch=UI.isTouchOnly()local capW=46 local capH=Layout.Header local
closeCorner:UICorner?=nil local function control(name:string,position:UDim2,
destructive:boolean?,floating:boolean?):(TextButton,()->boolean)local button=
create(owner,'TextButton',header,function(b:TextButton)b.Name=name b.
AutoButtonColor=false b.BackgroundTransparency=1 b.BorderSizePixel=0 b.Size=if
floating then UDim2.fromOffset(40,if isTouch then 40 else 36)else UDim2.
fromOffset(capW,capH)b.Position=position b.Font=Theme.Typography.Body b.TextSize
=16 b.Text=''end)if floating then UI.corner(owner,button,Theme.Radius.Control)
elseif destructive then local c=UI.corner(owner,button,Theme.Radius.Surface)
closeCorner=c c.TopLeftRadius=UDim.new(0,0)c.BottomLeftRadius=UDim.new(0,0)c.
BottomRightRadius=UDim.new(0,0)end local over,pressed=false,false local
lastPalette:typeof(Theme.Dark)?=nil local function isHot()return destructive==
true and(over or pressed)end local function update(snap:boolean?)local p=
palette()if button.Interactable==false then over,pressed=false,false end local
goalColor=if destructive then(if pressed then p.ClosePressed elseif over then p.
CloseHover else p.SubtleFillHover)else(if pressed then p.SubtleFillPressed else
p.SubtleFillHover)local goalTrans=if over or pressed then(if destructive then 0
elseif pressed then p.SubtleFillPressedTransparency else p.
SubtleFillHoverTransparency)else 1 if accented()and not destructive then
goalColor=if captionInk(p)==Color3.new()then Color3.new(1,1,1)else Color3.new()
goalTrans=if pressed then 0.79 elseif over then 0.87 else 1 end if snap then if
running[button]then running[button]:Cancel()running[button]:Destroy()running[
button]=nil end button.BackgroundColor3=goalColor button.BackgroundTransparency=
goalTrans else animate(button,if pressed then motion.Press else motion.Hover,{
BackgroundTransparency=goalTrans,BackgroundColor3=goalColor})end end bind(
function(p)local snap=lastPalette~=nil and lastPalette~=p lastPalette=p update(
snap or(not over and not pressed))end)owner:Give(button.MouseEnter:Connect(
function()over=true update()end))owner:Give(button.MouseLeave:Connect(function()
over,pressed=false,false update()end))owner:Give(button.MouseButton1Down:
Connect(function()pressed=true update()end))owner:Give(button.MouseButton1Up:
Connect(function()pressed=false update()end))return button,isHot end local capY=
if isTouch then 4 else 6 local topNav=options.NavigationMode=='Top'local menu=
control('ToggleNavigation',UDim2.fromOffset(4+backWidth,capY),false,true)local
backButton:TextButton?=nil if options.BackButton then backButton=control(
'NavigateBack',UDim2.fromOffset(4,capY),false,true)end local minimize=control(
'Minimize',UDim2.new(1,-capW*2,0,0))local maximize=control('Maximize',UDim2.new(
1,-capW*2,0,0))maximize.Visible=options.Resizable~=false if maximize.Visible
then minimize.Position=UDim2.new(1,-capW*3,0,0)end local close,closeHot=control(
'Close',UDim2.new(1,-capW,0,0),true)menu.Visible=not topNav local footer,
setFooter=Flux.signal(0)local status:Handle__DARKLUA_TYPE_ca?=nil local clip=
frame(shell,'Body')clip.Position=UDim2.fromOffset(0,Layout.Header)clip.Size=
UDim2.new(1,0,1,-Layout.Header)clip.ClipsDescendants=true local body=frame(clip,
'BodyLayout')local navigation=frame(body,'Navigation')navigation.
ClipsDescendants=true navigation.ZIndex=4 local dismissPane=create(owner,
'TextButton',body,function(b:TextButton)b.Name='DismissNavigation'b.Size=UDim2.
fromScale(1,1)b.BackgroundTransparency=1 b.Text=''b.AutoButtonColor=false b.
Selectable=false b.Visible=false b.ZIndex=3 end)local navSurface=frame(body,
'PaneSurface')local navCorner=UI.corner(owner,navSurface,Theme.Radius.Surface)
navCorner.TopLeftRadius=UDim.new(0,0)navSurface.ZIndex=3 navSurface.
BackgroundTransparency=0 local navStroke=UI.hairline(owner,navSurface,scale)UI.
acrylic(owner,navSurface,acrylicAmount)local content=frame(body,'Content')
content.BackgroundTransparency=0 content.ClipsDescendants=true local
contentCorner=UI.corner(owner,content,Theme.Radius.Surface)contentCorner.
TopRightRadius=UDim.new(0,0)contentCorner.BottomLeftRadius=UDim.new(0,0)local
contentTopEdge=frame(body,'ContentTopEdge')contentTopEdge.BackgroundTransparency
=0 local contentLeftEdge=frame(body,'ContentLeftEdge')contentLeftEdge.
BackgroundTransparency=0 local contentCornerClip=frame(body,'ContentCornerClip')
contentCornerClip.ClipsDescendants=true local contentCornerArc=frame(
contentCornerClip,'Arc')contentCornerArc.Size=UDim2.fromOffset(Theme.Radius.
Surface*2,Theme.Radius.Surface*2)UI.corner(owner,contentCornerArc,if UI.
hasInnerStroke then Theme.Radius.Surface else Theme.Radius.Surface-1)local
contentCornerStroke=UI.hairline(owner,contentCornerArc,scale)local grip=frame(
shell,'Resize')grip.Size=UDim2.fromOffset(32,32)grip.AnchorPoint=Vector2.one
grip.Position=UDim2.fromScale(1,1)grip.ZIndex=3 grip.Active=true local gripLines
:{Frame}={}for i=1,2 do local line=frame(grip,'Line')line.AnchorPoint=Vector2.
new(0.5,0.5)line.Position=UDim2.fromOffset(21+i*3,21+i*3)line.Size=UDim2.
fromOffset(15-i*5,1)line.Rotation=-45 line.BackgroundTransparency=1 table.
insert(gripLines,line)end owner:Give(grip.MouseEnter:Connect(function()for _,
line in gripLines do animate(line,motion.Hover,{BackgroundTransparency=0})end
end))owner:Give(grip.MouseLeave:Connect(function()for _,line in gripLines do
animate(line,motion.Hover,{BackgroundTransparency=1})end end))bind(function(p)UI
.paintFlyout(p,navSurface,navStroke)local alpha=amount()shell.BackgroundColor3=p
.LayerFillAlt shell.BackgroundTransparency=alpha content.BackgroundTransparency=
alpha*0.6 header.BackgroundColor3=p.AccentBase header.BackgroundTransparency=if
accented()then 0 else 1 rim.Color=if accented()then p.AccentBase else p.
DialogStroke rim.Transparency=if accented()then 0 else p.
DialogStrokeTransparency content.BackgroundColor3=p.LayerFillDefault
contentTopEdge.BackgroundColor3=p.LayerStroke contentLeftEdge.BackgroundColor3=p
.LayerStroke contentCornerStroke.Color=p.LayerStroke for _,line in gripLines do
line.BackgroundColor3=p.StrokeStrong end end)local open,expanded=1,1 local
layout:()->()local moveWindow=UI.transition(owner,1,function(value)open=value
layout()end,false,getMotion)local movePane=UI.transition(owner,1,function(value)
expanded=value layout()end,false,getMotion)local requested=options.Size or
Vector2.new(760,540)local origin:Vector2?=nil local position,full=Vector2.zero,
requested local minimized=false local maximized=false local function placement()
:Placement__DARKLUA_TYPE_cr local at=origin return{X=at and at.X,Y=at and at.Y,
Width=requested.X,Height=requested.Y,Maximized=maximized}end local function
placed()if options.PlacementChanged then options.PlacementChanged(placement())
end end local glass:Maid__DARKLUA_TYPE_s?=nil local function updateGlass()local
enabled=glassEnabled()and acrylicAmount()>0 and gui.Enabled and not minimized if
enabled and not glass then local mount=owner:Fork()glass=mount Glass.attach(
mount,shell)elseif not enabled and glass then glass:Destroy()glass=nil end end
Flux.effect(owner,updateGlass)owner:Give(gui:GetPropertyChangedSignal('Enabled')
:Connect(updateGlass))local collapsed=options.SidebarCollapsed==true local
compact:boolean?=nil local minimal:boolean?=nil local resizeEdges:{Frame}={}
local paneOpen,setPaneOpen=Flux.signal(false)local inLayout=false local search:
Handle__DARKLUA_TYPE_ci?=nil layout=function()if inLayout then return end
inLayout=true local size=viewport()/scale()if size.X<=0 or size.Y<=0 then
inLayout=false return end local visible:Vector2 position,full,visible=Layout.
fit(size,requested,origin,open,maximized)local narrow=not topNav and Layout.
isCompact(full)local hiddenRail=topNav or full.X<Layout.MinimalWidth if compact
~=narrow or hiddenRail~=minimal then minimal=hiddenRail collapsed=if compact==
nil and options.SidebarCollapsed~=nil then options.SidebarCollapsed else narrow
compact=narrow movePane(if collapsed then 0 else 1,0)end local factor=scale()
local width=if hiddenRail then 0 elseif narrow then Layout.Rail else Layout.
sidebar(full.X,expanded)local paneWidth=if narrow then math.round(width+(math.
min(232,full.X*0.82)-width)*expanded)else width local overlay=narrow and
expanded>0 if not overlay then setPaneOpen(false)end dismissPane.Visible=overlay
navSurface.Visible=overlay navigation.Visible=topNav or paneWidth>0 navigation.
Active=overlay local radius=UDim.new(0,if maximized then 0 else Theme.Radius.
Surface)shellCorner.CornerRadius=radius outlineCorner.CornerRadius=radius
headerCorner.TopLeftRadius=radius headerCorner.TopRightRadius=radius local lower
=if footer()>0 then UDim.new()else radius contentCorner.BottomRightRadius=lower
contentCorner.BottomLeftRadius=if hiddenRail then lower else UDim.new()navCorner
.BottomLeftRadius=lower if closeCorner then closeCorner.TopRightRadius=radius
end outline.Visible=not maximized shell.Position=Layout.pixels(position,
viewport(),factor)shell.Size=Layout.pixels(visible,viewport(),factor)if search
then search.layout(full.X)end clip.Visible=open>0 local lowerRadius=UDim.new(0,
math.clamp(Theme.Radius.Surface-(visible.Y-Layout.Header),0,Theme.Radius.Surface
))headerCorner.BottomLeftRadius=if maximized then radius else lowerRadius
headerCorner.BottomRightRadius=if maximized then radius else lowerRadius body.
Size=UDim2.new(1,0,0,math.max(0,full.Y-Layout.Header-footer()))grip.Visible=
options.Resizable~=false and open==1 and not minimized and not maximized for _,
edge in resizeEdges do edge.Visible=grip.Visible end navigation.Size=if topNav
then UDim2.new(1,0,0,48)else UDim2.new(0,paneWidth,1,0)navSurface.Size=
navigation.Size if overlay then setPaneOpen(true)end local navHeight=if topNav
then 48 else 0 content.Position=UDim2.fromOffset(width,navHeight)content.Size=
UDim2.new(1,-width,1,-navHeight)local hairline=Theme.StrokeWidth/factor local r=
if hiddenRail then 0 else Theme.Radius.Surface contentCorner.TopLeftRadius=UDim.
new(0,r)contentLeftEdge.Visible=not hiddenRail contentCornerClip.Visible=not
hiddenRail local bodyH=math.max(1,full.Y-Layout.Header-footer())contentTopEdge.
Position=UDim2.fromOffset(width+r,navHeight)contentTopEdge.Size=UDim2.new(1,-
width-r,hairline/bodyH,0)contentLeftEdge.Position=UDim2.fromOffset(width,r)
contentLeftEdge.Size=UDim2.new(hairline/math.max(1,full.X),0,1,-r)
contentCornerClip.Position=UDim2.fromOffset(width,0)contentCornerClip.Size=UDim2
.fromOffset(r,r)contentCornerArc.Position=if UI.hasInnerStroke then UDim2.
fromOffset(0,0)else UDim2.fromScale(hairline/math.max(1,r),hairline/math.max(1,r
))contentCornerArc.Size=UDim2.fromOffset(r*2,r*2)for i,line in gripLines do line
.Size=UDim2.fromScale((15-i*5)/32,math.max(1,hairline)/32)end inLayout=false end
local gesture:Gesture__DARKLUA_TYPE_cw?=nil local function point(input:
InputObject):Vector2 return Vector2.new(input.Position.X,input.Position.Y)end
local function capture(region:Frame,edge:Vector2?)owner:Give(region.InputBegan:
Connect(function(input)local kind=input.UserInputType if maximized or gesture or
(kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch)then
return end if edge and not grip.Visible then return end gesture={input=input,
edge=edge,start=point(input),pos=position,size=full}end))end capture(drag,nil)if
options.Resizable~=false then capture(grip,Vector2.one)for _,side in{Vector2.
new(-1,0),Vector2.new(1,0),Vector2.new(0,-1),Vector2.new(0,1),Vector2.new(-1,-1)
,Vector2.new(1,-1),Vector2.new(-1,1),Vector2.one}do local zone=frame(shell,
'ResizeEdge'..side.X..'_'..side.Y)local width=if isTouch then 12 else 6 zone.
Active=true zone.ZIndex=6 zone.AnchorPoint=Vector2.new(if side.X<0 then 1 else 0
,if side.Y<0 then 1 else 0)zone.Position=UDim2.new(math.max(0,side.X),-side.X,
math.max(0,side.Y),-side.Y)zone.Size=UDim2.new(if side.X==0 then 1 else 0,if
side.X==0 then 0 else width,if side.Y==0 then 1 else 0,if side.Y==0 then 0 else
width)table.insert(resizeEdges,zone)capture(zone,side)end end owner:Give(Input.
InputChanged:Connect(function(input)local g=gesture if not g then return end if
g.input.UserInputType==Enum.UserInputType.Touch then if input~=g.input then
return end elseif input.UserInputType~=Enum.UserInputType.MouseMovement then
return end local delta=(point(input)-g.start)/scale()if g.edge then origin,
requested=Layout.resize(viewport()/scale(),g.pos,g.size,delta,g.edge)else origin
=g.pos+delta end layout()origin=position end))owner:Give(Input.InputEnded:
Connect(function(input)local g=gesture if g and(input==g.input or(g.input.
UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.
UserInputType.MouseButton1))then gesture=nil if g.pos~=position or g.size~=full
then placed()end end end))owner:Give(Input.WindowFocusReleased:Connect(function(
)gesture=nil end))Flux.effect(owner,layout)owner:Give(safe:
GetPropertyChangedSignal('AbsoluteSize'):Connect(function()gesture=nil
setViewport(safe.AbsoluteSize)end))local previewVersion,setPreviewVersion=Flux.
signal(0)local ctx:Context__DARKLUA_TYPE_z={owner=owner,preview=function(name:
Name__DARKLUA_TYPE_e)previewVersion()local base=Theme.Palettes[name]local alpha=
if base.IsContrast then 0 else amount()return Theme.withMaterial(base,
customAccent,alpha),accented(),alpha end,view=view,shell=shell,palette=palette,
scale=scale,canUseShortcuts=function()return active()and gui.Enabled and not
minimized and not paneOpen()end,tabViews={},motion=getMotion,continuousMotion=
continuousMotion,acrylic=acrylicAmount,textRevision=revision,sequence=0,stack=
Notification.stack(owner,toastView,options.NotificationPosition)}owner:Give(
Input.InputEnded:Connect(function(key)if ctx.capturedInput==key then ctx.
capturedInput=nil end end))local root:Scope__DARKLUA_TYPE_E={owner=owner,host=
view,ctx=ctx}local toastRoot:Scope__DARKLUA_TYPE_E={owner=owner,host=toastView,
ctx=setmetatable({view=toastView},{__index=ctx,__newindex=ctx})::any}UI.shadow(
root,body,navSurface,Theme.Radius.Surface,3,nil,nil,nil,nil,function()return if
paneOpen()then 1 else 0 end)UI.windowShadow(root,shell,function()return if
isMaximized()then 0 elseif active()then 1 else 0.45 end)for _,capBtn in{menu,
minimize,maximize,close}do UI.focusRing(root,capBtn,Theme.Radius.Control)end UI.
tooltip(root,menu,function()return if collapsed then'Expand navigation'else
'Collapse navigation'end)UI.tooltip(root,minimize,function()return if minimized
then'Restore'else'Minimize'end)UI.tooltip(root,maximize,function()return if
maximized then'Restore down'else'Maximize'end)UI.tooltip(root,close,'Close')if
isGlyphWindowIcon then UI.glyph(root,drag,options.Icon::string,0,16,function(p)
return if accented()then captionInk(p)else p.AccentText end,16)end UI.glyph(root
,menu,'menu',12,10,captionInk,16)local minBar=UI.frame(root,minimize,'Bar',UDim2
.fromOffset(10,1))minBar.AnchorPoint=Vector2.new(0.5,0.5)minBar.Position=UDim2.
fromScale(0.5,0.5)minBar.BackgroundTransparency=0 local restoreBar=UI.frame(root
,minimize,'RestoreBar',UDim2.fromOffset(1,10))restoreBar.AnchorPoint=Vector2.
new(0.5,0.5)restoreBar.Position=UDim2.fromScale(0.5,0.5)restoreBar.
BackgroundTransparency=0 restoreBar.Visible=false local sqFrame=UI.frame(root,
maximize,'Square',UDim2.fromOffset(10,10))sqFrame.AnchorPoint=Vector2.new(0.5,
0.5)sqFrame.Position=UDim2.fromScale(0.5,0.5)local sqEdges:{Frame}={}local
function makeEdge(container:Instance,x:number,y:number,w:number,h:number)local e
=create(owner,'Frame',container,function(f:Frame)f.BorderSizePixel=0 f.
BackgroundTransparency=0 f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.
fromOffset(w,h)end)table.insert(sqEdges,e)return e end local sqTop=makeEdge(
sqFrame,0,0,10,1)local sqBot=makeEdge(sqFrame,0,9,10,1)sqBot.AnchorPoint=Vector2
.new(0,1)sqBot.Position=UDim2.fromScale(0,1)local sqLeft=makeEdge(sqFrame,0,0,1,
10)local sqRight=makeEdge(sqFrame,9,0,1,10)sqRight.AnchorPoint=Vector2.new(1,0)
sqRight.Position=UDim2.fromScale(1,0)local back=UI.frame(root,maximize,
'RestoreCorner',UDim2.fromOffset(9,9))back.AnchorPoint=Vector2.new(0.5,0.5)back.
Position=UDim2.new(0.5,1,0.5,-1)back.Visible=false local backTop=makeEdge(back,0
,0,9,1)local backRight=makeEdge(back,8,0,1,9)backRight.AnchorPoint=Vector2.new(1
,0)backRight.Position=UDim2.fromScale(1,0)local closeLines:{Frame}={}for _,angle
in{45,-45}do local bar=UI.frame(root,close,'Path',UDim2.fromScale(13/capW,1.35/
capH))bar.AnchorPoint=Vector2.new(0.5,0.5)bar.Position=UDim2.fromScale(0.5,0.5)
bar.Rotation=angle bar.BackgroundTransparency=0 UI.round(root,bar,'Pill')table.
insert(closeLines,bar)end local function paintCloseGlyph()local p=palette()local
c=if not closeHot()then captionInk(p)elseif p.IsContrast then p.TextOnAccent
else Color3.new(1,1,1)for _,bar in closeLines do bar.BackgroundColor3=c end end
local function layoutCaptionStrokes()local t=math.max(1,Theme.StrokeWidth/scale(
))local ct=math.max(1.25,1.2/scale())local sqDim=if maximized then 8 else 10
minBar.Size=UDim2.fromScale(10/capW,t/capH)restoreBar.Size=UDim2.fromScale(t/
capW,10/capH)sqTop.Size=UDim2.new(1,0,t/sqDim,0)sqBot.Size=UDim2.new(1,0,t/sqDim
,0)sqLeft.Size=UDim2.new(t/sqDim,0,1,0)sqRight.Size=UDim2.new(t/sqDim,0,1,0)
backTop.Size=UDim2.new(1,0,t/9,0)backRight.Size=UDim2.new(t/9,0,1,0)for _,bar in
closeLines do bar.Size=UDim2.fromScale(13/capW,ct/capH)end end owner:Give(close.
MouseEnter:Connect(paintCloseGlyph))owner:Give(close.MouseLeave:Connect(
paintCloseGlyph))owner:Give(close.MouseButton1Down:Connect(paintCloseGlyph))
owner:Give(close.MouseButton1Up:Connect(paintCloseGlyph))bind(function(p)minBar.
BackgroundColor3=captionInk(p)restoreBar.BackgroundColor3=captionInk(p)for _,e
in sqEdges do e.BackgroundColor3=captionInk(p)end layoutCaptionStrokes()
paintCloseGlyph()end)Flux.effect(owner,layoutCaptionStrokes)local function
switchMaximized()if options.Resizable==false then return end gesture=nil
maximized=not maximized setMaximized(maximized)back.Visible=maximized sqFrame.
Size=if maximized then UDim2.fromOffset(8,8)else UDim2.fromOffset(10,10)sqFrame.
Position=if maximized then UDim2.new(0.5,-1,0.5,1)else UDim2.fromScale(0.5,0.5)
layoutCaptionStrokes()layout()end local function toggleMaximize()
switchMaximized()placed()end local lastTitleClick=0 local lastTitlePos=Vector2.
zero local function onDoubleClick(region:Frame)owner:Give(region.InputBegan:
Connect(function(input)if options.Resizable==false or input.UserInputType~=Enum.
UserInputType.MouseButton1 then return end local now=os.clock()local pos=point(
input)if now-lastTitleClick<=0.32 and(pos-lastTitlePos).Magnitude<=6 then
lastTitleClick=0 toggleMaximize()else lastTitleClick=now lastTitlePos=pos end
end))end onDoubleClick(drag)owner:Give(maximize.Activated:Connect(toggleMaximize
))local profile=options.Profile if profile then local avatar=Identity.portrait(
root,navigation,36,profile.Name,profile.Image)local name=UI.label(root,
navigation,profile.Name,false)local detail=UI.label(root,navigation,profile.
Detail,true)name.FontFace=Theme.Typography.SemiBoldFace name.TextSize=Theme.
Typography.BodySize detail.TextSize=Theme.Typography.CaptionSize if topNav then
UI.tooltip(root,avatar,profile.Name..' \u{b7} '..profile.Detail)end local
function resizeProfile()local width=navigation.AbsoluteSize.X/scale()if topNav
then avatar.Position=UDim2.new(1,-44,0,6)avatar.Visible=true name.Visible=false
detail.Visible=false return end local visible=width>=140 local showAvatar=width
>=108 local avatarSize=36 local opacity=math.clamp((width-108)/56,0,1)name.
TextTransparency=1-opacity detail.TextTransparency=1-opacity avatar.Visible=
showAvatar avatar.Size=UDim2.fromOffset(avatarSize,avatarSize)avatar.Position=
UDim2.fromOffset(12,math.round((56-avatarSize)/2))local left=if showAvatar then
12+avatarSize+10 else 12 name.Position=UDim2.fromOffset(left,11)detail.Position=
UDim2.fromOffset(left,29)name.Size=UDim2.new(1,-left-10,0,18)detail.Size=name.
Size name.Visible=visible detail.Visible=visible end owner:Give(navigation:
GetPropertyChangedSignal('AbsoluteSize'):Connect(resizeProfile))resizeProfile()
end local function setCollapsed(value:boolean)if owner:IsDestroyed()or collapsed
==value then return end collapsed=value movePane(if value then 0 else 1,if value
then motion.Control else motion.Slide)end local function dismissNavigation()if
compact then setCollapsed(true)end end owner:Give(dismissPane.Activated:Connect(
dismissNavigation))local tabs=Tab.attach(owner,navigation,content,ctx,profile~=
nil,dismissNavigation,topNav)if backButton then local button=backButton UI.
focusRing(root,button,Theme.Radius.Control)UI.tooltip(root,button,'Back')UI.
glyph(root,button,'arrowLeft',12,10,function(p)local ink=captionInk(p)return if
tabs.canGoBack()then ink elseif p.IsContrast then(if accented()then ink else p.
TextDisabled)else ink:Lerp(if accented()then p.AccentBase else p.LayerFillAlt,
0.64)end,16)Flux.effect(owner,function()local enabled=tabs.canGoBack()button.
Interactable=enabled button.Selectable=enabled if not enabled then button.
BackgroundTransparency=1 end end)owner:Give(button.Activated:Connect(function()
tabs.goBack()end))owner:Give(Input.InputBegan:Connect(function(key,processed)if
processed or key.KeyCode~=Enum.KeyCode.Left or ctx.popup or not ctx.
canUseShortcuts()then return end if(Input:IsKeyDown(Enum.KeyCode.LeftAlt)or
Input:IsKeyDown(Enum.KeyCode.RightAlt))and not Input:GetFocusedTextBox()then
tabs.goBack()end end))end local searchOptions=options.Search if searchOptions
then search=TitleSearch.new(root,{header=header,drag=drag,options=if type(
searchOptions)=='table'then searchOptions else{},pages=tabs.pages,onNavigate=
dismissNavigation,title=primary,leading=leading,ink=captionInk,backing=function(
p)return if accented()then p.AccentBase else p.LayerFillAlt end,inset=inset,
captions=(if options.Resizable==false then 2 else 3)*capW,capture=function(
region:Frame)capture(region,nil)onDoubleClick(region)end})layout()end local
paneKeys:Maid__DARKLUA_TYPE_s?=nil Flux.effect(owner,function()if paneKeys then
paneKeys:Destroy()paneKeys=nil end if paneOpen()then local keys=owner:Fork()
paneKeys=keys UI.trapFocus(keys,ctx,navigation,tabs.getSelectedButton,menu)keys:
Give(Input.InputBegan:Connect(function(event)if event.KeyCode==Enum.KeyCode.
Escape and active()and not ctx.popup then dismissNavigation()end end))end end)
local function resize(factor:number?)gesture=nil UI.dismiss(ctx)if origin and
not maximized then local nextScale=Layout.scale(viewport(),factor,touchOnly)
origin=(position+full/2)*(scale()/nextScale)-full/2 end setScaleOverride(factor)
end local function snapshot():Settings__DARKLUA_TYPE_cm return{Theme=themeName,
Accent=Appearance.encode(customAccent),AccentTitleBar=accented(),Backdrop=
backdrop,GlassBlur=glassEnabled(),TransparencyEffects=transparency,Scale=
scaleOverride(),Motion=requestedMotion,RecentColors=table.clone(recent)}end
local function changed()if options.AppearanceChanged then options.
AppearanceChanged(snapshot())end end local function refresh()mode=
requestedMotion or(if prefersReduced then'Reduced'else'Full')
setContinuousMotion(mode=='Full')updateMaterials()setPreviewVersion(
previewVersion()+1)changed()end local observing=false Appearance.observe(owner,
'ReducedMotionEnabled',function(value)if prefersReduced==(value==true)then
return end prefersReduced=value==true if not requestedMotion then mode=if
prefersReduced then'Reduced'else'Full'setContinuousMotion(mode=='Full')if
observing then changed()end end end)Appearance.observe(owner,
'PreferredTransparency',function(value)if type(value)=='number'and
preferredAlpha~=value then preferredAlpha=math.clamp(value,0,1)updateMaterials()
if observing and transparency==nil then changed()end end end)Appearance.observe(
owner,'PreferredTextSize',function()setRevision(revision()+1)end)observing=true
local toggleKey:(Enum.KeyCode|Enum.UserInputType)?=nil local toggleListener:
Maid__DARKLUA_TYPE_s?=nil local window:Window__DARKLUA_TYPE_cu window={Notify=
function(_self:Window__DARKLUA_TYPE_cu,config:Options__DARKLUA_TYPE_a8)return
Notification.new(toastRoot,config)end,Dialog=function(_self:
Window__DARKLUA_TYPE_cu,config:Options__DARKLUA_TYPE_cf)return Dialog.new(root,
config)end,TeachingTip=function(_self:Window__DARKLUA_TYPE_cu,config:
Options__DARKLUA_TYPE_cd)return TeachingTip.new(root,config)end,MenuFlyout=
function(_self:Window__DARKLUA_TYPE_cu,config:MenuFlyoutOptions__DARKLUA_TYPE_N)
return Actions.menuFlyout(root,config)end,CommandBarFlyout=function(_self:
Window__DARKLUA_TYPE_cu,config:FlyoutOptions__DARKLUA_TYPE_aJ)return CommandBar.
flyout(root,config)end,AddAccelerator=function(_self:Window__DARKLUA_TYPE_cu,
chord:string,callback:()->())assert(string.find(chord,'%S'),
'Accelerator requires a key')local scope=UI.child(root)Shortcuts.bind(scope,
chord,callback)return{Destroy=function(_:unknown)scope.owner:Destroy()end}end,
Flyout=function(_self:Window__DARKLUA_TYPE_cu,config:
FlyoutOptions__DARKLUA_TYPE_cq)local pop=UI.popup(root,config.Anchor,config.
Width or 280,config.Height or 160)local function close()pop.owner:Destroy()end
if not pop.owner:IsDestroyed()then local ok,problem=pcall(function()config.
Build(pop.host::Frame,close)local paint=config.Paint if paint and not pop.owner:
IsDestroyed()then UI.paint(pop,function(p)paint(pop.host::Frame,p)end)end end)if
not ok then close()error(problem,2)end end return{Destroy=function(_:unknown)
close()end}end,GoBack=function(_self:Window__DARKLUA_TYPE_cu)return tabs.goBack(
)end,CanGoBack=function(_self:Window__DARKLUA_TYPE_cu)return tabs.canGoBack()end
,AddStatusBar=function(_:Window__DARKLUA_TYPE_cu,o:Options__DARKLUA_TYPE_b9)if
status then status:Destroy()end setFooter(32)local result=StatusBar.new({owner=
owner,ctx=ctx,host=clip},o,function()status=nil if not owner:IsDestroyed()then
setFooter(0)end end)status=result return result end,AddTab=function(_self:
Window__DARKLUA_TYPE_cu,config:Options__DARKLUA_TYPE_bW):Tab__DARKLUA_TYPE_bX
return tabs.addTab(config)end,AddGroup=function(_self:Window__DARKLUA_TYPE_cu,
config:GroupOptions__DARKLUA_TYPE_bY):Group__DARKLUA_TYPE_bZ return tabs.
addGroup(config)end,AddHeader=function(_self:Window__DARKLUA_TYPE_cu,title:
string):Header__DARKLUA_TYPE_b_ return tabs.addHeader(title)end,AddSeparator=
function(_self:Window__DARKLUA_TYPE_cu):Separator__DARKLUA_TYPE_b0 return tabs.
addSeparator()end,SelectTab=function(_self:Window__DARKLUA_TYPE_cu,target:number
|string|Tab__DARKLUA_TYPE_bX):boolean return tabs.selectTab(target)end,
GetSelectedTab=function(_self:Window__DARKLUA_TYPE_cu):Tab__DARKLUA_TYPE_bX?
return tabs.getSelectedTab()end,Content=content,Navigation=navigation,GetMotion=
getMotion,GetAppearance=snapshot,GetPalette=function(_)return palette()end,
GetTransparencyEffects=function()return opacityPreference()>0 end,
ApplyAppearance=function(_,settings:Settings__DARKLUA_TYPE_cm)if owner:
IsDestroyed()then return end local accent,history=Appearance.validate(settings)
if settings.Theme==themeName and settings.AccentTitleBar==accented()and settings
.Backdrop==backdrop and(settings.GlassBlur==true)==glassEnabled()and settings.
TransparencyEffects==transparency and settings.Motion==requestedMotion and
settings.Scale==scaleOverride()and Appearance.sameAccent(customAccent,accent)and
table.concat(recent)==table.concat(history)then return end themeName,
customAccent,recent=settings.Theme,accent,history backdrop,transparency,
requestedMotion=settings.Backdrop,settings.TransparencyEffects,settings.Motion
setGlassEnabled(settings.GlassBlur==true)setAccented(settings.AccentTitleBar)if
scaleOverride()~=settings.Scale then resize(settings.Scale)end refresh()end,
SetMotion=function(_,nextMode:MotionMode__DARKLUA_TYPE_x)local valid=nextMode==
'Full'or nextMode=='Reduced'or nextMode=='Off'assert(valid,'Invalid motion mode'
)if owner:IsDestroyed()or requestedMotion==nextMode then return end
requestedMotion=nextMode refresh()end,GetScale=scale,SetScale=function(_,factor:
number?)if owner:IsDestroyed()or factor~=factor or factor==scaleOverride()then
return end resize(factor)changed()end,SetTheme=function(_,name:
Name__DARKLUA_TYPE_e)if owner:IsDestroyed()then return end if themeName==name
then return end themeName=if Theme.Palettes[name]then name else'Dark'refresh()
end,GetTheme=function():Name__DARKLUA_TYPE_e return themeName end,SetAccent=
function(_,value:Accent__DARKLUA_TYPE_b?)if owner:IsDestroyed()then return end
local nextAccent=Theme.snapshotAccent(value)if Appearance.sameAccent(
customAccent,nextAccent)then return end customAccent=nextAccent if value then
local hex=(if type(value)=='table'then value.Accent else value):ToHex()local
index=table.find(recent,hex)if index then table.remove(recent,index)end table.
insert(recent,1,hex)if#recent>6 then table.remove(recent)end end refresh()end,
GetAccent=function(_self:Window__DARKLUA_TYPE_cu):Color3 local selected=
customAccent return if type(selected)=='table'then selected.Accent else selected
or palette().AccentFillDefault end,SetAccentTitleBar=function(_self:
Window__DARKLUA_TYPE_cu,enabled:boolean)if not owner:IsDestroyed()and enabled~=
accented()then setAccented(enabled)changed()end end,GetAccentTitleBar=function(
_self:Window__DARKLUA_TYPE_cu)return accented()end,GetResolvedAccent=function(
_self:Window__DARKLUA_TYPE_cu):Color3 return palette().AccentFillDefault end,
SetTitle=function(_self:Window__DARKLUA_TYPE_cu,value:string)if not owner:
IsDestroyed()then primary.Text=value if search then search.layout(full.X)end end
end,SetVisible=function(_self:Window__DARKLUA_TYPE_cu,value:boolean)if owner:
IsDestroyed()then return end if not value then dismissNavigation()gesture=nil UI
.dismiss(ctx)end gui.Enabled=value focus(value)end,IsVisible=function(_self:
Window__DARKLUA_TYPE_cu):boolean return not owner:IsDestroyed()and gui.Enabled~=
false end,SetMinimized=function(_self:Window__DARKLUA_TYPE_cu,value:boolean)if
owner:IsDestroyed()or minimized==value then return end gesture=nil UI.dismiss(
ctx)if value then dismissNavigation()end minimized=value updateGlass()restoreBar
.Visible=value minimize.Name=if value then'Restore'else'Minimize'grip.Visible=
false moveWindow(if value then 0 else 1,if value then motion.Control else motion
.Slide)end,SetSidebarCollapsed=function(_self:Window__DARKLUA_TYPE_cu,value:
boolean)setCollapsed(value)end,SetToggleKey=function(_self:
Window__DARKLUA_TYPE_cu,key:(Enum.KeyCode|Enum.UserInputType)?)toggleKey=key if
key==nil and toggleListener then toggleListener:Destroy()toggleListener=nil
elseif key~=nil and not toggleListener and not owner:IsDestroyed()then local
listener=owner:Fork()toggleListener=listener listener:Give(Input.InputBegan:
Connect(function(event,processed)if processed or event==ctx.capturedInput or
Keybind.identify(event)~=toggleKey then return end if Input:GetFocusedTextBox()
~=nil or ctx.capture~=nil then return end window:SetVisible(not window:
IsVisible())end))end end,GetToggleKey=function(_self:Window__DARKLUA_TYPE_cu)
return toggleKey end,SetNotificationPosition=function(_self:
Window__DARKLUA_TYPE_cu,value:Position__DARKLUA_TYPE_a9)if not owner:
IsDestroyed()then ctx.stack.place(value)end end,GetPlacement=function(_self:
Window__DARKLUA_TYPE_cu):Placement__DARKLUA_TYPE_cr return placement()end,
SetPlacement=function(_self:Window__DARKLUA_TYPE_cu,value:
Placement__DARKLUA_TYPE_cr)if owner:IsDestroyed()then return end for _,number:
any in{value.Width or false,value.Height or false,value.X or 0,value.Y or 0}::{
any}do assert(type(number)=='number'and math.abs(number)<math.huge,
'Invalid window placement')end gesture=nil requested=Vector2.new(value.Width,
value.Height)origin=if value.X and value.Y then Vector2.new(value.X,value.Y)else
nil if(value.Maximized==true)~=maximized then switchMaximized()end layout()end,
Destroy=function(_self:Window__DARKLUA_TYPE_cu)owner:Destroy()end}owner:Give(
menu.Activated:Connect(function()window:SetSidebarCollapsed(not collapsed)end))
owner:Give(minimize.Activated:Connect(function()window:SetMinimized(not
minimized)end))owner:Give(close.Activated:Connect(function()window:Destroy()end)
)owner:Give(gui.Destroying:Connect(function()task.defer(function()owner:Destroy(
)end)end))window:SetToggleKey(options.ToggleKey)gui.Parent=parent toastGui.
Parent=parent setViewport(safe.AbsoluteSize)layout()return window end local
function new(options:Options__DARKLUA_TYPE_ct):Window__DARKLUA_TYPE_cu local
owner=Maid.new()local ok,result=pcall(build,owner,options)if not ok then owner:
Destroy()error(result,2)end return result end return table.freeze({new=new,count
=function():number return windows end})end function __DARKLUA_BUNDLE_MODULES.ai(
):typeof(__modImpl())local v=__DARKLUA_BUNDLE_MODULES.cache.ai if not v then v={
c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ai=v end return v.c end end do
local function __modImpl()local _Maid=__DARKLUA_BUNDLE_MODULES.d()local function
create<T>(owner:Maid__DARKLUA_TYPE_s,factory:()->T,parent:Instance?,configure:(T
)->()):T assert(not owner:IsDestroyed(),'Cannot build on a destroyed Maid')local
object=factory()assert(typeof(object)=='Instance',
'Factory must return a new instance')local instance=object::Instance local ok,
err=pcall(function()configure(object)assert(not owner:IsDestroyed(),
'Owner destroyed during configuration')instance.Parent=parent end)if not ok then
instance:Destroy()error(err,2)end owner:Give(instance)assert(not owner:
IsDestroyed(),'Owner destroyed during parenting')return object end return table.
freeze({new=create})end function __DARKLUA_BUNDLE_MODULES.aj():typeof(__modImpl(
))local v=__DARKLUA_BUNDLE_MODULES.cache.aj if not v then v={c=__modImpl()}
__DARKLUA_BUNDLE_MODULES.cache.aj=v end return v.c end end end local Theme=
__DARKLUA_BUNDLE_MODULES.a()local Config=__DARKLUA_BUNDLE_MODULES.b()local Fonts
=__DARKLUA_BUNDLE_MODULES.c()export type Palette=Palette__DARKLUA_TYPE_c export
type AccentRamp=AccentRamp__DARKLUA_TYPE_a export type ConfigHandle=
Config__DARKLUA_TYPE_m export type ConfigOptions=Options__DARKLUA_TYPE_l export
type StorageAdapter=StorageAdapter__DARKLUA_TYPE_j export type Typeface=
Typeface__DARKLUA_TYPE_n export type FontFile=Face__DARKLUA_TYPE_o export type
FontOptions=Options__DARKLUA_TYPE_q export type FontHost=Host__DARKLUA_TYPE_p
local _Tab=__DARKLUA_BUNDLE_MODULES.ab()export type BadgeKind=
BadgeKind__DARKLUA_TYPE_bU export type BadgeValue=BadgeValue__DARKLUA_TYPE_bV
export type TabOptions=Options__DARKLUA_TYPE_bW export type TabHandle=
Tab__DARKLUA_TYPE_bX export type NavigationGroupOptions=
GroupOptions__DARKLUA_TYPE_bY export type NavigationGroupHandle=
Group__DARKLUA_TYPE_bZ export type NavigationHeaderHandle=
Header__DARKLUA_TYPE_b_ export type NavigationSeparatorHandle=
Separator__DARKLUA_TYPE_b0 local _Section=__DARKLUA_BUNDLE_MODULES.aa()local
ThemePicker=__DARKLUA_BUNDLE_MODULES._()local ColorPicker=
__DARKLUA_BUNDLE_MODULES.Z()export type SettingsCardOptions=
SettingsCardOptions__DARKLUA_TYPE_bG export type SettingsCardHandle=
SettingsCardHandle__DARKLUA_TYPE_bH export type SettingsExpanderOptions=
SettingsExpanderOptions__DARKLUA_TYPE_bQ export type SettingsExpanderHandle=
SettingsExpanderHandle__DARKLUA_TYPE_bS export type ThemePickerOptions=
Options__DARKLUA_TYPE_bD export type ThemePickerHandle=Handle__DARKLUA_TYPE_bE
export type ColorPickerOptions=Options__DARKLUA_TYPE_bz export type
ColorPickerHandle=Handle__DARKLUA_TYPE_bA export type ColorPaletteHandle=
PaletteHandle__DARKLUA_TYPE_bC export type ColorPaletteOptions=
PaletteOptions__DARKLUA_TYPE_bB local _Dropdown=__DARKLUA_BUNDLE_MODULES.t()
local Gallery=__DARKLUA_BUNDLE_MODULES.y()local _ListView=
__DARKLUA_BUNDLE_MODULES.I()local LogView=__DARKLUA_BUNDLE_MODULES.J()local
_TreeView=__DARKLUA_BUNDLE_MODULES.G()local _TabView=__DARKLUA_BUNDLE_MODULES.K(
)local _CommandBar=__DARKLUA_BUNDLE_MODULES.C()local _Actions=
__DARKLUA_BUNDLE_MODULES.k()local _SplitView=__DARKLUA_BUNDLE_MODULES.L()local
_ItemsRepeater=__DARKLUA_BUNDLE_MODULES.M()local _NavigationExtras=
__DARKLUA_BUNDLE_MODULES.D()export type ControlOptions=
ControlOptions__DARKLUA_TYPE_bM export type HintOptions=
HintOptions__DARKLUA_TYPE_bL export type SectionLayout=Layout__DARKLUA_TYPE_bI
export type SectionHandle=Section__DARKLUA_TYPE_bR export type
MultiDropdownOptions=Multi__DARKLUA_TYPE_ah export type SingleDropdownOptions=
Single__DARKLUA_TYPE_ag export type ListViewItem=Item__DARKLUA_TYPE_aU export
type GalleryItem=Item__DARKLUA_TYPE_az export type TreeViewOptions=
Options__DARKLUA_TYPE_aR&ControlOptions export type TreeViewHandle=
Handle__DARKLUA_TYPE_aS export type ListViewOptions=Options__DARKLUA_TYPE_aV&
ControlOptions export type LogViewOptions=Options__DARKLUA_TYPE_aY&
ControlOptions export type LogViewHandle=Handle__DARKLUA_TYPE_aZ export type
LogEntry=Entry__DARKLUA_TYPE_aX export type LogLevel=Level__DARKLUA_TYPE_aW
export type TreeNode=Node__DARKLUA_TYPE_aQ export type TabViewItemOptions=
TabItemOptions__DARKLUA_TYPE_a0 export type CommandItem=Command__DARKLUA_TYPE_aG
export type CommandBarHandle=Handle__DARKLUA_TYPE_aH export type MenuFlyoutItem=
MenuItem__DARKLUA_TYPE_M export type MenuFlyoutOptions=
MenuFlyoutOptions__DARKLUA_TYPE_N export type CommandBarFlyoutOptions=
FlyoutOptions__DARKLUA_TYPE_aJ export type SplitViewOptions=
Options__DARKLUA_TYPE_a5 export type ItemsRepeaterOptions<T=any> =
Options__DARKLUA_TYPE_a7<T>export type SegmentedItem=
SegmentedItem__DARKLUA_TYPE_aL local InfoBar=__DARKLUA_BUNDLE_MODULES.O()export
type InfoBarOptions=Options__DARKLUA_TYPE_bc&ControlOptions export type
InfoBarHandle=Handle__DARKLUA_TYPE_bd local DataGrid=__DARKLUA_BUNDLE_MODULES.o(
)export type DataGridOptions=Options__DARKLUA_TYPE_4&HintOptions export type
DataGridHandle=Handle__DARKLUA_TYPE_5 export type DataGridColumn=
Column__DARKLUA_TYPE_3 export type DataGridRow=Row__DARKLUA_TYPE__ export type
DataSource=Source__DARKLUA_TYPE_1 export type SortDirection=
Direction__DARKLUA_TYPE_2 local Splitter=__DARKLUA_BUNDLE_MODULES.q()export type
SplitterOptions=Options__DARKLUA_TYPE_aa&ControlOptions export type
SplitterHandle=SplitterHandle__DARKLUA_TYPE_bP local TextBlock=
__DARKLUA_BUNDLE_MODULES.v()export type TextBlockOptions=
Options__DARKLUA_TYPE_ao&ControlOptions export type TextBlockHandle=
Handle__DARKLUA_TYPE_ap export type SelectableTextBlockOptions=TextBlockOptions
export type SelectableTextBlockHandle=TextBlockHandle export type
GridSplitterOptions=SplitterOptions export type GridSplitterHandle=
SplitterHandle local Toolbar=__DARKLUA_BUNDLE_MODULES.u()export type
ToolbarOptions=Options__DARKLUA_TYPE_al&ControlOptions export type ToolbarHandle
=Handle__DARKLUA_TYPE_am export type ToolbarItem=Item__DARKLUA_TYPE_ak local
StatusBar=__DARKLUA_BUNDLE_MODULES.ac()export type StatusSegment=
Segment__DARKLUA_TYPE_b8 export type StatusBarOptions=Options__DARKLUA_TYPE_b9
export type StatusBarHandle=Handle__DARKLUA_TYPE_ca local PropertyGrid=
__DARKLUA_BUNDLE_MODULES.p()export type PropertyGridOptions=
Options__DARKLUA_TYPE_8&ControlOptions export type PropertyGridHandle=
Handle__DARKLUA_TYPE_9 export type Property=Property__DARKLUA_TYPE_7 local
ScrollViewer=__DARKLUA_BUNDLE_MODULES.x()export type ScrollViewerOptions=
Options__DARKLUA_TYPE_ax&ControlOptions export type ScrollViewerHandle=
Handle__DARKLUA_TYPE_ay local Gestures=__DARKLUA_BUNDLE_MODULES.w()export type
SwipeAction=SwipeAction__DARKLUA_TYPE_ar export type SwipeControlOptions=
SwipeOptions__DARKLUA_TYPE_as&ControlOptions export type SwipeControlHandle=
SwipeHandle__DARKLUA_TYPE_at export type SemanticZoomOptions=
ZoomOptions__DARKLUA_TYPE_au&ControlOptions export type SemanticZoomHandle=
ZoomHandle__DARKLUA_TYPE_av export type RepeatButtonOptions=
RepeatOptions__DARKLUA_TYPE_aq&ControlOptions export type RepeatButtonHandle={
Destroy:(unknown)->()}export type ScrollAnnotation=Annotation__DARKLUA_TYPE_aw
local Feedback=__DARKLUA_BUNDLE_MODULES.Q()local TeachingTip=
__DARKLUA_BUNDLE_MODULES.ad()export type ProgressBarOptions=
ProgressOptions__DARKLUA_TYPE_bh export type ProgressState=
ProgressState__DARKLUA_TYPE_bg export type TeachingTipOptions=
Options__DARKLUA_TYPE_cd export type ExpanderOptions=
ExpanderOptions__DARKLUA_TYPE_bK local Window=__DARKLUA_BUNDLE_MODULES.ai()
export type WindowOptions=Options__DARKLUA_TYPE_ct export type
AppearanceSettings=AppearanceSettings__DARKLUA_TYPE_cn export type Backdrop=
Backdrop__DARKLUA_TYPE_co export type NotificationPosition=
NotificationPosition__DARKLUA_TYPE_cs export type WindowPlacement=
Placement__DARKLUA_TYPE_cr export type ThemeName=Name__DARKLUA_TYPE_e export
type WindowHandle=Window__DARKLUA_TYPE_cu export type SearchOptions=
SearchOptions__DARKLUA_TYPE_cp export type FlyoutOptions=
FlyoutOptions__DARKLUA_TYPE_cq return table.freeze({CreateWindow=function(_self:
unknown,options:Options__DARKLUA_TYPE_ct):Window__DARKLUA_TYPE_cu return Window.
new(options)end,SetFont=function(_self:unknown,font:Typeface__DARKLUA_TYPE_n?):(
boolean,string?)assert(Window.count()==0,'Set the font before creating a window'
)if font then local ok,problem=Fonts.preload(font)if not ok then return false,
problem end end Theme.setTypeface(if font then font.Family else nil,if font then
font.Scale else nil)return true,nil end,Version='0.1.0',Theme=Theme,Config=
Config,Fonts=Fonts,Maid=__DARKLUA_BUNDLE_MODULES.d(),Creator=
__DARKLUA_BUNDLE_MODULES.aj()})