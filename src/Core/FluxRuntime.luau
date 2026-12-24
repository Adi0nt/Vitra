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
clean local o=math.huge local p,q,r,s,t={},{},{},{},{}local u=
'Flux detected a circular dependency between computeds'local v,w,x,y,z=1,0,o,(-4
),0 local A=setmetatable({},{__mode='k'})local B=table.create(4096,false)local C
,D,E,F,G={},1,0,0,false local H=nil local I,J,K,L=0,0,false,false local M,N,O={}
,{},{}local P,Q,R,S,T=nil,0,nil,-1,0 local U,V,W,X=nil,nil,false,nil local Y,Z,_
=nil,nil,nil local aa,ab={},{0,nil,-1,true,false,-1}local ac,ad,ae,af,ag=0,-1,-1
,nil,false local ah=nil local ai,aj,ak,al=0,0,0,0 local am,an,ao,ap,aq,ar,as=
false,false,false,false,false,false,false local at,au=nil,nil@native local 
function av()return x~=o or D<=E end@native local function aw()if H~=nil and not
G and av()then(H)()end end@native local function ax(ay)if au~=ay then au=ay e.
_internal.setCurrent(ay)end end@native local function ay(az)local aA=az[2]if aA
==nil then local aB=az[4]return aB~=nil and aB>0 end return aA~=o and aA~=(-1)
and az[4]~=nil and az[4]~=false end@native local function az(aA)return ay(
rawget(aA,1))end@native local function aA()return if W then U else(P or U)end
@native local function aB(aC)local aD=aC[2]return if aD==nil then aC[4]==nil
else not aC[if aD==o then 1 else 7]end@native local function aC(aD,aE)return aD
==aE or(type(aD)=='number'and aD~=aD and type(aE)=='number'and aE~=aE)end@native
local function aD(aE)return aE[4]~=false and aE[4]~=nil end local function aE()
ai-=1 if ai==0 then am=false end end local function aF()aj-=1 if aj==0 then an=
false end end local function aG(aH,aI,aJ)for aK=aI,aJ do aH[aK]=nil end end
local function aH()end@native local function aI()if ah~=nil and P==nil and ac==0
and not G then while ah~=nil do local aJ=ah ah=nil for aK=1,#aJ do aJ[aK]()end
end end end e._internal.setHooks(function(aJ)local aK=ar au,V,ar=aJ,nil,true
return aK end,function(aJ)au,V,ar=aJ,nil,W or aJ~=nil end)@native local function 
aJ(aK)if not aK[9]then local aL=aK[2]aK[9],B[aL]=B[aL]or true,aK if aL<x then x,
y=aL,aL+(-1073741824)end if aL>z then z=aL end end end@native local function aK(
aL,aM,aN,aO,aP)if aO>0 then local aQ=aP[5]if aQ==aO then return true elseif aM==
2 and aQ<aO then return false end end for aQ=if aL[2]==o then 6 else 11,(if aM==
2 then aN[1]else aM)-2,2 do if aL[aQ]==aP then return true end end if aM==2 then
for aQ=3,aN[2]do if aN[aQ]==aP then return true end end end return false end
local function aL(aM,...)L,K=true,true local aN=(O[aM]or 0)+1 O[aM]=aN if aN>100
then P,Q,R,X=aM,aM[8],nil,aM error(
'Flux detected a cyclic or unstable computed in stabilize()',0)end end@native
local function aM(aN)if aN[3]~=0 then aN[3]=0 if aN[2]==o then E+=1 C[E]=aN else
aJ(aN)end end end@native local function aN(aO,aP,aQ,...)if aP~=nil then local aR
=aa[aP]if aR~=nil and(not aR[4]or aK(aP,aR[1],aR[2],aR[3],aO))then aR[5]=true
end return false end for aR,aS in aa do if(not aQ or not aS[5])and aS[4]and aK(
aR,aS[1],aS[2],aS[3],aO)then if not aQ then return true end aS[5]=true end end
return false end@native local function aO(aP,aQ,aR)if aP==aR then if P~=nil or
aK(aP,Q,R,S,aQ)then _=aP end elseif ac>0 and aa[aP]~=nil then aN(aQ,aP,true)else
aM(aP)end end@native local function aP(aQ,aR)local aS,aT=P,Y for aU=6,aR+5 do
local aV=aQ[aU]if aV~=aS then if aT==nil then aM(aV)else aO(aV,aQ,aT)end end end
end@native local function aQ(aR)local aS=P if aS and aK(aS,Q,R,S,aR)then if aS[2
]==o then _=aS else aM(aS)end elseif aS==nil and Y~=Z and _~=Y and(X==nil or X==
Y)and aK(Y,Q,R,S,aR)then _=Y end if ac>0 and v~=ae then aN(aR,nil,true)end end
local function aR(aS,aT,aU,aV,aW,aX,aY,...)if aY and ac>0 and aa[aS]~=nil then
return nil end local aZ=if ac==0 then ab else{aT,aU,aV,aW,false,ae}if ac==0 then
aZ[1],aZ[2],aZ[3],aZ[4],aZ[5],aZ[6],ae=aT,aU,aV,aW,false,ae,aX else ae=-1 end aa
[aS],ac,Z=aZ,ac+1,r if aY then Y=r end return aZ end local function aS(aT,aU,...
)local aV=aU[5]ae,aa[aT],ac=aU[6],nil,ac-1 if aU==ab then ab[2],ab[4],ab[5]=nil,
true,false end if ac==0 then Z=nil end return aV end local function aT(aU,aV)aU[
2]=aV if aU[3]<=(-4)then aU[3]=aV+(-1073741824)end end local function aU(aV,aW)
local aX,aY=(xpcall)(aV,i)if not aX then j(`[Flux] {aW} error:\n{aY}`)end end
local aV do local aW,aX={},{}local aY=false@native function aV(aZ,a_,a0)local a1
=a0==nil if not a1 then if aZ==a0 then return false end aT(aZ,a_)local a2=aZ[4]
if not a2 or(a2[2]and a2[2]>(a_))then return true end end local a2,a3,a4=if aY
then{}else aW,if aY then{}else aX,aY local a5=if a1 then{}else nil aY,a2[1],a3[1
]=true,aZ,a_ or aZ[2]local a6=1 while a6>0 do local a7,a8=a2[a6],a3[a6]a2[a6],a6
=nil,a6-1 local a9=a7[4]if a1 then if a5[a7]or not a8 or a8==o or not a9 then
continue end a5[a7]=true else if a7==a0 then aG(a2,1,a6)aY=a4 return false
elseif a7~=aZ then if a7[2]>=a8 then continue end aT(a7,a8)end if not a9 then
continue end end local ba=not a9[2]for bb=3,if ba then a9[1]else 3 do local bc=
if ba then a9[bb]else a9 local bd=bc[2]if a1 then if bd~=o then if bd<=a8 then
aT(bc,a8+1)a5[bc]=nil end a6+=1 a2[a6],a3[a6]=bc,bc[2]end elseif bd<=a8 then a6
+=1 a2[a6],a3[a6]=bc,a8+1 end end end aY=a4 return true end end local aW=0 local
aX local aY local aZ do local a_={}local a0,a1=1,0 local function a2(a3,a4)local
a5,a6,a7,a8,a9,ba,bb,bc=P,X,Y,U,W,au,ar,V P,X,Y,U,W,ar,V=nil,nil,Z,nil,false,
false,nil ax(nil)if a3 then aU(a3,a4)else while a0<=a1 do local bd=a_[a0]a_[a0],
a0=nil,a0+1 local be=bd.hooks if be then be[4]=false if be[5]then bd.hooks=nil
end local bf=ay(bd)if bf~=be[3]then be[3]=bf local bg=be[if bf then 1 else 2]if
bg then aU(bg,if bf then'onObserved'else'onUnobserved')end end end end a0,a1=1,0
end ax(ba)P,X,Y,U,W,ar,V=a5,a6,a7,a8,a9,bb,bc end aX=a2 function aY(...)if aW==1
and a1>=a0 then a2(nil,nil)end aW-=1 end function aZ(a3,...)local a4=a3.hooks if
not a4 or(not a4[1]and not a4[2])then return elseif not a4[4]then a4[4],a1=true,
a1+1 a_[a1]=a3 end if aW==0 then aW=1 aY()end end end@native local function a_(
a0,a1,a2,a3)local a4=a0[2]==o for a5=if a4 then 6 else 11,a0[if a4 then 4 else 8
]-2,2 do if a0[a5]==a1 and a0[a5+1]==a2 then a0[a5+1]=a3 return end end end
local a0={}local a1 local a2@native local function a3(a4,a5)local a6=a4[2]if not
a6 then local a7=a4[4]if a7==nil then return 0 end local a8=a7+1 a4[4],a4[a8+5]=
a8,a5 if am and a8==1 then aZ(a4)end return a8 elseif a4==a5 then return-1 end
local a7=a4[4]local a8 if a7==nil then return 0 elseif not a7 then a8=3 if not
a1(a4,a5)then return-1 end a6=a4[2]elseif a7==s then return-1 elseif a7[2]then
a4[4],a8={4,false,a7,a5,nil,nil,nil,nil},4 else a8=a7[1]+1 a7[1],a7[a8]=a8,a5
end if a6>=a5[2]then local a9=a5[4]if a9 and a9~=s then if not aV(a5,a6+1,a4)
then if not a7 then a4[4]=false a2(a4)elseif a7[2]then a4[4]=a7 else a7[a8],a7[1
]=nil,a8-1 end if a5[4]then aV(a5)end return-1 end else a5[2]=a6+1 end end
return a8 end@native local function a4(a5,a6,a7)if not a5[2]then local a8=a5[4]
if a8==nil then return end local a9=a8+5 if a7~=a8 then local ba=a5[a9]a5[a7+5]=
ba a_(ba,a5,a8,a7)end a5[a9],a5[4]=nil,a8-1 if am and a8==1 then aZ(a5)end
return end local a8=a5[4]if a8==a6 then a5[4]=false a2(a5)return elseif not a8
or a8[2]then return end local a9=a8[1]if a7~=a9 then local ba=a8[a9]a8[a7]=ba
a_(ba,a5,a9,a7)end a8[a9]=nil if a9==3 then a5[4]=false a2(a5)else a8[1]=a9-1
end end do local a5,a6,a7={},{},{}local a8=false local function a9()if am then
aW+=1 return true end return false end@native local function ba(bb,bc,bd)local
be=bb[3]if be==v then bb[3]=bb[2]+(-1073741824)elseif be~=(-2)and be~=(-3)then
local bf=be==0 or be==(-1)if not bf then for bg=11,bc,2 do local bh=bb[bg]local
bi=if bh[2]then bh[6]else bh[3]if bi==nil or bi>be then bf=true break end end
end if bf then bb[3],v=0,v+1 aJ(bb)aw()end end if bd then aZ(bb)aY()end end
local function bb(bc,bd,be,bf,bg,bh,bi,bj)be[bh]=bi for bk=bh,1,-1 do local bl=
bd[bk]bd[bk]=nil for bm=be[bk]-2,11,-2 do a4(bl[bm],bl,bl[bm+1])bl[bm+1]=0 end
bl[4]=false if bf[bk]then aY()end end a8=bg if bj and bc[2]~=o and bc[4]then aV(
bc)end return false end local function bc(bd,be,bf,bg,bh)for bi=bf,11,-2 do a4(
bd[bi],bd,bd[bi+1])bd[bi+1]=0 end bd[4]=false if bg then aY()end if bh and be[2]
~=o and be[4]then aV(be)end return false end@native local function bd(be,bf)
local bg,bh=a9(),a8 local bi,bj,bk=if bh then{}else a5,if bh then{}else a6,if bh
then{}else a7 be[4],a8,bi[1],bj[1],bk[1]=if bg then bf else s,true,be,11,bg
local bl=1 while bl>0 do local bm,bn,bo=bi[bl],bj[bl],false local bp=bm[8]-2
while bn<=bp do local bq=bm[bn]if not bq[2]then local br=bq[4]if br then local
bs=br+1 bq[4],bq[bs+5],bm[bn+1]=bs,bm,bs if bk[bl]and bs==1 then aZ(bq)end else
bm[bn+1]=0 end bn+=2 elseif bq[4]==false then local br=a9()bq[4],bj[bl],bl=if br
then bm else s,bn,bl+1 bi[bl],bj[bl],bk[bl],bo=bq,11,br,true break else local br
=a3(bq,bm)if br<0 then return bb(bf,bi,bj,bk,bh,bl,bn,false)end bm[bn+1],bn=br,
bn+2 end end if not bo then local bq=bk[bl]bm[4]=if bl>1 then bi[bl-1]else bf if
not bq and bm[3]==v then bm[3]=bm[2]+(-1073741824)else ba(bm,bp,bq)end bi[bl],bl
=nil,bl-1 if bl>0 then local br,bs,bt=bi[bl],bj[bl],bm[2]br[bs+1],bj[bl]=3,bs+2
if bt>=br[2]then if br[4]==s then br[2]=bt+1 elseif not aV(br,bt+1,bm)then
return bb(bf,bi,bj,bk,bh,bl,bs+2,true)end end end end end a8=bh return true end
@native function a1(be,bf,bg)local bh=bg or 0 if bh>=64 then return bd(be,bf)end
local bi=am if bi then aW+=1 end be[4]=if bi then bf else s local bj=be[8]-2 for
bk=11,bj,2 do local bl=be[bk]if not bl[2]then local bm=bl[4]if bm then local bn=
bm+1 bl[4],bl[bn+5],be[bk+1]=bn,be,bn if bi and bn==1 then aZ(bl)end else be[bk+
1]=0 end elseif bl[4]==false then if not a1(bl,be,bh+1)then return bc(be,bf,bk-2
,bi,false)end be[bk+1]=3 local bm=bl[2]if bm>=be[2]then if be[4]==s then be[2]=
bm+1 elseif not aV(be,bm+1,bl)then return bc(be,bf,bk,bi,true)end end else local
bm=a3(bl,be)if bm<0 then return bc(be,bf,bk-2,bi,false)end be[bk+1]=bm end end
be[4]=bf if not bi and be[3]==v then be[3]=be[2]+(-1073741824)else ba(be,bj,bi)
end return true end@native local function be(bf)local bg,bh=a9(),a8 local bi,bj,
bk=if bh then{}else a5,if bh then{}else a6,if bh then{}else a7 a8,bi[1],bj[1],bk
[1]=true,bf,bf[8]-2,bg local bl=1 while bl>0 do local bm,bn,bo,bp=bi[bl],bj[bl],
bk[bl],false while bn>=11 do local bq,br=bm[bn],bm[bn+1]local bs=bq[4]if bs==br
and not bo then bq[br+5],bq[4],bn=nil,br-1,bn-2 elseif bs==bm then local bt=a9()
bq[4],bj[bl],bl=false,bn-2,bl+1 bi[bl],bj[bl],bk[bl],bp=bq,bq[8]-2,bt,true break
else a4(bq,bm,br)bn-=2 end end if not bp then local bq=bm[3]if bq<=y or(bq>0 and
x==o)then bm[3]=v elseif bq<=(-4)then v+=1 bm[3]=v-1 elseif bq==(-1)then bm[3]=0
elseif bq==(-3)then bm[3]=(-2)end if bo then aZ(bm)aY()end bi[bl],bl=nil,bl-1
end end a8=bh end@native function a2(bf,bg)local bh=bg or 0 if bh>=64 then be(bf
)return end local bi=am if bi then aW+=1 end for bj=bf[8]-2,11,-2 do local bk,bl
=bf[bj],bf[bj+1]local bm=bk[4]if bm==bl and not bi then bk[bl+5],bk[4]=nil,bl-1
elseif bm==bf then bk[4]=false a2(bk,bh+1)else a4(bk,bf,bl)end end local bj=bf[3
]if bj<=y or(bj>0 and x==o)then bf[3]=v elseif bj<=(-4)then v+=1 bf[3]=v-1
elseif bj==(-1)then bf[3]=0 elseif bj==(-3)then bf[3]=(-2)end if bi then aZ(bf)
aY()end end end local a5 do local a6={}local a7=false@native local function a8(
a9,ba,bb)a4(a9,ba,bb)if a9[10]==false then a9[10]=nil end end@native function a5
(a9,ba,bb,bc,bd,be)local bf=am and be if bf then aW+=1 end local bg=false if not
bd then if bc>bb then if be then for bh=bb,bc-2,2 do local bi=a3(a9[bh],a9)if bi
<0 then aG(a9,bh,bc-1)bc,Q,R,bg=bh,bh,nil,true break end a9[bh+1]=bi end end
else for bh=bb-2,bc,-2 do if be then a8(a9[bh],a9,a9[bh+1])end a9[bh],a9[bh+1]=
nil,nil end end a9[ba]=bc elseif not be then local bh=bc for bi=3,bd[2]do a9[bh]
,a9[bh+1],bd[bi],bh=bd[bi],0,nil,bh+2 end a0,a9[ba]=bd,bh aG(a9,bh,bb-1)else
local bh,bi=bd[2],bb-bc if bi==2 and bh==3 then local bj,bk,bl=a9[bc],a9[bc+1],
bd[3]bd[3],a0=nil,bd local bm=a3(bl,a9)if bm<0 then Q,R,bg=bb,nil,true else a9[
bc],a9[bc+1]=bl,bm a8(bj,a9,bk)end else local bj,bk=if a7 then{}else a6,a7 a7=
true table.move(a9,bc,bb-1,1,bj)local bl,bm=bc,1 for bn=3,bh do local bo=bd[bn]
bd[bn]=nil local bp,bq=0,bm+2 if bq<=bi and bj[bq]==bo then bp,bj[bq],bm=bj[bq+1
],false,bq else for br=1,bi,2 do if bj[br]==bo then bp,bj[br],bm=bj[br+1],false,
br break end end if bp==0 then local br=a3(bo,a9)if br<0 then aG(bd,bn+1,bh)Q,R,
bg=bl,nil,true break end bp,bm=br,if bm==1 then-1 else bm end end a9[bl],a9[bl+1
],bl=bo,bp,bl+2 end a0,a9[ba]=bd,bl aG(a9,bl,bb-1)for bn=bi-1,1,-2 do local bo=
bj[bn]if bo then bj[bn]=false a8(bo,a9,bj[bn+1])end end a7=bk end end if bf then
aY()end if bg then error(u,0)end end end@native local function a6(a7,a8)local a9
=a7[2]==o for ba=if a9 then 6 else 11,a7[if a9 then 4 else 8]-2,2 do if a7[ba]==
a8 then a7[ba]=t return end end end local a7 do local a8=0 local function a9(ba,
bb,bc,bd)for be=bb,#ba do a8=be local bf=ba[be]if type(bf)=='function'then(bf)(
bc,bd)else n(bf)end end end function a7(ba,bb,bc,bd)local be,bf,bg,bh=P,U,W,a8 P
,V,U,W=nil,nil,nil,false local bi=1 while true do local bj,bk=(xpcall)(a9,i,ba,
bi,bb,bc)if bj then break end j(`[Flux] {bd} error:\n{bk}`)bi=a8+1 end P,U,W,a8,
V=be,bf,bg,bh,nil end end local a8 local a9 local ba local bb do@native local 
function bc(bd,be,bf)for bg=bf-2,be,-2 do a4(bd[bg],bd,bd[bg+1])bd[bg],bd[bg+1]=
nil,nil end end@native function a9(bd,be,bf)V=nil if not am and not an and w==0
then local bg=al>0 local bh=bd[1]while bh>=2 do local bi=bd[bh]if not bi[4]then
if bi[7]then if not bi[10]then if bg and bi.equals then al-=1 aq=al>0 end for bj
=11,bi[8]-1 do bi[bj]=nil end bi[7],bi[8],bi[3],bi[1],bi[4]=nil,1073741824,(-4),
nil,nil else a8(bi)end end elseif bi[2]==o and bi[1]and not bi[5]then local bj=
bi[4]bi[1],bi[3],bi[4]=nil,o,1073741824 if bj==6+2 then local bk,bl=bi[6],bi[6+1
]local bm=bk[4]if bm==bi and bd[bh-1]==bk and not bk[10]and bk[7]then if bg and
bk.equals then al-=1 aq=al>0 end local bn=bk[8]for bo=bn-2,11,-2 do local bp,bq=
bk[bo],bk[bo+1]if bp[4]==bq then bp[bq+5],bp[4]=nil,bq-1 else a4(bp,bk,bq)end bk
[bo],bk[bo+1]=nil,nil end bk[7],bk[8],bk[3],bk[1],bk[4],bh=nil,1073741824,(-4),
nil,nil,bh-1 elseif bm==bl then bk[bl+5],bk[4]=nil,bl-1 else a4(bk,bi,bl)end bi[
6],bi[6+1]=nil,nil elseif bj>6 then bc(bi,6,bj)end else a8(bi)end if am or an or
w>0 then for bj=bh-1,2,-1 do a8(bd[bj])end break end bh-=1 end else for bg=bd[1]
,2,-1 do a8(bd[bg])end end if ao and bd.fns then a7(bd.fns,be,bf,'cleanup')end
end@native function ba(bd,be,bf,bg)local bh=bd[be]bd[be]=false a9(bh,bf,bg)end
local function bd(be,bf)if be then aF()a7(be,bf,true,'onDestroy')end end local 
function be(bf)if am and bf.hooks then local bg=bf.hooks if bg[4]then bg[5]=true
else bf.hooks=nil end aE()end end@native function a8(bf)local bg=bf[2]local bh,
bi,bj=nil,nil,nil if bg==nil then local bk=bf[4]if bk==nil then return end local
bl,bm=bf.hooks,bf.owned bi,bh=bf.destroys,bf[1]if bl then aE()if bl[3]then bj,bl
[1],bl[2],bl[3]=bl[2],nil,nil,false end end if bf.equals then ak-=1 ap=ak>0 end
for bn=6,bk+5 do a6(bf[bn],bf)end table.clear(bf)if bm then a9(bm,bh,true)end if
bj then aX(bj,'onUnobserved')end bd(bi,bh)return elseif bg==(-1)then if bf[7]==
false then return end bf[7]=false if bf[10]then ba(bf,10,nil,true)end if F>4096
and D>E and U==nil and P==nil and not G then C,F={},0 end else local bk=bg==o
local bl,bm,bn=if bk then 1 else 7,if bk then 5 else 10,if bk then 4 else 8 if
bf[bl]==nil then return end local bo=am if bo then aW+=1 end if not bk then bh=
bf[1]if al>0 and bf.equals then al-=1 aq=al>0 or w>0 end if w>0 then bb(bf)end
end local bp,bq=if bk then true else bf[4],bf[bn]bf[bl],bf[3],bf[bn]=nil,if bk
then o else(-4),1073741824 if bf[bm]then ba(bf,bm,bh,true)end if bk then bc(bf,6
,bq)else if bp then local br=not bp[2]for bs=3,if br then bp[1]else 3 do a6(if
br then bp[bs]else bp,bf)end bf[4]=false bc(bf,11,bq)if bo then aZ(bf)end else
aG(bf,11,bq-1)end bf[1],bf[4]=nil,nil end if bo then aY()end end be(bf)if an and
bf.destroys then bi,bf.destroys=bf.destroys,nil bd(bi,bh)end end end@native
local function bc(bd,...)local be=bd[2]if be==nil then local bf=bd.owned if bf
then bd.owned=nil a9(bf,nil,true)end return end local bf=if be==o then 5 else 10
if bd[bf]then ba(bd,bf,nil,true)end end@native local function bd(be,bf)local bg,
bh,bi,bj=P,X,Y,not be[2]for bk=3,if bj then be[1]else 3 do local bl=if bj then
be[bk]else be if bl~=bg and bl~=bh then if bi==nil then aM(bl)else aO(bl,bf,bi)
end end end end@native local function be(bf,bg,bh,bi)if bi then if ac>0 and v~=
ae then aN(bf,nil,true)end elseif P or Y~=Z or(ac>0 and v~=ae)then aQ(bf)end if
bg and not bh then bd(bg,bf)aw()end end@native local function bf(bg,bh)v+=1 bg[6
]=v be(bg,bg[4],false,bh==true)end function bb(bg)local bh=A[bg]if bh==nil then
return false end A[bg],w=nil,w-1 if w==0 then aq=al>0 end return bh==bg[6]end
@native local function bg(bh,bi,bj,bk,bl)bh[1],bh[6]=bi,v if w>0 then bb(bh)end
be(bh,bj,bk,bl)end local function bh(bi,bj,bk,bl,bm)local bn,bo=if bk then bk[1]
else bj,bi[2]==o if not bi[if bo then 1 else 7]then bc(bi)return end local bp=if
bo then 4 else 8 local bq=bi[bp]if bk or bn~=bq then local br,bs=Q,R local bt,bu
=pcall(a5,bi,bp,bq,bn,bk,bo or bi[4]~=false)Q,R=br,bs if not bt then j(`[Flux] error reconciling failed node dependencies:\n{
bu}`)end end if bo then return end bi.err,bi[3]=bl,if bi[4]then(-3)else(-2)if at
==bi then at=nil end bf(bi,bm)if not A[bi]then w,aq=w+1,true end A[bi]=bi[6]end
@native local function bi(bj,bk,bl,bm)local bn=aq and at==bj if bn then at=nil
end if not bj[7]then bj[1]=nil bc(bj)return false end a5(bj,8,bl,if bm then bm[1
]else bk,bm,bj[4]~=false)if not bj[7]then return false elseif bn then at=bj end
return true end local function bj(bk,bl,bm,bn,bo,bp,...)local bq=at==bk if bq
then at=nil end if(not aC(bl,bm)or bq)and(bm==bm or bl~=q)then bg(bk,bl,bn,bo,bp
)elseif w>0 and bb(bk)then bf(bk,bp)bk[3]=v end end@native local function bk(bl)
local bm=af local bn=bm==bl af=nil local bo,bp=bl[3]==(-1),0 if bo and bl[10]==
nil then bl[10]=false end while true do bl[3]=v if bl[10]then ba(bl,10,bl[1],
false)if not bl[7]then break end end local bq,br,bs,bt,bu=P,Q,R,S,X local bv,bw=
ar,Y local bx,by,bz=nil,nil,false if bv then bx,by,bz=au,U,W W,ar=false,false if
bx~=nil then ax(nil)end end local bA=if bw~=Z and _~=bw and(bu==nil or bu==bw)
then aR(bw,br,bs,bt,true,ad,true)else nil X,S,P,Q,R,V=bl,-1,bl,11,nil,nil local
bB=bl[7](bl[1])local bC,bD=Q,R P,Q,R,S,V,Y=bq,br,bs,bt,nil,bw if bv then if bx~=
nil or au~=nil then ax(bx)end U,W,ar=by,bz,bz or bx~=nil elseif ar then ax(nil)W
,ar=false,false end if bA~=nil and aS(bw,bA)then _=bw end local bE,bF=bl[4],bl[8
]if bC~=bF then if not bE and bC>bF then bl[8]=bC else if not aq and bl[7]then
a5(bl,8,bF,if bD then bD[1]else bC,bD,bE~=false)if not bl[7]then X=bu break end
elseif not bi(bl,bC,bF,bD)then X=bu break end bE=bl[4]end end X=bu local bG,bH=
bl[3]==0,bl[1]bl[3]=if bE and bl[2]<=x then bl[2]+(-1073741824)else v if aq then
bj(bl,bB,bH,bE,bo,bn)elseif bB~=bH and(type(bB)~='number'or bB==bB or type(bH)~=
'number'or bH==bH)then bl[1]=bB bl[6]=v if(bE and not bo)or P or Y~=Z or ac>0
then be(bl,bE,bo,bn)end end if not bG then break end bo,bp=false,bp+1 if bp>100
then P,Q,R,X=bl,bl[8],nil,bl error('Flux detected a cyclic or unstable computed'
,0)end end af=bm end local bl,bm={},{}local bn=false local bo do@native local 
function bp(bq)local br,bs=bq[3],aD(bq)return if(bs and br==(-1))or(not bs and
br<=0)then 0 else 11 end@native function bo(bq)local br,bs=P,bn local bt,bu=if
bs then{}else bl,if bs then{}else bm P,bn,bt[1],bu[1]=nil,true,bq,bp(bq)local bv
=1 while bv>0 do local bw=bt[bv]local bx,by,bz=bu[bv],false,false local bA=aD(bw
)if bx<0 then bx=-bx local bB=bw[bx]if not bB then bt[bv],bv=nil,bv-1 continue
end bx=if bB[6]==nil or bB[6]>bw[3]then 0 else bx+2 end if bw[7]and bx>0 then
local bB,bC=bw[3],bw[8]-2 while bx<=bC do local bD=bw[bx]if not bD then break
end local bE,bF=bD[3],bD[2]local bG=bF~=nil and bE>y and bE~=v if bA then bx+=2
if bG and bF>=x and(bE~=(-3)or bF>x)then bu[bv],bv=bx,bv+1 bt[bv],bu[bv],bz=bD,
if bE==(-1)then 0 else 11,true break end else if bE==(-2)or(bG and(bE~=(-3)or(bD
[4]and bF>x)))then local bH=aD(bD)if(bH and(bE==(-1)or bE>=(-2)or bF>x))or(not
bH and bD[7])then bu[bv],bv=if bE==(-2)then 0 else-bx,bv+1 bt[bv],bu[bv],bz=bD,
bp(bD),true break elseif bH and bE~=(-3)then bD[3]=bF+(-1073741824)elseif bE==(-
2)then by=true break end end local bH=if bF then bD[6]else bE if bH==nil or bH>
bB then by=true break end bx+=2 end end end if not bz then bt[bv],bv=nil,bv-1 if
bv==0 then P=br end if bw[7]then local bB=bw[3]if bx==0 or(bA and bB<=0 and bB>=
(-2))or(not bA and by)then bk(bw)elseif bB~=(-3)then bw[3]=if bA and bw[2]<=x
then bw[2]+(-1073741824)else v end end end end bn,P=bs,br end end@native local 
function bp(bq,br,bs,bt,bu)local bv,bw,bx,by,bz,bA,bB=P,Q,R,S,X,Y,ae local bC=bA
~=Z and ac>0 and aa[bA]~=nil local bD,bE,bF,bG,bH,bI,bJ=af,ag,ar,au,U,W,bn local
bK,bL=pcall(bq,br)if bK then return end if not bJ and bn then bn=false table.
clear(bl)end local bM,bN,bO=X,Q,R P,Q,R,S,X,Y,V=bv,bw,bx,by,bz,bA,nil local bP=
if not bC and bA~=nil and bA~=r then aa[bA]else nil if bP~=nil then local bQ=aS(
bA,bP)ae=bB if bQ then _=bA end end ax(if bF then bG else nil)U,W,ar,af,ag=if bF
then bH else U,if bF then bI else false,bF,nil,false if bM~=bz and bM then bh(bM
,bN,bO,bL,bD==bM)end local bQ=bM and bM[3]if bs and bs<64 and bM~=br and(bQ==(-2
)or bQ==(-3))and br[7]then local bR=bQ==(-2)if bR then bM[3]=(-3)end af,ag=bD,bE
bK,bL=pcall(bp,bq,br,bs+1,bt,bu)if bR and bM[3]==(-3)then bM[3]=(-2)end if bK
then return end end af,ag=if bs~=nil then bt else bD,if bs~=nil then bu==true
else bE aI()error(bL,0)end@native local function bq(br,bs)local bt,bu,bv,bw=br[3
],ag,af,br[4]ag=bs==true and(bu or(P~=nil and(P[2]==o or P[4]~=false)))af=if bs
then br else nil local bx=nil if bt==(-3)and br[7]then if bw and not G and P==
nil and X==nil then br[3],bx=0,bo else if bw and br[2]>x then bp(bo,br,1,bv,bu)
end if br[3]==(-3)then af,ag=bv,bu aI()error(br.err,0)end end elseif(bt==0 and
not bw)or(bw and bt==(-1))then bx=bk elseif bt==0 or(bw and(bt>=(-2)or br[2]>x))
or(not bw and br[7])then bx=bo elseif bw then br[3]=br[2]+(-1073741824)end if bx
then bp(bx,br,1,bv,bu)end af,ag=bv,bu aI()end local function br(bs,bt)local bu=
bs[1]if bu~=nil then local bv,bw=(debug.info)(bu,'sl')j(`[Flux] an effect ({bv}:{
bw}) {bt} in one flush and was disposed: does it write what it reads?`)a8(bs)end
end@native local function bs(bt,...)local bu=(M[bt]or 1)+1 if bu>100 then br(bt,
`ran {100} times`)else M[bt],K=bu,true aM(bt)aw()end end@native local function 
bt(bu,bv,bw,bx,by,bz,bA,bB,bC,bD,bE)P,Q,R,S,X,U,W,V=bu,bv,bw,bx,by,bz,bA,bB af,
ag,ar=bC,bD,bA or bE~=nil end@native local function bu(bv,bw)if not bw then for
bx=6,bv[4]-2,2 do local by=bv[bx]if not by then break end local bz,bA=by[2],by[3
]if bz and bA>y and bA~=v and(bA~=(-3)or bz>x)and(by[4]or by[7])then bo(by)if
not bv[1]then return true,nil end end end if bv[3]~=0 or not bv[1]then return
true,nil end end local bx,by,bz,bA,bB,bC=P,Q,R,S,X,au local bD,bE,bF,bG,bH=af,ag
,U,W,V local bI,bJ,bK=Y,_,ad W=false if bw then U=nil else af,ag=nil,false if bv
[5]then ba(bv,5,nil,false)if not bv[1]then af,ag,W,ar=bD,bE,bG,bG or bC~=nil
return true,nil end end end local bL=if not bw and bI~=Z then aR(bI,by,bz,bA,bB
==nil or bB==bI,bK,false)else nil bv[3],X=o,bv if not bw then ax(if as then bv.
ctx else nil)ad=if x==o and not aq then v else-1 end ar,Y,_,P,Q,R,S,V=au~=nil,if
bw then Z else bv,nil,bv,6,nil,-1,nil local bM,bN=pcall(bv[1])local bO,bP,bQ=Q,R
,_==bv ax(bC)ad,Y=bK,bI if bL~=nil and aS(bI,bL)then bs(bI)end if not bM then _=
bJ if not bw then af,ag=bD,bE error(bN,0)end bt(bx,by,bz,bA,bB,bF,bG,bH,bD,bE,bC
)if bP then aG(bP,3,bP[2])a0=bP end bv[1]=nil if bv[5]then ba(bv,5,nil,true)end
return false,bN end if bQ or _==nil or bw then _=bJ end if bw then bt(bx,by,bz,
bA,bB,bF,bG,bH,bD,bE,bC)if not bv[1]or(bO==6 and bP==nil and bv[5]==false)then
bv[1]=nil return true,nil elseif bO==6 and bP==nil then return true,bv end
elseif bQ and bv[1]then bs(bv)end local bR=bv[4]if bv[1]and(bw or bO~=bR)then if
not bw then Q,R=bR,nil end a5(bv,4,bR,if bP then bP[1]else bO,bP,true)end if bw
then if bQ and bv[1]then aM(bv)aw()end else bt(bx,by,bz,bA,bB,bF,bG,nil,bD,bE,bC
)if not bv[1]then bc(bv)end end aI()return true,if bw then bv else nil end
@native local function bv(bw)bu(bw,false)end@native local function bw(bx)local
by={bx,o,o,6,false,nil,nil}if au~=nil then by.ctx,as=au,true end return bu(by,
true)end local bx do@native local function by(bz,bA,bB,...)if bB then ba(bz,10,
bz[1],false)return bz[7]~=nil end local bC=not bA[2]for bD=3,if bC then bA[1]
else 3 do local bE=if bC then bA[bD]else bA local bF=bE[3]if(bF~=0 and bF~=(-1))
or bE[2]==o then return true end end bz[3]=(-1)return false end@native local 
function bz(bA,bB,bC)if bC then return by(bA,bB,bC)end local bD=bB[2]if bD then
local bE=bB[3]if(bE==0 or bE==(-1))and bD~=o then bA[3]=(-1)return false end
return true end return by(bA,bB,nil)end@native local function bA(bB,bC,bD)local
bE=R Q,R=bD,nil if not aq and bB[7]then a5(bB,8,bD,if bE then bE[1]else bC,bE,bB
[4]~=false)if not bB[7]then P=nil return false end elseif not bi(bB,bC,bD,bE)
then P=nil return false end if bB[3]~=0 then bB[3]=if bB[4]~=false then bB[2]+(-
1073741824)else v end return true end@native local function bB(bC)local bD,bE=B,
C local bF,bG=E,z for bH=3,bC[1]do local bI=bC[bH]if bI[3]~=0 then bI[3]=0 local
bJ=bI[2]if bJ~=o then if not bI[9]then bI[9],bD[bJ]=bD[bJ]or true,bI if bJ>bG
then bG=bJ end end else bF+=1 bE[bF]=bI end end end E,z=bF,bG end@native
function bx()local bC,bD,bE=B,C,ac>0 R,V=nil,nil local bF=x while bF<=z do local
bG=bC[bF]if not bG then local bH=z repeat bF+=1 until bF>bH or bC[bF]x=bF if bF>
bH then break end bG=bC[bF]end local bH=bF+(-1073741824)y=bH repeat local bI=bG[
9]if bI==true then bC[bF],x=false,bF+1 else bC[bF]=bI end bG[9]=false if bG[3]==
0 then if bG[2]~=bF then aJ(bG)else local bJ=bG[4]if bJ and bG[10]~=false and
not bz(bG,bJ,bG[10])then bJ=nil end if bJ then while true do bG[3]=bH S=-1 P,Q=
bG,11 local bK=bG[1]local bL=bG[7](bK)local bM,bN=Q,bG[8]if bM~=bN and not bA(bG
,bM,bN)then break end if bL~=bK and(type(bL)~='number'or bL==bL or type(bK)~=
'number'or bK==bK)then if aq then if bL==q then bj(bG,bL,bK,bG[4],false,false)
break elseif w>0 then bb(bG)end end bG[1]=bL bG[6]=v if bE and v~=ae then aN(bG,
nil,true)end local bO=bG[4]if bO then local bP=bO[2]if bP then if bO[3]~=0 then
if bP==o then if bE and aa[bO]~=nil then aN(bG,bO,true)else bO[3]=0 local bQ=E+1
E,bD[bQ]=bQ,bO end elseif bP<=x and bO[10]==false then bF=bP local bQ=bC[bP]if
bQ then bI=bQ else bI=true x=bP+1 end bH=bP+(-1073741824)y=bH bG=bO continue
else bO[3]=0 if not bO[9]then bO[9]=bC[bP]or true bC[bP]=bO if bP>z then z=bP
end end end end elseif bE then bd(bO,bG)else bB(bO)end end elseif aq then bj(bG,
bL,bK,bG[4],false,false)end break end end end end local bJ=x if bJ==bF then bG=
bC[bF]if bG~=bI then aL(bG)end else if bJ<bF and bC[bJ]then aL(bC[bJ])end bF=bJ
break end until false end P,x,y,z=nil,o,(-4),0 end end local by do local 
function bz(bA,...)for bB=math.max(D,J+1),bA do local bC=C[bB]if bC[3]==0 and bC
[1]then local bD=(N[bC]or 0)+1 if bD>100 then br(bC,'kept re-running')else N[bC]
=bD end end end J,K=bA,true end@native local function bA(bB,bC,bD)if bC==bD+2
and not am and bB[1]then local bE=bB[bD]if not bE[2]then local bF=bE[4]if bF~=
nil then local bG=bF+1 bE[4],bE[bG+5],bB[bD+1]=bG,bB,bG else bB[bD+1]=0 end bB[4
]=bC return elseif bE[4]==false then if a1(bE,bB)then bB[bD+1],bB[4]=3,bC return
end else local bF=a3(bE,bB)if bF>=0 then bB[bD+1],bB[4]=bF,bC return end end P,Y
,X,Q,R=nil,Z,bB,bD,nil a5(bB,4,bD,bC,nil,true)return end local bE=R P,Y,X,Q,R=
nil,Z,bB,bD,nil if bB[1]then a5(bB,4,bD,if bE then bE[1]else bC,bE,true)end X=
nil if not bB[1]then bc(bB)end end@native local function bB()while true do if x
~=o then bx()end local bC,bD=D,E if bC>bD then break end I+=1 if I>32 then bz(bD
)end R,V,ad=nil,nil,if not aq then v else-1 local bE=C for bF=bC,bD do local bG=
bE[bF]D=bF+1 if bG[3]~=0 or not bG[1]then continue end if bG[5]then Y=Z ba(bG,5,
nil,false)if not bG[1]then if x~=o then break end continue end end local bH=bG[1
]bG[3],S,Y,P,Q=o,-1,bG,bG,6 if as and bG.ctx~=au then local bI=au ax(bG.ctx)ar=
bG.ctx~=nil bH()ax(bI)ar=bI~=nil else bH()end local bI,bJ=Q,bG[4]if _==bG then _
=nil if bG[1]then bs(bG)end end if bI~=bJ then bA(bG,bI,bJ)end if x~=o then
break end end P,Y=nil,Z if D>E then if E>16384 then C,F={},0 elseif D==2 and E==
1 then bE[1]=nil else F=math.max(F,E)table.clear(bE)end D,E,J=1,0,0 if x==o then
break end end end end local bC=nil local function bD(bE)bC=bE return i(bE)end
local function bE(bF)repeat if bn then bn=false table.clear(bl)end local bG,bH,
bI=P or X,bC,Q P,X,bC,V,ar,Y=nil,nil,nil,nil,false,Z ax(nil)if bG then bh(bG,bI,
R,bH)R=nil local bJ=bG[2]if(bJ==o and bG[1])or(bJ and bJ~=(-1)and bG[7]and not
bG[4])then j(`[Flux] suppressed effect error:\n{bF}`)end end local bJ bJ,bF=(
xpcall)(bB,bD)until bJ bC=nil end local function bF()table.clear(M)table.clear(N
)K=false if L then table.clear(O)L=false end end local function bG()local bH,bI,
bJ,bK,bL,bM=au,P,Q,R,S,X local bN,bO,bP,bQ,bR,bS=af,ag,Y,_,ad,W local bT=if bP~=
Z then aR(bP,bJ,bK,bL,bM==nil or bM==bP,bR,false)else nil P,X,W,V,af,ag,ad,Y,_,
ar=nil,nil,false,nil,nil,false,-1,Z,nil,false if bH~=nil then ax(nil)end local
bU,bV=(xpcall)(bB,bD)local bW,bX=true,nil if not bU then bW,bX=pcall(bE,bV)end
if K then bF()end I=0 local bY=if bT~=nil then aS(bP,bT)else false ad,P,Q,R,S,X,
V,af,ag=bR,bI,bJ,bK,bL,bM,nil,bN,bO ax(bH)Y,_,W,ar=bP,if bY then bP else bQ,bS,
bS or bH~=nil G=false if ah~=nil then aI()end if not bW then error(bX,0)end end
local function bH(bI,bJ,bK,bL)local bM,bN=pcall(bE,bI)Q,R,S,I=bJ,bK,bL,0 if K
then bF()end G=false if ah~=nil then aI()end if not bM then error(bN,0)end end
@native function by()if G or(x==o and D>E)then return end G=true if P==nil and X
==nil and Y==nil and not ar and not ag and af==nil then local bI,bJ,bK=Q,R,S
local bL,bM=(xpcall)(bB,bD)if not bL then bH(bM,bI,bJ,bK)return end Q,R,S,I=bI,
bJ,bK,0 if K then bF()end G=false if ah~=nil then aI()end return end bG()end end
@native local function bz(bA)local bB=bA[2]local bC=if bB==nil then'owned'elseif
bB==o then 5 else 10 local bD=bA[bC]or{1}bA[bC]=bD return bD end local bA do
@native local function bB(bC,...)local bD=if ar then aA()else(P or U)if bD then
local bE=bz(bD)local bF=bE[1]+1 bE[1],bE[bF]=bF,bC if not ar and P==nil and not
G and bD[2]==(-1)then V=bE end end if ar and au~=nil then local bE,bF=au,bC[2]bC
.ctx=bE if bF==o then as=true elseif bF and bF~=(-1)then local bG=bC[7]bC[7]=
function(bH)local bI,bJ=au,ar ax(bE)ar=true local bK=bG(bH)ax(bI)ar=bJ return bK
end end end end@native function bA(bC)local bD=V if bD then local bE=bD[1]+1 bD[
1],bD[bE]=bE,bC elseif ar or P or U then bB(bC)end end end local bB do local bC,
bD=0,0@native local function bE(bF,bG,bH,bI,bJ,...)if bI then if bC~=bH then bC=
bH for bK=if bG[2]==o then 6 else 11,bI[1]-2,2 do bG[bK][5]=bH end for bK=3,bI[2
]do bI[bK][5]=bH end if bF[5]==bH then return false end end bF[5]=bH local bK=bI
[2]+1 bI[2],bI[bK]=bK,bF return true end local bK=bD if bC~=bH then bC,bK=bH,if
bJ<11 or bG[2]==o then 6 else 11 end if bK<bJ then for bL=bK,bJ-2,2 do bG[bL][5]
=bH end if bF[5]==bH then bD=bJ return false end end bF[5],bD,Q=bH,bJ,2 local bL
=a0 if bL then a0,bL[1],bL[2],bL[3],R=nil,bJ,3,bF,bL else R={bJ,3,bF}end return
true end@native function bB(bF)local bG=P if bF[4]==nil then return false elseif
bF==bG then if bF[4]or ag then error(u,0)end return false end local bH=Q if bH~=
2 and bG[bH]==nil and(bH==6 or bH==11)then bG[bH],bG[bH+1],Q=bF,0,bH+2 return
true end local bI=S if bI<=0 then bI=T+1 T,S=bI,bI end local bJ=R if not bJ and
bG[bH]==nil then local bK=bD if bC~=bI then bC,bK=bI,if bH<11 or bG[2]==o then 6
else 11 end if bK<bH then for bL=bK,bH-2,2 do bG[bL][5]=bI end if bF[5]==bI then
bD=bH bG[bH]=false bG[bH]=nil return false end end bF[5],bG[bH],bG[bH+1],Q,bD=bI
,bF,0,bH+2,bH+2 return true end return bE(bF,bG,bI,bJ,bH)end end@native local 
function bC(bD,bE,...)local bF=bE==1 if bE==2 then local bG,bH=P,Q if(bH==11 or
bH==6)and bD[4]~=nil and bD~=bG and bG[bH]==nil then bG[bH],bG[bH+1],Q,bF=bD,0,
bH+2,true else bF=bB(bD)end end if bD[3]>y and bD[3]~=v then bq(bD,bF)end return
bD[1]end@native local function bD(bE,bF)if bF==o then if bE[1]and(bE[3]==0 or x
~=o)then bp(bv,bE)end return nil elseif bF~=(-1)and bE[3]>y and bE[3]~=v then
bq(bE)end return bE[1]end@native local function bE(bF)local bG=P if bG then
local bH=Q if bG[bH]==bF then Q=bH+2 return bF[1]elseif bF[5]~=S then bB(bF)end
end return bF[1]end@native local function bF(bG)local bH=P if bH then local bI=Q
if bH[bI]==bG then Q=bI+2 local bJ=bG[3]return if bJ<=y or bJ==v then bG[1]else(
bC(bG,1))elseif bG[5]~=S then return(bC(bG,2))end end local bI=bG[3]return if bI
<=y or bI==v then bG[1]else(bC(bG,0))end@native local function bG(bH)if bH[3]>y
and bH[3]~=v then bq(bH)end return bH[1]end@native local function bH(bI)local bJ
=bI[2]return if bJ==nil then bE(bI)elseif bJ~=o and bJ~=(-1)then bF(bI)else bD(
bI,bJ)end@native local function bI(bJ)return if bJ[2]then bD(bJ,bJ[2])else bJ[1]
end@native local function bJ(bK,bL,bM)local bN=P if bN==nil then return bK(bL,bM
)end P=nil local bO,bP=pcall(bK,bL,bM)P=bN if not bO then error(bP,0)end return
bP end@native local function bK(bL,bM,bN)if not bN then local bO=bL[1]if ap and
bL.equals then if bJ(bL.equals,bO,bM)then return bM end elseif bO==bM or(type(bM
)=='number'and bM~=bM and type(bO)=='number'and bO~=bO)then return bM end end
local bO=bL[4]if not bO then return bM end local bP=v+1 bL[1],v,bL[3]=bM,bP,bP
if not P and not Y then if bO>0 then local bQ,bR=B,C if bO==1 then local bS=bL[6
]if bS[3]~=0 then local bT=bS[2]bS[3]=0 if bT==o then local bU=E+1 E,bR[bU]=bU,
bS elseif not bS[9]then bS[9],bQ[bT]=bQ[bT]or true,bS if bT<x then x,y=bT,bT+(-
1073741824)end if bT>z then z=bT end end end else local bS,bT,bU=E,x,z for bV=6,
bO+5 do local bW=bL[bV]if bW[3]~=0 then bW[3]=0 local bX=bW[2]if bX==o then bS+=
1 bR[bS]=bW elseif not bW[9]then bW[9],bQ[bX]=bQ[bX]or true,bW if bX<bT then bT=
bX end if bX>bU then bU=bX end end end end E,z=bS,bU if bT<x then x,y=bT,bT+(-
1073741824)end end if H~=nil and not G then(H)()end end return bM end if bO>0
then aP(bL,bO)if H~=nil and not G then(H)()end end aQ(bL)return bM end@native
local function bL(bM,bN,bO)local bP=bM[2]if bP==nil then return bK(bM,bN,bO)
elseif bP~=o and bP~=(-1)then error('cannot write to a read-only computed node',
3)end return bN end@native local function bM(bN)local bO=bN[2]if bO==nil then
bK(bN,bN[1],true)elseif bO~=o and bO~=(-1)then error(
'cannot update a read-only computed node',3)end aw()end local function bN(bO,bP)
if aB(bO)then a7({bP},nil,true,'onDestroy')elseif bO.destroys then table.insert(
bO.destroys,bP)else bO.destroys,aj,an={bP},aj+1,true end end local function bO(
bP,bQ,bR)if aB(bP)then return nil end local bS=bP.hooks or{[3]=ay(bP)}if bP.
hooks==nil then bP.hooks,ai,am=bS,ai+1,true end local bT=bS[bQ]bS[bQ]=if bT then
function()bT()bR()end else bR return bS end local function bP(bQ,bR)local bS=
rawget(bQ,1)if not bS or aB(bS)then return aH end local bT=true local function 
bU()if bT then bR()end end local bV=bO(bS,2,bU)return function()if not bT then
return end bT=false local bW=bS.hooks if bW==bV and not bW[5]then if bW[2]==bU
then bW[2]=nil end if bW[1]==nil and bW[2]==nil then bS.hooks=nil aE()end end
end end local bQ local bR,bS,bT=(function()local bR local function bS(bT,bU)
local bV=getmetatable(bT)if bU and(bV==nil or type(bV)~='table'or bV.__type~=bR)
then return bT end local bW=if bV~=nil and bV~=bR then bV.__refresh else nil if
bW~=nil then bW(bT)end return bH(rawget(bT,1))end@native local function bT(bU,bV
)if bV~=nil then if type(bV)~='function'then error(`node:update expected a function or nil, got {
h(bV)}`,2)end local bW=bU:peek()bU:set(if P~=nil then bQ(bV,bW)else bV(bW))else
bM(rawget(bU,1))end return bU end bR={__call=function(bU,bV,bW)local bX=rawget(
bU,1)return if bV==nil and not bW then bH(bX)else bL(bX,bV,bW)end,__tostring=
function(bU)return tostring(bS(bU,false))end,__unm=function(bU)return-bS(bU,
false)end,__lt=function(bU,bV)return bS(bU,false)<bS(bV,false)end,__le=function(
bU,bV)return bS(bU,false)<=bS(bV,false)end,__concat=function(bU,bV)return bS(bU,
true)..bS(bV,true)end,__add=function(bU,bV)return bS(bU,true)+bS(bV,true)end,
__sub=function(bU,bV)return bS(bU,true)-bS(bV,true)end,__mul=function(bU,bV)
return bS(bU,true)*bS(bV,true)end,__div=function(bU,bV)return bS(bU,true)/bS(bV,
true)end,__idiv=function(bU,bV)return bS(bU,true)//bS(bV,true)end,__mod=function
(bU,bV)return bS(bU,true)%bS(bV,true)end,__pow=function(bU,bV)return bS(bU,true)
^bS(bV,true)end,peek=function(bU)return bI(rawget(bU,1))end,get=function(bU)
return bH(rawget(bU,1))end,set=function(bU,bV,bW)return bL(rawget(bU,1),bV,bW)
end,update=bT,Destroy=function(bU)a8(rawget(bU,1))end,onDestroy=function(bU,bV)
bN(rawget(bU,1),bV)end,onObserved=function(bU,bV)bO(rawget(bU,1),1,bV)end,
onUnobserved=function(bU,bV)bO(rawget(bU,1),2,bV)end}bR.__type,bR.__index=bR,bR
local function bU(bV,bW)local bX=table.clone(bR)if bW then bX.set,bX.update=nil,
nil end for bY,bZ in bV do bX[bY]=bZ end bX.__index=bX return table.freeze(bX)
end@native local function bV(bW,bX,bY)return bK(rawget(bW,1),bX,bY)end@native
local function bW(bX)return rawget(bX,1)[1]end@native local function bX(bY)local
bZ=rawget(bY,1)local b_=P if b_ then local b0=Q if b_[b0]==bZ then Q=b0+2 return
bZ[1]elseif bZ[5]~=S then bB(bZ)end end return bZ[1]end@native local function bY
(bZ,b_,b0)local b1=rawget(bZ,1)if b_==nil and not b0 then local b2=P if b2 then
local b3=Q if b2[b3]==b1 then Q=b3+2 return b1[1]elseif b1[5]~=S then bB(b1)end
end return b1[1]end return bK(b1,b_,b0)end@native local function bZ(b_)local b0=
rawget(b_,1)if b0[3]>y and b0[3]~=v then bq(b0)end return b0[1]end@native local 
function b_(b0)local b1=rawget(b0,1)local b2=P if b2 then local b3=Q if b2[b3]==
b1 then Q=b3+2 local b4=b1[3]return if b4<=y or b4==v then b1[1]else(bC(b1,1))
elseif b1[5]~=S then return(bC(b1,2))end end local b3=b1[3]return if b3<=y or b3
==v then b1[1]else(bC(b1,0))end@native local function b0(b1,b2,b3)if b2~=nil or
b3 then error('cannot write to a read-only computed node',2)end local b4=rawget(
b1,1)local b5=P if b5 then local b6=Q if b5[b6]==b4 then Q=b6+2 local b7=b4[3]
return if b7<=y or b7==v then b4[1]else(bC(b4,1))elseif b4[5]~=S then return(bC(
b4,2))end end local b6=b4[3]return if b6<=y or b6==v then b4[1]else(bC(b4,0))end
local b1=bU({__call=bY,peek=bW,get=bX,set=bV},false)local b2=bU({__call=b0,peek=
bZ,get=b_},true)l(bR,bR.Destroy)l(b1,bR.Destroy)l(b2,bR.Destroy)return bR,b1,b2
end)()@native local function bU(bV)return bV~=nil and(bV==bS or bV==bT or bV==bR
or(type(bV)=='table'and bV.__type==bR))end@native local function bV(bW)return
bU(getmetatable(bW))end@native local function bW(bX)return type(bX)=='function'
or bV(bX)end@native local function bX()local bY,bZ,b_,b0=P,U,W,X P,V=nil,nil if
bY then if b0==nil and bY~=Y then X=bY end if not b_ then U,W,ar=bY,true,true
end end return bY,bZ,b_,b0 end@native local function bY(bZ,b_)local b0=type(bZ)
if b0=='table'then local b1=getmetatable(bZ)if b1==bS then return if b_ then bE(
rawget(bZ,1))else rawget(bZ,1)[1]elseif b1==bT then return if b_ then bF(rawget(
bZ,1))else bG(rawget(bZ,1))elseif bU(b1)then local b2=(b1).__refresh if b2~=nil
then b2(bZ)end return if b_ then bH(rawget(bZ,1))else bI(rawget(bZ,1))end elseif
b0=='function'then if b_ or P==nil then return(bZ)()end local b1,b2,b3,b4=bX()
local b5,b6=pcall(bZ)P,V,U,W,X,ar=b1,nil,b2,b3,b4,b3 or au~=nil if not b5 then
error(b6,0)end return b6 end return bZ end@native local function bZ(b_)local b0=
aA()if not b0 then error('cannot cleanup outside a reactive owner',2)elseif
type(b_)~='function'and not m(b_)then error(`cannot cleanup given object: {
typeof(b_)}`,2)end ao=true local b1=bz(b0)if b1.fns then table.insert(b1.fns,b_)
else b1.fns={b_}end end local b_=setmetatable({},{__mode='kv'})@native local 
function b0()local b1,b2=aA(),au if b1~=nil and b1.ctx~=b2 then local b3=if b2~=
nil then(b2.tokens or setmetatable({},{__mode='kv'}))else b_ if b2~=nil then b2.
tokens=b3 end local b4=b3[b1]or{[2]=p,owner=b1,ctx=b2}b3[b1]=b4 return b4 end
return b1 end g._internal.setOwnerHooks(b0,bZ)@native local function b1()local
b2,b3,b4,b5,b6=P,U,W,X,V if b2==nil and b3==nil and not b4 and b5==nil and b6==
nil then return false,nil,nil,false,nil,nil,nil end local b7=au P,U,W,ar,X,V=nil
,nil,false,b7~=nil,nil,nil return true,b2,b3,b4,b7,b5,b6 end@native local 
function b2(b3,b4,b5,b6,b7,b8,b9)if b3 then P,U,W,X,V=b4,b5,b6,b8,b9 ax(b7)ar=b6
or b7~=nil end end local function b3(b4,b5,b6,b7,b8,b9,ca,cb,cc,cd,...)b2(true,
b4,b5,b6,b7,b8,b9)if cc then a8(cc)elseif cb and aB(cb)then bc(cb)end if not cd
then local ce=...error(if ca and type(ce)=='string'then`error while running {ca}():\n{
ce}`else ce,0)end return...end local function b4(b5,b6)local b7=if b5==nil then
nil elseif bV(b5)then rawget(b5,1)else b5 local b8=b7~=nil and b7[2]==p local b9
=if b8 then b7.owner else b7 local ca,cb,cc,cd,ce=P,U,W,au,X local cf=nil if b9
then ax(if b8 then b7.ctx else b9.ctx)if aB(b9)then cf={nil,(-1),o,true,false,
false,true,false,false,false}b9=cf end else ax(nil)end U,W,ar,V=b9,true,true,nil
return b3(ca,cb,cc,cd,ce,nil,'withOwner',b9,cf,xpcall(b6,i))end@native function
bQ(b5,...)if type(b5)~='function'then error('Flux.untrack expects a function',2)
end local b6,b7,b8,b9=bX()return b3(b6,b7,b8,au,b9,nil,'untrack',nil,nil,(xpcall
)(b5,i,...))end local function b5(b6,...)local b7,b8,b9,ca,cb,cc,cd=b1()if not
b7 then return b6(...)end return b3(b8,b9,ca,cb,cc,cd,nil,nil,nil,(pcall)(b6,...
))end local function b6(b7,b8,b9,...)al,aq,b7.equals=al+1,true,b9 local ca=false
b7[7]=function(cb)local cc=b8(cb)if ca then local cd,ce=P,X P,X=nil,b7 local cf,
cg=pcall(b9,cb,cc)P,X=cd,ce if not cf then error(cg,0)elseif cg then return if
type(cb)=='number'and cb~=cb then q else cb end else ca=true end if aC(cc,cb)and
b7[7]~=nil then at=b7 end return cc end end@native local function b7(b8)@native
local function b9()local ca=P if ca then local cb=Q if ca[cb]==b8 then Q=cb+2
return b8[1]elseif b8[5]~=S then bB(b8)end end return b8[1]end return b9 end
@native local function b8(b9)@native local function ca()local cb=P if cb then
local cc=Q if cb[cc]==b9 then Q=cc+2 local cd=b9[3]if cd<=y or cd==v then return
b9[1]end return(bC(b9,1))elseif b9[5]~=S then return(bC(b9,2))end end local cc=
b9[3]if cc<=y or cc==v then return b9[1]end return(bC(b9,0))end return ca end
@native local function b9(ca,cb)if cb then return@native function(cc,cd)if not
ca[4]then return cc end return if not cd and bJ(cb,ca[1],cc)then cc else bK(ca,
cc,true)end end return@native function(cc,cd)return bK(ca,cc,cd)end end@native
local function ca(cb,cc)local cd={cb,nil,0,0,0}@native local function ce()local
cf=P if cf then local cg=Q if cf[cg]==cd then Q=cg+2 return cd[1]elseif cd[5]~=S
then bB(cd)end end return cd[1]end if cc then local cf=cc return ce,@native
function(cg,ch)return if not ch and bJ(cf,cd[1],cg)then cg else bK(cd,cg,true)
end end return ce,@native function(cf,cg)return bK(cd,cf,cg)end end@native local 
function cb(cc,cd)local ce={nil,1,0,false,0,0,cc,11,false,false,nil,nil}if cd
then b6(ce,cc,cd)end local cf=V if cf then local cg=cf[1]+1 cf[1],cf[cg]=cg,ce
elseif ar or P or U then bA(ce)end@native local function cg()local ch=P if ch
then local ci=Q if ch[ci]==ce then Q=ci+2 local cj=ce[3]if cj<=y or cj==v then
return ce[1]end return(bC(ce,1))elseif ce[5]~=S then return(bC(ce,2))end end
local ci=ce[3]if ci<=y or ci==v then return ce[1]end return(bC(ce,0))end return
cg end@native local function cc(cd)local ce={cd,o,0,6,false,nil,nil}local cf=V
if cf then local cg=cf[1]+1 cf[1],cf[cg]=cg,ce elseif ar or P or U then bA(ce)
else j(
[[[Flux] Flux.createEffect called outside an owning scope; it will run forever and cannot be disposed]]
)end local cg=E+1 E,C[cg]=cg,ce if H~=nil and not G and x==o and cg==D then(H)()
end end@native local function cd(ce)local cf={nil,(-1),o,true,false,false,true,
false,false,false}bA(cf)local cg=setmetatable({cf},bR)local ch,ci,cj,ck,cl,cm=P,
U,W,Q,R,X if cm==nil and ch~=nil and ch~=Y then X=ch end P,U,W,V=nil,cf,false,
nil local cn,co=xpcall(ce,i,cg)P,U,W,Q,R,X,V,ar=ch,ci,cj,ck,cl,cm,nil,cj or au~=
nil if cf[7]==false then bc(cf)end if not cn then a8(cf)error(if type(co)==
'string'then`error while running scope():\n{co}`else co,0)end return cg,co end
@native local function ce(cf,cg)local ch={nil,1,0,false,0,0,cf,11,false,false,
nil,nil}if cg then b6(ch,cf,cg)end bA(ch)return ch end@native local function cf(
cg)local ch={cg,o,0,6,false,nil,nil}bA(ch)local ci=E+1 E,C[ci]=ci,ch if H~=nil
and not G and x==o and ci==D then(H)()end return ch end@native local function cg
(ch,ci)local cj={ch,nil,0,0,0}if ci then cj.equals,ak,ap=ci,ak+1,true end return
setmetatable({cj},bS)end@native local function ch(ci,cj)return setmetatable({ce(
ci,cj)},bT)end@native local function ci(cj)return setmetatable({cf(cj)},bR)end
@native local function cj(ck)local cl=getmetatable(ck)if cl==bS then return b7(
rawget(ck,1))elseif cl==bT then return b8(rawget(ck,1))elseif bU(cl)then local
cm,cn=rawget(ck,1),if cl~=bR then(cl).__refresh else nil return function()if cn
~=nil then cn(ck)end return bH(cm)end end error(`Flux.getter expects a node, got {
h(ck)}`,2)end@native local function ck(cl)local cm=getmetatable(cl)if cm==bS
then local cn=rawget(cl,1)return b9(cn,cn.equals)elseif cm==bT then error(
'Flux.setter expects a writable signal, got computed',2)elseif bU(cm)then local
cn=if cm~=bR and type((cm).set)=='function'then(cm).set else nil local co=
rawget(cl,1)if cn==nil and co[2]~=nil then error(
'Flux.setter expects a writable signal',2)end return function(cp,cq)return if cn
~=nil then cn(cl,cp,cq)else bL(co,cp,cq)end end error(`Flux.setter expects a node, got {
h(cl)}`,2)end@native local function cl(cm,cn)local co,cp=P,X if cp==nil and co~=
nil and co~=Y then X=co end P,V=nil,nil local cq=if not cn and type(cm)=='table'
then getmetatable(cm)else nil if cn then a8(cm)elseif cq==bR or cq==bS or cq==bT
then a8(rawget(cm,1))else n(cm)end P,X,V=co,cp,nil end local cm=f.create({
computed=ch,signal=cg,onDestroy=bN,warn=j,runProtected=function(cm)local cn,co,
cp,cq,cr=P,U,W,au,X local cs,ct=pcall(cm)if cs then return true,ct,cn end b2(
true,cn,co,cp,cq,cr,nil)if cn and cn[10]then ba(cn,10,cn[1],false)end return
false,ct,if cn and cn[7]~=nil then cn else nil end,recover=function(cm,cn,co,cp)
local cq,cr,cs=P,U,W P,V,U,W,ar=nil,nil,cm,true,true local ct,cu=pcall(cn,co,cp)
P,V,U,W,ar=cq,nil,cr,cs,cs or au~=nil if not ct then error(cu,0)end return cu
end})local function cn(co,cp,cq)return cm(co,cp,cq)end local co={signal=cg,
computed=ch,effect=ci,getter=cj,setter=ck,createSignal=ca,createMemo=cb,
createEffect=cc,flush=by,scope=cd,here=function()if aA()==nil then error(
[[Flux.here() must be called inside a reactive scope or effect]],2)end local co=
cd(aH)local cp=rawget(co,1)return function(cq)return if cp[7]~=false then b4(co,
cq)else nil end end,cleanup=bZ,dispose=function(co)cl(co,false)end,getOwner=b0,
withOwner=b4,untrack=bQ,raw=(function(co)return bY(co,false)end),read=(function(
co)return bY(co,true)end),safe=cn,context=e.context,bindContext=e.bindContext,
isNode=bV,isReactive=bW,isTracking=function()return P~=nil end,_internal=table.
freeze({new=function(co,cp,cq)return if bV(co)then co elseif type(co)==
'function'then(if cp then ci(co)else ch(co,cq))else cg(co,cq)end,isDynamic=bW,
isRawStale=function(co)return co[3]==0 end,isSignal=function(co)return type(co)
=='table'and getmetatable(co)==bS end,isComputed=function(co)return type(co)==
'table'and getmetatable(co)==bT end,signalGet=bS.get,signalSet=bS.set,
computedGet=bT.get,syncEffect=bw,disposeRaw=function(co)if co~=nil and co[1]~=
nil then cl(co,true)end end,version=function(co)local cp=rawget(co,1)local cq=cp
[2]return if cq==nil then cp[3]elseif cq==o or cq==(-1)then 0 else cp[6]end,
isObserved=az,isLiveTracking=function()return P~=nil and(ag or P[2]==o or P[4]~=
false)end,liveHooks=function()return ai end,isCleanable=m,register=l,
watchUnobserved=bP,getCtx=function()return au end,isolate=b5,suspend=b1,restore=
b2,hasPending=av,snapshot=function()return P,U,W,au,X,V end,setWake=function(co)
local cp=H H=co return cp end,kindOf=k,SignalMT=bS,Node=table.freeze(bR),isStale
=function(co)local cp=rawget(co,1)if cp[3]==0 or x==o then return cp[3]==0 end
local cq=cp[2]==o for cr=if cq then 6 else 11,cp[if cq then 4 else 8]-2,2 do
local cs=cp[cr]if cs[2]~=nil and cs[3]>y and cs[3]~=v then return true end end
return false end,isObservedOrTracking=function(co)local cp=rawget(co,1)return
az(co)or(cp~=nil and((P~=nil and(ag or P[2]==o or P[4]~=false)and aK(P,Q,R,S,cp)
)or(ac>0 and aN(cp,nil,false))))end,offDestroy=function(co,cp)local cq=rawget(co
,1)local cr=cq and cq.destroys local cs=if cr then table.find(cr,cp)else nil if
cs then local ct=#cr if ct==1 then cq.destroys=nil aF()else cr[cs],cr[ct]=cr[ct]
,nil end end end,pruneWhenUnobserved=function(co,cp)local cq=rawget(co,1)if not
cq or aB(cq)then return aH elseif az(co)then return bP(co,cp)end local cr,cs=
true,nil ah=ah or{}table.insert(ah,function()if cr and az(co)then cs=bP(co,
function()if cr then cp()end end)elseif cr then cr=false cp()end end)return
function()if cr then cr=false if cs~=nil then cs()cs=nil end end end end})}
return table.freeze(co)end function a.f()local aa=a.cache.f if not aa then aa={c
=b()}a.cache.f=aa end return aa.c end end do local function aa()local ab,ac,ad=a
.c(),a.b(),a.f()local ae,af,ag,ah,ai=ac.task,ac.isRoblox,ac.typeof,ac.warn,ad.
_internal local aj,ak,al,am,an,ao,ap,aq,ar,as=ad.bindContext,ad.cleanup,ab.
_internal.clean,ad.effect,ad.getOwner,ad.signal,ad.raw,ad.read,ad.untrack,ad.
isNode local at,au,av,aw,ax,ay,az=ai.Node.get,ai.Node.peek,ai.isolate,ai.suspend
,ai.restore,ai.kindOf,ai.new local aA,aB,aC,aD,aE,aF,aG,aH,aI=ai.isSignal,ai.
isComputed,ai.isStale,ai.signalGet,ai.computedGet,ai.syncEffect,ai.disposeRaw,ai
.offDestroy,ai.version local aJ,aK,aL,aM,aN=table.freeze({type='Model'}),table.
freeze({type='Portal'}),table.freeze({}),nil,function()end local aO=(table.
freeze({}))local aP,aQ=table.freeze({__mode='v'}),table.freeze({})local function 
aR(aS)return setmetatable({},{__mode=aS or'k'})end local aS,aT=aR(),aR()local aU
,aV,aW,aX=aR(),aR(),aR(),aR()local aY,aZ,a_=aR(),aR('kv'),aR()local a0,a1=0,0
local a2 local function a3(a4)if type(a4)=='table'and not table.isfrozen(a4)then
return rawget(a4,aQ)end return aS[a4]end local function a4(a5,a6)if type(a5)==
'table'and not table.isfrozen(a5)then rawset(a5,aQ,a6)else aS[a5]=a6 end end
local function a5(a6)local a7=a6.parentRef return if a7~=nil then a7[1]else nil
end local function a6(a7)if a7~=nil then a7:Disconnect()end return nil end local 
function a7(a8)if a8~=nil then a8:Destroy()end return nil end local function a8(
a9)if an()~=nil then ak(a9)end end local function a9(b,ba)local bb=table.find(b,
ba)if bb~=nil then table.remove(b,bb)end end local function b(ba)return ay(ba)==
'Instance'end local function ba(bb)return type(bb)=='table'and rawget(bb,1)==aK
end local function bb(bc,bd,be)bc:SetAttribute(bd,be)end local function bc(bd,be
,bf)(bd)[be]=bf end local function bd(be,bf)return be[bf]end local function be(
bf,bg,bh,bi)ah(`[Flux] failed to set {if bf then'attribute'else'property'} "{bg}" of {
bh:GetFullName()}: {bi}`)end local function bf(bg,bh)return if bh then'$'..bg
else bg end local function bg(bh,bi,bj,bk)local bl=aT[bh]local bm=bl and bl[bi]
if bl~=nil and(bm==bj or(bk and type(bm)=='table'and(bm)[1]==bj))then bl[bi]=nil
aT[bh]=if next(bl)==nil then nil else bl end end local function bh(bi,bj)if not
af then bi.Parent=bj return true end local bk,bl=pcall(bc,bi,'Parent',bj)if not
bk and not(type(bl)=='string'and string.find(bl,'is locked',1,true)~=nil)then
error(bl,0)end return bk end local function bi(bj,bk,...)local bl=if bj~=nil
then bj[bk]else nil if type(bl)=='function'then return av(pcall,bl,bj,...)end
return false,nil end local function bj(bk,bl)local bm,bn=bi(bk,'IsDescendantOf',
bl)return bm and bn==true end local function bk(bl,...)return bl(...)end local 
function bl(bm,bn,bo)local bp,bq=bm.fn,bm.skipVer bm.skipVer=nil if bp~=nil and(
bq==nil or bo~=bq)then ae.spawn(bp,bn)end end local function bm(bn,bo,bp,bq,br)
local bs,bt,bu,bv,bw,bx,by=aw()local bz,bA=(pcall)(if bp then bb else bc,bn,bo,
bq)ax(bs,bt,bu,bv,bw,bx,by)if not bz and br then be(bp,bo,bn,bA)elseif not bz
then error(bA,0)end end local function bn(bo,bp,bq,br)bo[bq]=br return function(
)bg(bp,bq,br,true)br()end end local function bo(bp,bq,br)local bs,bt=aT[bp],bf(
bq,br)local bu=bs and bs[bt]if bs==nil or bu==nil then return end bs[bt]=nil aT[
bp]=if next(bs)==nil then nil else bs if type(bu)=='function'then bu()elseif
type(bu)=='table'then for bv,bw in bu do if type(bw)=='function'then(bw)()else
al(bw)end end end end local function bp(bq)local br=if a_[bq]==nil then(bq).
Destroying else nil if br~=nil then a_[bq]=true br:Once(function()a_[bq],aX[bq],
aU[bq],aV[bq],aW[bq]=nil,nil,nil,nil,nil local bs=aY[bq]if bs~=nil then bs.
remConn,aY[bq]=a6(bs.remConn),nil end end)end end local function bq(br)bp(br)
local bs=aY[br]if bs~=nil then return bs end local bt=(br).ChildRemoved local bu
={slots={},tail=(aX[br]or 0)+1,dirty=bt==nil,remConn=nil}bu.remConn=if bt~=nil
then bt:Connect(function()bu.dirty=true end)else nil aY[br]=bu return bu end
@native local function br(bs,bt)local bu=aV[bs]if aU[bs]or(bu==nil and not bs:
IsA('GuiObject'))then return bt end local bv=bs local bw=bv.LayoutOrder if bw~=0
and bw~=bu then return bt elseif bw~=bt then bv.LayoutOrder=bt end aV[bs]=bt
return bt+1 end local function bs(bt,bu,bv)local bw=if bv~=nil and bu<bv and not
aU[bt]then(bt).LayoutOrder else-1 local bx=if bw==0 or aV[bt]==bw then bv else
bu return bx,br(bt,bx)end local function bt(bu,bv,bw,bx,by,bz)local bA=bv.slots
local bB,bC=bw,bx for bD=bw,#bA do local bE=bA[bD]local bF,bG=bE.child,bE.bind
if bF~=nil and bF~=by and bF.Parent==bu then local bH,bI=bs(bF,bC,bE.offset)bA[
bB],bB,bC=bE,bB+1,bI elseif bG~=nil and bG~=bz and a5(bG)==bu then local bH=if
bE.offset~=nil and bC<bE.offset then bE.offset else bC bG.order=bH for bI,bJ in
bG.list do bH=if bJ.Parent==bu then br(bJ,bH)else bH end bG.lastEndOrder,bA[bB],
bB,bC=bH,bE,bB+1,bH end end for bD=bB,#bA do bA[bD]=nil end bv.tail,bv.dirty=bC,
if bw==1 and bv.remConn~=nil then false else bv.dirty return bC end local 
function bu(bv)local bw=aY[bv]if bw~=nil then bt(bv,bw,1,(aX[bv]or 0)+1,nil,nil)
if#bw.slots==0 then bw.remConn,aY[bv]=a6(bw.remConn),nil end end end local 
function bv(bw,bx,by,bz,bA)return if not bx.dirty and by then bx.tail else bt(bw
,bx,1,(aX[bw]or 0)+1,bz,bA)end local function bw(bx,by,bz)local bA=bq(bx)local
bB=bv(bx,bA,a5(by)~=bx,nil,by)local bC=if bz~=nil and bB<bz then bz else bB bA.
tail,bA.slots[#bA.slots+1]=bC,{bind=by,offset=bz}return bC end local function bx
(by,bz)if aV[bz]==nil and not bz:IsA('GuiObject')then return end bp(by)local bA,
bB=aW[bz],aY[by]if bB==nil then local bC,bD=bs(bz,(aX[by]or 0)+1,bA)aX[by]=if bD
>bC then bC else aX[by]return end local bC,bD=bs(bz,bv(by,bB,aZ[bz]~=by,bz,nil),
bA)bB.tail,aZ[bz],bB.slots[#bB.slots+1]=bD,by,{child=bz,offset=bA}end local 
function by(bz,bA,bB)local bC=if bz~=nil then aY[bz]else nil if bC==nil then
return elseif bB~=nil and bC.dirty then bu(bz)return end local bD,bE=bC.slots,#
bC.slots if bB~=nil and bE>0 and bD[bE].bind==bA then bC.tail=bB return end for
bF=1,bE do if bD[bF].bind==bA then if bB==nil then table.remove(bD,bF)bu(bz)
elseif bD[bF+1]~=nil then bt(bz,bC,bF+1,bB,nil,nil)else bC.tail=bB end return
end end end@native local function bz(bA,bB,bC,bD)if b(bA)then bB[#bB+1]=bA
elseif as(bA)then bz(at(bA),bB,bC,bD)elseif ba(bA)then bC[#bC+1]=bA elseif type(
bA)=='table'and not(bD~=nil and bD[bA])then local bE,bF=bD,#bB for bG,bH in bA
do if b(bH)then bF+=1 bB[bF]=bH else bE=bE or{}(bE)[bA]=true bz(bH,bB,bC,bE)bF=#
bB end end end return bB end local function bA(bB,bC,bD)local bE=bB.portals if
bD==0 then for bF=1,if bE~=nil then#bE else 0 do bE[bF].stop()end if bE~=nil
then table.clear(bE)end return end local bF,bG=bB.nextPortals or{},if bE~=nil
then#bE else 0 bB.nextPortals=nil table.clear(bF)for bH=1,bD do local bI=nil for
bJ=1,bG do if bE[bJ]and bE[bJ].spec==bC[bH]then bI,bE[bJ]=bE[bJ],false break end
end bF[bH]=bI or{spec=bC[bH],stop=aN}end for bH=1,bG do if bE[bH]then bE[bH].
stop()end end if bE~=nil then table.clear(bE)end bB.portals,bB.nextPortals=bF,bE
for bH=1,bD do bF[bH].stop=if bF[bH].stop==aN then av(a2,bF[bH].spec)else bF[bH]
.stop end end@native local function bB(bC,bD,bE,bF,bG)local bH,bI,bJ=bD.list,#bD
.list,#bF local bK,bL=bD.order or 1,0 if bI>0 then local bM=if bI<bJ then bI
else bJ while bL<bM and bH[bL+1]==bF[bL+1]do bL+=1 end local bN=0 local bO=bM-bL
while bN<bO and bH[bI-bN]==bF[bJ-bN]do bN+=1 end local bP,bQ=bI-bN,bJ-bN if bL<
bP then local bR=bC.scratchIncoming or{}bC.scratchIncoming=nil for bS=bL+1,bQ do
bR[bF[bS] ]=true end for bS=bL+1,bP do if bH[bS].Parent==bE and bR[bH[bS] ]==nil
then bh(bH[bS],nil)end end table.clear(bR)bC.scratchIncoming=bR end for bR=bJ+1,
bI do bH[bR]=nil end end for bM=1,bJ do local bN=bF[bM]bK=br(bN,bK)if bM>bL then
bH[bM]=bN end if bN.Parent~=bE then bh(bN,bE)end end bA(bD,bG,#bG)table.clear(bF
)table.clear(bG)bC.scratchChildren,bC.scratchPortals,bD.lastEndOrder=bF,bG,bK
by(bE,bD,bK)end local function bC(bD,bE)local bF=bD.children local bG=if bF~=nil
then a5(bF)else nil if bF==nil or bG==nil then return end while as(bE)do bE=at(
bE)end local bH,bI=bD.scratchChildren or{},bD.scratchPortals or{}bD.
scratchChildren,bD.scratchPortals=nil,nil if ba(bE)then bI[1]=bE elseif b(bE)
then bH[1]=bE elseif type(bE)=='table'then bz(bE,bH,bI,nil)end av(bB,bD,bF,bG,bH
,bI)end local function bD(bE,bF)if bF~=nil then return bE,bF,false end local bG=
string.byte(bE)local bH,bI=bG==95 and string.sub(bE,1,6)=='_attr_',bG==95 and
string.sub(bE,1,5)=='_tag_'local bJ=if bG==36 or bG==35 then 1 elseif bH then 6
elseif bI then 5 else 0 if bJ==0 then return bE,false,false end local bK,bL=
string.sub(bE,bJ+1),bG==36 or bH if bK==''then local bM=if bG==36 then
'attribute name after "$"'elseif bG==35 then'tag name after "#"'elseif bH then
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