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
and coroutine.status(S)=='suspended'then pcall(coroutine.close,S)end end table.
clear(R)end for Q=1,l do y[Q]=nil end l,n,o=0,1,0 table.clear(B)for Q,R in{C,D}
do local S=1 for T=1,#R do local U=R[T]if U.live and U.active then R[S],S=U,S+1
else U.active=false end end for T=S,#R do R[T]=nil end end end return table.
freeze({Clock=table.freeze(M),_internal=table.freeze({setFrame=function(P)s=P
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
and az[4]~=nil and az[4]~=false end@native local function az()return if W then U
else(P or U)end@native local function aA(aB)local aC=aB[2]return if aC==nil then
aB[4]==nil else not aB[if aC==o then 1 else 7]end@native local function aB(aC,aD
)return aC==aD or(type(aC)=='number'and aC~=aC and type(aD)=='number'and aD~=aD)
end@native local function aC(aD)return aD[4]~=false and aD[4]~=nil end local 
function aD()ai-=1 if ai==0 then am=false end end local function aE()aj-=1 if aj
==0 then an=false end end local function aF(aG,aH,aI)for aJ=aH,aI do aG[aJ]=nil
end end@native local function aG()if ah~=nil and P==nil and ac==0 and not G then
while ah~=nil do local aH=ah ah=nil for aI=1,#aH do aH[aI]()end end end end e.
_internal.setHooks(function(aH)local aI=ar au,V,ar=aH,nil,true return aI end,
function(aH)au,V,ar=aH,nil,W or aH~=nil end)@native local function aH(aI)if not
aI[9]then local aJ=aI[2]aI[9],B[aJ]=B[aJ]or true,aI if aJ<x then x,y=aJ,aJ+(-
1073741824)end if aJ>z then z=aJ end end end@native local function aI(aJ,aK,aL,
aM,aN)if aM>0 then local aO=aN[5]if aO==aM then return true elseif aK==2 and aO<
aM then return false end end for aO=if aJ[2]==o then 6 else 11,(if aK==2 then aL
[1]else aK)-2,2 do if aJ[aO]==aN then return true end end if aK==2 then for aO=3
,aL[2]do if aL[aO]==aN then return true end end end return false end local 
function aJ(aK,...)L,K=true,true local aL=(O[aK]or 0)+1 O[aK]=aL if aL>100 then
P,Q,R,X=aK,aK[8],nil,aK error(
'Flux detected a cyclic or unstable computed in stabilize()',0)end end@native
local function aK(aL)if aL[3]~=0 then aL[3]=0 if aL[2]==o then E+=1 C[E]=aL else
aH(aL)end end end@native local function aL(aM,aN,aO,...)if aN~=nil then local aP
=aa[aN]if aP~=nil and(not aP[4]or aI(aN,aP[1],aP[2],aP[3],aM))then aP[5]=true
end return false end for aP,aQ in aa do if(not aO or not aQ[5])and aQ[4]and aI(
aP,aQ[1],aQ[2],aQ[3],aM)then if not aO then return true end aQ[5]=true end end
return false end@native local function aM(aN,aO,aP)if aN==aP then if P~=nil or
aI(aN,Q,R,S,aO)then _=aN end elseif ac>0 and aa[aN]~=nil then aL(aO,aN,true)else
aK(aN)end end@native local function aN(aO,aP)local aQ,aR=P,Y for aS=6,aP+5 do
local aT=aO[aS]if aT~=aQ then if aR==nil then aK(aT)else aM(aT,aO,aR)end end end
end@native local function aO(aP)local aQ=P if aQ and aI(aQ,Q,R,S,aP)then if aQ[2
]==o then _=aQ else aK(aQ)end elseif aQ==nil and Y~=Z and _~=Y and(X==nil or X==
Y)and aI(Y,Q,R,S,aP)then _=Y end if ac>0 and v~=ae then aL(aP,nil,true)end end
local function aP(aQ,aR,aS,aT,aU,aV,aW,...)if aW and ac>0 and aa[aQ]~=nil then
return nil end local aX=if ac==0 then ab else{aR,aS,aT,aU,false,ae}if ac==0 then
aX[1],aX[2],aX[3],aX[4],aX[5],aX[6],ae=aR,aS,aT,aU,false,ae,aV else ae=-1 end aa
[aQ],ac,Z=aX,ac+1,r if aW then Y=r end return aX end local function aQ(aR,aS,...
)local aT=aS[5]ae,aa[aR],ac=aS[6],nil,ac-1 if aS==ab then ab[2],ab[4],ab[5]=nil,
true,false end if ac==0 then Z=nil end return aT end local function aR(aS,aT)aS[
2]=aT if aS[3]<=(-4)then aS[3]=aT+(-1073741824)end end local function aS(aT,aU)
local aV,aW=(xpcall)(aT,i)if not aV then j(`[Flux] {aU} error:\n{aW}`)end end
local aT do local aU,aV={},{}local aW=false@native function aT(aX,aY,aZ)local a_
=aZ==nil if not a_ then if aX==aZ then return false end aR(aX,aY)local a0=aX[4]
if not a0 or(a0[2]and a0[2]>(aY))then return true end end local a0,a1,a2=if aW
then{}else aU,if aW then{}else aV,aW local a3=if a_ then{}else nil aW,a0[1],a1[1
]=true,aX,aY or aX[2]local a4=1 while a4>0 do local a5,a6=a0[a4],a1[a4]a0[a4],a4
=nil,a4-1 local a7=a5[4]if a_ then if a3[a5]or not a6 or a6==o or not a7 then
continue end a3[a5]=true else if a5==aZ then aF(a0,1,a4)aW=a2 return false
elseif a5~=aX then if a5[2]>=a6 then continue end aR(a5,a6)end if not a7 then
continue end end local a8=not a7[2]for a9=3,if a8 then a7[1]else 3 do local ba=
if a8 then a7[a9]else a7 local bb=ba[2]if a_ then if bb~=o then if bb<=a6 then
aR(ba,a6+1)a3[ba]=nil end a4+=1 a0[a4],a1[a4]=ba,ba[2]end elseif bb<=a6 then a4
+=1 a0[a4],a1[a4]=ba,a6+1 end end end aW=a2 return true end end local aU=0 local
aV local aW local aX do local aY={}local aZ,a_=1,0 local function a0(a1,a2)local
a3,a4,a5,a6,a7,a8,a9,ba=P,X,Y,U,W,au,ar,V P,X,Y,U,W,ar,V=nil,nil,Z,nil,false,
false,nil ax(nil)if a1 then aS(a1,a2)else while aZ<=a_ do local bb=aY[aZ]aY[aZ],
aZ=nil,aZ+1 local bc=bb.hooks if bc then bc[4]=false if bc[5]then bb.hooks=nil
end local bd=ay(bb)if bd~=bc[3]then bc[3]=bd local be=bc[if bd then 1 else 2]if
be then aS(be,if bd then'onObserved'else'onUnobserved')end end end end aZ,a_=1,0
end ax(a8)P,X,Y,U,W,ar,V=a3,a4,a5,a6,a7,a9,ba end aV=a0 function aW(...)if aU==1
and a_>=aZ then a0(nil,nil)end aU-=1 end function aX(a1,...)local a2=a1.hooks if
not a2 or(not a2[1]and not a2[2])then return elseif not a2[4]then a2[4],a_=true,
a_+1 aY[a_]=a1 end if aU==0 then aU=1 aW()end end end@native local function aY(
aZ,a_,a0,a1)local a2=aZ[2]==o for a3=if a2 then 6 else 11,aZ[if a2 then 4 else 8
]-2,2 do if aZ[a3]==a_ and aZ[a3+1]==a0 then aZ[a3+1]=a1 return end end end
local aZ={}local a_ local a0@native local function a1(a2,a3)local a4=a2[2]if not
a4 then local a5=a2[4]if a5==nil then return 0 end local a6=a5+1 a2[4],a2[a6+5]=
a6,a3 if am and a6==1 then aX(a2)end return a6 elseif a2==a3 then return-1 end
local a5=a2[4]local a6 if a5==nil then return 0 elseif not a5 then a6=3 if not
a_(a2,a3)then return-1 end a4=a2[2]elseif a5==s then return-1 elseif a5[2]then
a2[4],a6={4,false,a5,a3,nil,nil,nil,nil},4 else a6=a5[1]+1 a5[1],a5[a6]=a6,a3
end if a4>=a3[2]then local a7=a3[4]if a7 and a7~=s then if not aT(a3,a4+1,a2)
then if not a5 then a2[4]=false a0(a2)elseif a5[2]then a2[4]=a5 else a5[a6],a5[1
]=nil,a6-1 end if a3[4]then aT(a3)end return-1 end else a3[2]=a4+1 end end
return a6 end@native local function a2(a3,a4,a5)if not a3[2]then local a6=a3[4]
if a6==nil then return end local a7=a6+5 if a5~=a6 then local a8=a3[a7]a3[a5+5]=
a8 aY(a8,a3,a6,a5)end a3[a7],a3[4]=nil,a6-1 if am and a6==1 then aX(a3)end
return end local a6=a3[4]if a6==a4 then a3[4]=false a0(a3)return elseif not a6
or a6[2]then return end local a7=a6[1]if a5~=a7 then local a8=a6[a7]a6[a5]=a8
aY(a8,a3,a7,a5)end a6[a7]=nil if a7==3 then a3[4]=false a0(a3)else a6[1]=a7-1
end end do local a3,a4,a5={},{},{}local a6=false local function a7()if am then
aU+=1 return true end return false end@native local function a8(a9,ba,bb)local
bc=a9[3]if bc==v then a9[3]=a9[2]+(-1073741824)elseif bc~=(-2)and bc~=(-3)then
local bd=bc==0 or bc==(-1)if not bd then for be=11,ba,2 do local bf=a9[be]local
bg=if bf[2]then bf[6]else bf[3]if bg==nil or bg>bc then bd=true break end end
end if bd then a9[3],v=0,v+1 aH(a9)aw()end end if bb then aX(a9)aW()end end
local function a9(ba,bb,bc,bd,be,bf,bg,bh)bc[bf]=bg for bi=bf,1,-1 do local bj=
bb[bi]bb[bi]=nil for bk=bc[bi]-2,11,-2 do a2(bj[bk],bj,bj[bk+1])bj[bk+1]=0 end
bj[4]=false if bd[bi]then aW()end end a6=be if bh and ba[2]~=o and ba[4]then aT(
ba)end return false end local function ba(bb,bc,bd,be,bf)for bg=bd,11,-2 do a2(
bb[bg],bb,bb[bg+1])bb[bg+1]=0 end bb[4]=false if be then aW()end if bf and bc[2]
~=o and bc[4]then aT(bc)end return false end@native local function bb(bc,bd)
local be,bf=a7(),a6 local bg,bh,bi=if bf then{}else a3,if bf then{}else a4,if bf
then{}else a5 bc[4],a6,bg[1],bh[1],bi[1]=if be then bd else s,true,bc,11,be
local bj=1 while bj>0 do local bk,bl,bm=bg[bj],bh[bj],false local bn=bk[8]-2
while bl<=bn do local bo=bk[bl]if not bo[2]then local bp=bo[4]if bp then local
bq=bp+1 bo[4],bo[bq+5],bk[bl+1]=bq,bk,bq if bi[bj]and bq==1 then aX(bo)end else
bk[bl+1]=0 end bl+=2 elseif bo[4]==false then local bp=a7()bo[4],bh[bj],bj=if bp
then bk else s,bl,bj+1 bg[bj],bh[bj],bi[bj],bm=bo,11,bp,true break else local bp
=a1(bo,bk)if bp<0 then return a9(bd,bg,bh,bi,bf,bj,bl,false)end bk[bl+1],bl=bp,
bl+2 end end if not bm then local bo=bi[bj]bk[4]=if bj>1 then bg[bj-1]else bd if
not bo and bk[3]==v then bk[3]=bk[2]+(-1073741824)else a8(bk,bn,bo)end bg[bj],bj
=nil,bj-1 if bj>0 then local bp,bq,br=bg[bj],bh[bj],bk[2]bp[bq+1],bh[bj]=3,bq+2
if br>=bp[2]then if bp[4]==s then bp[2]=br+1 elseif not aT(bp,br+1,bk)then
return a9(bd,bg,bh,bi,bf,bj,bq+2,true)end end end end end a6=bf return true end
@native function a_(bc,bd,be)local bf=be or 0 if bf>=64 then return bb(bc,bd)end
local bg=am if bg then aU+=1 end bc[4]=if bg then bd else s local bh=bc[8]-2 for
bi=11,bh,2 do local bj=bc[bi]if not bj[2]then local bk=bj[4]if bk then local bl=
bk+1 bj[4],bj[bl+5],bc[bi+1]=bl,bc,bl if bg and bl==1 then aX(bj)end else bc[bi+
1]=0 end elseif bj[4]==false then if not a_(bj,bc,bf+1)then return ba(bc,bd,bi-2
,bg,false)end bc[bi+1]=3 local bk=bj[2]if bk>=bc[2]then if bc[4]==s then bc[2]=
bk+1 elseif not aT(bc,bk+1,bj)then return ba(bc,bd,bi,bg,true)end end else local
bk=a1(bj,bc)if bk<0 then return ba(bc,bd,bi-2,bg,false)end bc[bi+1]=bk end end
bc[4]=bd if not bg and bc[3]==v then bc[3]=bc[2]+(-1073741824)else a8(bc,bh,bg)
end return true end@native local function bc(bd)local be,bf=a7(),a6 local bg,bh,
bi=if bf then{}else a3,if bf then{}else a4,if bf then{}else a5 a6,bg[1],bh[1],bi
[1]=true,bd,bd[8]-2,be local bj=1 while bj>0 do local bk,bl,bm,bn=bg[bj],bh[bj],
bi[bj],false while bl>=11 do local bo,bp=bk[bl],bk[bl+1]local bq=bo[4]if bq==bp
and not bm then bo[bp+5],bo[4],bl=nil,bp-1,bl-2 elseif bq==bk then local br=a7()
bo[4],bh[bj],bj=false,bl-2,bj+1 bg[bj],bh[bj],bi[bj],bn=bo,bo[8]-2,br,true break
else a2(bo,bk,bp)bl-=2 end end if not bn then local bo=bk[3]if bo<=y or(bo>0 and
x==o)then bk[3]=v elseif bo<=(-4)then v+=1 bk[3]=v-1 elseif bo==(-1)then bk[3]=0
elseif bo==(-3)then bk[3]=(-2)end if bm then aX(bk)aW()end bg[bj],bj=nil,bj-1
end end a6=bf end@native function a0(bd,be)local bf=be or 0 if bf>=64 then bc(bd
)return end local bg=am if bg then aU+=1 end for bh=bd[8]-2,11,-2 do local bi,bj
=bd[bh],bd[bh+1]local bk=bi[4]if bk==bj and not bg then bi[bj+5],bi[4]=nil,bj-1
elseif bk==bd then bi[4]=false a0(bi,bf+1)else a2(bi,bd,bj)end end local bh=bd[3
]if bh<=y or(bh>0 and x==o)then bd[3]=v elseif bh<=(-4)then v+=1 bd[3]=v-1
elseif bh==(-1)then bd[3]=0 elseif bh==(-3)then bd[3]=(-2)end if bg then aX(bd)
aW()end end end local a3 do local a4={}local a5=false@native local function a6(
a7,a8,a9)a2(a7,a8,a9)if a7[10]==false then a7[10]=nil end end@native function a3
(a7,a8,a9,ba,bb,bc)local bd=am and bc if bd then aU+=1 end local be=false if not
bb then if ba>a9 then if bc then for bf=a9,ba-2,2 do local bg=a1(a7[bf],a7)if bg
<0 then aF(a7,bf,ba-1)ba,Q,R,be=bf,bf,nil,true break end a7[bf+1]=bg end end
else for bf=a9-2,ba,-2 do if bc then a6(a7[bf],a7,a7[bf+1])end a7[bf],a7[bf+1]=
nil,nil end end a7[a8]=ba elseif not bc then local bf=ba for bg=3,bb[2]do a7[bf]
,a7[bf+1],bb[bg],bf=bb[bg],0,nil,bf+2 end aZ,a7[a8]=bb,bf aF(a7,bf,a9-1)else
local bf,bg=bb[2],a9-ba if bg==2 and bf==3 then local bh,bi,bj=a7[ba],a7[ba+1],
bb[3]bb[3],aZ=nil,bb local bk=a1(bj,a7)if bk<0 then Q,R,be=a9,nil,true else a7[
ba],a7[ba+1]=bj,bk a6(bh,a7,bi)end else local bh,bi=if a5 then{}else a4,a5 a5=
true table.move(a7,ba,a9-1,1,bh)local bj,bk=ba,1 for bl=3,bf do local bm=bb[bl]
bb[bl]=nil local bn,bo=0,bk+2 if bo<=bg and bh[bo]==bm then bn,bh[bo],bk=bh[bo+1
],false,bo else for bp=1,bg,2 do if bh[bp]==bm then bn,bh[bp],bk=bh[bp+1],false,
bp break end end if bn==0 then local bp=a1(bm,a7)if bp<0 then aF(bb,bl+1,bf)Q,R,
be=bj,nil,true break end bn,bk=bp,if bk==1 then-1 else bk end end a7[bj],a7[bj+1
],bj=bm,bn,bj+2 end aZ,a7[a8]=bb,bj aF(a7,bj,a9-1)for bl=bg-1,1,-2 do local bm=
bh[bl]if bm then bh[bl]=false a6(bm,a7,bh[bl+1])end end a5=bi end end if bd then
aW()end if be then error(u,0)end end end@native local function a4(a5,a6)local a7
=a5[2]==o for a8=if a7 then 6 else 11,a5[if a7 then 4 else 8]-2,2 do if a5[a8]==
a6 then a5[a8]=t return end end end local a5 do local a6=0 local function a7(a8,
a9,ba,bb)for bc=a9,#a8 do a6=bc local bd=a8[bc]if type(bd)=='function'then(bd)(
ba,bb)else n(bd)end end end function a5(a8,a9,ba,bb)local bc,bd,be,bf=P,U,W,a6 P
,V,U,W=nil,nil,nil,false local bg=1 while true do local bh,bi=(xpcall)(a7,i,a8,
bg,a9,ba)if bh then break end j(`[Flux] {bb} error:\n{bi}`)bg=a6+1 end P,U,W,a6,
V=bc,bd,be,bf,nil end end local a6 local a7 local a8 local a9 do@native local 
function ba(bb,bc,bd)for be=bd-2,bc,-2 do a2(bb[be],bb,bb[be+1])bb[be],bb[be+1]=
nil,nil end end@native function a7(bb,bc,bd)V=nil if not am and not an and w==0
then local be=al>0 local bf=bb[1]while bf>=2 do local bg=bb[bf]if not bg[4]then
if bg[7]then if not bg[10]then if be and bg.equals then al-=1 aq=al>0 end for bh
=11,bg[8]-1 do bg[bh]=nil end bg[7],bg[8],bg[3],bg[1],bg[4]=nil,1073741824,(-4),
nil,nil else a6(bg)end end elseif bg[2]==o and bg[1]and not bg[5]then local bh=
bg[4]bg[1],bg[3],bg[4]=nil,o,1073741824 if bh==6+2 then local bi,bj=bg[6],bg[6+1
]local bk=bi[4]if bk==bg and bb[bf-1]==bi and not bi[10]and bi[7]then if be and
bi.equals then al-=1 aq=al>0 end local bl=bi[8]for bm=bl-2,11,-2 do local bn,bo=
bi[bm],bi[bm+1]if bn[4]==bo then bn[bo+5],bn[4]=nil,bo-1 else a2(bn,bi,bo)end bi
[bm],bi[bm+1]=nil,nil end bi[7],bi[8],bi[3],bi[1],bi[4],bf=nil,1073741824,(-4),
nil,nil,bf-1 elseif bk==bj then bi[bj+5],bi[4]=nil,bj-1 else a2(bi,bg,bj)end bg[
6],bg[6+1]=nil,nil elseif bh>6 then ba(bg,6,bh)end else a6(bg)end if am or an or
w>0 then for bh=bf-1,2,-1 do a6(bb[bh])end break end bf-=1 end else for be=bb[1]
,2,-1 do a6(bb[be])end end if ao and bb.fns then a5(bb.fns,bc,bd,'cleanup')end
end@native function a8(bb,bc,bd,be)local bf=bb[bc]bb[bc]=false a7(bf,bd,be)end
local function bb(bc,bd)if bc then aE()a5(bc,bd,true,'onDestroy')end end local 
function bc(bd)if am and bd.hooks then local be=bd.hooks if be[4]then be[5]=true
else bd.hooks=nil end aD()end end@native function a6(bd)local be=bd[2]local bf,
bg,bh=nil,nil,nil if be==nil then local bi=bd[4]if bi==nil then return end local
bj,bk=bd.hooks,bd.owned bg,bf=bd.destroys,bd[1]if bj then aD()if bj[3]then bh,bj
[1],bj[2],bj[3]=bj[2],nil,nil,false end end if bd.equals then ak-=1 ap=ak>0 end
for bl=6,bi+5 do a4(bd[bl],bd)end table.clear(bd)if bk then a7(bk,bf,true)end if
bh then aV(bh,'onUnobserved')end bb(bg,bf)return elseif be==(-1)then if bd[7]==
false then return end bd[7]=false if bd[10]then a8(bd,10,nil,true)end if F>4096
and D>E and U==nil and P==nil and not G then C,F={},0 end else local bi=be==o
local bj,bk,bl=if bi then 1 else 7,if bi then 5 else 10,if bi then 4 else 8 if
bd[bj]==nil then return end local bm=am if bm then aU+=1 end if not bi then bf=
bd[1]if al>0 and bd.equals then al-=1 aq=al>0 or w>0 end if w>0 then a9(bd)end
end local bn,bo=if bi then true else bd[4],bd[bl]bd[bj],bd[3],bd[bl]=nil,if bi
then o else(-4),1073741824 if bd[bk]then a8(bd,bk,bf,true)end if bi then ba(bd,6
,bo)else if bn then local bp=not bn[2]for bq=3,if bp then bn[1]else 3 do a4(if
bp then bn[bq]else bn,bd)end bd[4]=false ba(bd,11,bo)if bm then aX(bd)end else
aF(bd,11,bo-1)end bd[1],bd[4]=nil,nil end if bm then aW()end end bc(bd)if an and
bd.destroys then bg,bd.destroys=bd.destroys,nil bb(bg,bf)end end end@native
local function ba(bb,...)local bc=bb[2]if bc==nil then local bd=bb.owned if bd
then bb.owned=nil a7(bd,nil,true)end return end local bd=if bc==o then 5 else 10
if bb[bd]then a8(bb,bd,nil,true)end end@native local function bb(bc,bd)local be,
bf,bg,bh=P,X,Y,not bc[2]for bi=3,if bh then bc[1]else 3 do local bj=if bh then
bc[bi]else bc if bj~=be and bj~=bf then if bg==nil then aK(bj)else aM(bj,bd,bg)
end end end end@native local function bc(bd,be,bf,bg)if bg then if ac>0 and v~=
ae then aL(bd,nil,true)end elseif P or Y~=Z or(ac>0 and v~=ae)then aO(bd)end if
be and not bf then bb(be,bd)aw()end end@native local function bd(be,bf)v+=1 be[6
]=v bc(be,be[4],false,bf==true)end function a9(be)local bf=A[be]if bf==nil then
return false end A[be],w=nil,w-1 if w==0 then aq=al>0 end return bf==be[6]end
@native local function be(bf,bg,bh,bi,bj)bf[1],bf[6]=bg,v if w>0 then a9(bf)end
bc(bf,bh,bi,bj)end local function bf(bg,bh,bi,bj,bk)local bl,bm=if bi then bi[1]
else bh,bg[2]==o if not bg[if bm then 1 else 7]then ba(bg)return end local bn=if
bm then 4 else 8 local bo=bg[bn]if bi or bl~=bo then local bp,bq=Q,R local br,bs
=pcall(a3,bg,bn,bo,bl,bi,bm or bg[4]~=false)Q,R=bp,bq if not br then j(`[Flux] error reconciling failed node dependencies:\n{
bs}`)end end if bm then return end bg.err,bg[3]=bj,if bg[4]then(-3)else(-2)if at
==bg then at=nil end bd(bg,bk)if not A[bg]then w,aq=w+1,true end A[bg]=bg[6]end
@native local function bg(bh,bi,bj,bk)local bl=aq and at==bh if bl then at=nil
end if not bh[7]then bh[1]=nil ba(bh)return false end a3(bh,8,bj,if bk then bk[1
]else bi,bk,bh[4]~=false)if not bh[7]then return false elseif bl then at=bh end
return true end local function bh(bi,bj,bk,bl,bm,bn,...)local bo=at==bi if bo
then at=nil end if(not aB(bj,bk)or bo)and(bk==bk or bj~=q)then be(bi,bj,bl,bm,bn
)elseif w>0 and a9(bi)then bd(bi,bn)bi[3]=v end end@native local function bi(bj)
local bk=af local bl=bk==bj af=nil local bm,bn=bj[3]==(-1),0 if bm and bj[10]==
nil then bj[10]=false end while true do bj[3]=v if bj[10]then a8(bj,10,bj[1],
false)if not bj[7]then break end end local bo,bp,bq,br,bs=P,Q,R,S,X local bt,bu=
ar,Y local bv,bw,bx=nil,nil,false if bt then bv,bw,bx=au,U,W W,ar=false,false if
bv~=nil then ax(nil)end end local by=if bu~=Z and _~=bu and(bs==nil or bs==bu)
then aP(bu,bp,bq,br,true,ad,true)else nil X,S,P,Q,R,V=bj,-1,bj,11,nil,nil local
bz=bj[7](bj[1])local bA,bB=Q,R P,Q,R,S,V,Y=bo,bp,bq,br,nil,bu if bt then if bv~=
nil or au~=nil then ax(bv)end U,W,ar=bw,bx,bx or bv~=nil elseif ar then ax(nil)W
,ar=false,false end if by~=nil and aQ(bu,by)then _=bu end local bC,bD=bj[4],bj[8
]if bA~=bD then if not bC and bA>bD then bj[8]=bA else if not aq and bj[7]then
a3(bj,8,bD,if bB then bB[1]else bA,bB,bC~=false)if not bj[7]then X=bs break end
elseif not bg(bj,bA,bD,bB)then X=bs break end bC=bj[4]end end X=bs local bE,bF=
bj[3]==0,bj[1]bj[3]=if bC and bj[2]<=x then bj[2]+(-1073741824)else v if aq then
bh(bj,bz,bF,bC,bm,bl)elseif bz~=bF and(type(bz)~='number'or bz==bz or type(bF)~=
'number'or bF==bF)then bj[1]=bz bj[6]=v if(bC and not bm)or P or Y~=Z or ac>0
then bc(bj,bC,bm,bl)end end if not bE then break end bm,bn=false,bn+1 if bn>100
then P,Q,R,X=bj,bj[8],nil,bj error('Flux detected a cyclic or unstable computed'
,0)end end af=bk end local bj,bk={},{}local bl=false local bm do@native local 
function bn(bo)local bp,bq=bo[3],aC(bo)return if(bq and bp==(-1))or(not bq and
bp<=0)then 0 else 11 end@native function bm(bo)local bp,bq=P,bl local br,bs=if
bq then{}else bj,if bq then{}else bk P,bl,br[1],bs[1]=nil,true,bo,bn(bo)local bt
=1 while bt>0 do local bu=br[bt]local bv,bw,bx=bs[bt],false,false local by=aC(bu
)if bv<0 then bv=-bv local bz=bu[bv]if not bz then br[bt],bt=nil,bt-1 continue
end bv=if bz[6]==nil or bz[6]>bu[3]then 0 else bv+2 end if bu[7]and bv>0 then
local bz,bA=bu[3],bu[8]-2 while bv<=bA do local bB=bu[bv]if not bB then break
end local bC,bD=bB[3],bB[2]local bE=bD~=nil and bC>y and bC~=v if by then bv+=2
if bE and bD>=x and(bC~=(-3)or bD>x)then bs[bt],bt=bv,bt+1 br[bt],bs[bt],bx=bB,
if bC==(-1)then 0 else 11,true break end else if bC==(-2)or(bE and(bC~=(-3)or(bB
[4]and bD>x)))then local bF=aC(bB)if(bF and(bC==(-1)or bC>=(-2)or bD>x))or(not
bF and bB[7])then bs[bt],bt=if bC==(-2)then 0 else-bv,bt+1 br[bt],bs[bt],bx=bB,
bn(bB),true break elseif bF and bC~=(-3)then bB[3]=bD+(-1073741824)elseif bC==(-
2)then bw=true break end end local bF=if bD then bB[6]else bC if bF==nil or bF>
bz then bw=true break end bv+=2 end end end if not bx then br[bt],bt=nil,bt-1 if
bt==0 then P=bp end if bu[7]then local bz=bu[3]if bv==0 or(by and bz<=0 and bz>=
(-2))or(not by and bw)then bi(bu)elseif bz~=(-3)then bu[3]=if by and bu[2]<=x
then bu[2]+(-1073741824)else v end end end end bl,P=bq,bp end end@native local 
function bn(bo,bp,bq,br,bs)local bt,bu,bv,bw,bx,by,bz=P,Q,R,S,X,Y,ae local bA=by
~=Z and ac>0 and aa[by]~=nil local bB,bC,bD,bE,bF,bG,bH=af,ag,ar,au,U,W,bl local
bI,bJ=pcall(bo,bp)if bI then return end if not bH and bl then bl=false table.
clear(bj)end local bK,bL,bM=X,Q,R P,Q,R,S,X,Y,V=bt,bu,bv,bw,bx,by,nil local bN=
if not bA and by~=nil and by~=r then aa[by]else nil if bN~=nil then local bO=aQ(
by,bN)ae=bz if bO then _=by end end ax(if bD then bE else nil)U,W,ar,af,ag=if bD
then bF else U,if bD then bG else false,bD,nil,false if bK~=bx and bK then bf(bK
,bL,bM,bJ,bB==bK)end local bO=bK and bK[3]if bq and bq<64 and bK~=bp and(bO==(-2
)or bO==(-3))and bp[7]then local bP=bO==(-2)if bP then bK[3]=(-3)end af,ag=bB,bC
bI,bJ=pcall(bn,bo,bp,bq+1,br,bs)if bP and bK[3]==(-3)then bK[3]=(-2)end if bI
then return end end af,ag=if bq~=nil then br else bB,if bq~=nil then bs==true
else bC aG()error(bJ,0)end@native local function bo(bp,bq)local br,bs,bt,bu=bp[3
],ag,af,bp[4]ag=bq==true and(bs or(P~=nil and(P[2]==o or P[4]~=false)))af=if bq
then bp else nil local bv=nil if br==(-3)and bp[7]then if bu and not G and P==
nil and X==nil then bp[3],bv=0,bm else if bu and bp[2]>x then bn(bm,bp,1,bt,bs)
end if bp[3]==(-3)then af,ag=bt,bs aG()error(bp.err,0)end end elseif(br==0 and
not bu)or(bu and br==(-1))then bv=bi elseif br==0 or(bu and(br>=(-2)or bp[2]>x))
or(not bu and bp[7])then bv=bm elseif bu then bp[3]=bp[2]+(-1073741824)end if bv
then bn(bv,bp,1,bt,bs)end af,ag=bt,bs aG()end local function bp(bq,br)local bs=
bq[1]if bs~=nil then local bt,bu=(debug.info)(bs,'sl')j(`[Flux] an effect ({bt}:{
bu}) {br} in one flush and was disposed: does it write what it reads?`)a6(bq)end
end@native local function bq(br,...)local bs=(M[br]or 1)+1 if bs>100 then bp(br,
`ran {100} times`)else M[br],K=bs,true aK(br)aw()end end@native local function 
br(bs,bt,bu,bv,bw,bx,by,bz,bA,bB,bC)P,Q,R,S,X,U,W,V=bs,bt,bu,bv,bw,bx,by,bz af,
ag,ar=bA,bB,by or bC~=nil end@native local function bs(bt,bu)if not bu then for
bv=6,bt[4]-2,2 do local bw=bt[bv]if not bw then break end local bx,by=bw[2],bw[3
]if bx and by>y and by~=v and(by~=(-3)or bx>x)and(bw[4]or bw[7])then bm(bw)if
not bt[1]then return true,nil end end end if bt[3]~=0 or not bt[1]then return
true,nil end end local bv,bw,bx,by,bz,bA=P,Q,R,S,X,au local bB,bC,bD,bE,bF=af,ag
,U,W,V local bG,bH,bI=Y,_,ad W=false if bu then U=nil else af,ag=nil,false if bt
[5]then a8(bt,5,nil,false)if not bt[1]then af,ag,W,ar=bB,bC,bE,bE or bA~=nil
return true,nil end end end local bJ=if not bu and bG~=Z then aP(bG,bw,bx,by,bz
==nil or bz==bG,bI,false)else nil bt[3],X=o,bt if not bu then ax(if as then bt.
ctx else nil)ad=if x==o and not aq then v else-1 end ar,Y,_,P,Q,R,S,V=au~=nil,if
bu then Z else bt,nil,bt,6,nil,-1,nil local bK,bL=pcall(bt[1])local bM,bN,bO=Q,R
,_==bt ax(bA)ad,Y=bI,bG if bJ~=nil and aQ(bG,bJ)then bq(bG)end if not bK then _=
bH if not bu then af,ag=bB,bC error(bL,0)end br(bv,bw,bx,by,bz,bD,bE,bF,bB,bC,bA
)if bN then aF(bN,3,bN[2])aZ=bN end bt[1]=nil if bt[5]then a8(bt,5,nil,true)end
return false,bL end if bO or _==nil or bu then _=bH end if bu then br(bv,bw,bx,
by,bz,bD,bE,bF,bB,bC,bA)if not bt[1]or(bM==6 and bN==nil and bt[5]==false)then
bt[1]=nil return true,nil elseif bM==6 and bN==nil then return true,bt end
elseif bO and bt[1]then bq(bt)end local bP=bt[4]if bt[1]and(bu or bM~=bP)then if
not bu then Q,R=bP,nil end a3(bt,4,bP,if bN then bN[1]else bM,bN,true)end if bu
then if bO and bt[1]then aK(bt)aw()end else br(bv,bw,bx,by,bz,bD,bE,nil,bB,bC,bA
)if not bt[1]then ba(bt)end end aG()return true,if bu then bt else nil end
@native local function bt(bu)bs(bu,false)end local bu do@native local function 
bv(bw,bx,by,...)if by then a8(bw,10,bw[1],false)return bw[7]~=nil end local bz=
not bx[2]for bA=3,if bz then bx[1]else 3 do local bB=if bz then bx[bA]else bx
local bC=bB[3]if(bC~=0 and bC~=(-1))or bB[2]==o then return true end end bw[3]=(
-1)return false end@native local function bw(bx,by,bz)if bz then return bv(bx,by
,bz)end local bA=by[2]if bA then local bB=by[3]if(bB==0 or bB==(-1))and bA~=o
then bx[3]=(-1)return false end return true end return bv(bx,by,nil)end@native
local function bx(by,bz,bA)local bB=R Q,R=bA,nil if not aq and by[7]then a3(by,8
,bA,if bB then bB[1]else bz,bB,by[4]~=false)if not by[7]then P=nil return false
end elseif not bg(by,bz,bA,bB)then P=nil return false end if by[3]~=0 then by[3]
=if by[4]~=false then by[2]+(-1073741824)else v end return true end@native local 
function by(bz)local bA,bB=B,C local bC,bD=E,z for bE=3,bz[1]do local bF=bz[bE]
if bF[3]~=0 then bF[3]=0 local bG=bF[2]if bG~=o then if not bF[9]then bF[9],bA[
bG]=bA[bG]or true,bF if bG>bD then bD=bG end end else bC+=1 bB[bC]=bF end end
end E,z=bC,bD end@native function bu()local bz,bA,bB=B,C,ac>0 R,V=nil,nil local
bC=x while bC<=z do local bD=bz[bC]if not bD then local bE=z repeat bC+=1 until
bC>bE or bz[bC]x=bC if bC>bE then break end bD=bz[bC]end local bE=bC+(-
1073741824)y=bE repeat local bF=bD[9]if bF==true then bz[bC],x=false,bC+1 else
bz[bC]=bF end bD[9]=false if bD[3]==0 then if bD[2]~=bC then aH(bD)else local bG
=bD[4]if bG and bD[10]~=false and not bw(bD,bG,bD[10])then bG=nil end if bG then
while true do bD[3]=bE S=-1 P,Q=bD,11 local bH=bD[1]local bI=bD[7](bH)local bJ,
bK=Q,bD[8]if bJ~=bK and not bx(bD,bJ,bK)then break end if bI~=bH and(type(bI)~=
'number'or bI==bI or type(bH)~='number'or bH==bH)then if aq then if bI==q then
bh(bD,bI,bH,bD[4],false,false)break elseif w>0 then a9(bD)end end bD[1]=bI bD[6]
=v if bB and v~=ae then aL(bD,nil,true)end local bL=bD[4]if bL then local bM=bL[
2]if bM then if bL[3]~=0 then if bM==o then if bB and aa[bL]~=nil then aL(bD,bL,
true)else bL[3]=0 local bN=E+1 E,bA[bN]=bN,bL end elseif bM<=x and bL[10]==false
then bC=bM local bN=bz[bM]if bN then bF=bN else bF=true x=bM+1 end bE=bM+(-
1073741824)y=bE bD=bL continue else bL[3]=0 if not bL[9]then bL[9]=bz[bM]or true
bz[bM]=bL if bM>z then z=bM end end end end elseif bB then bb(bL,bD)else by(bL)
end end elseif aq then bh(bD,bI,bH,bD[4],false,false)end break end end end end
local bG=x if bG==bC then bD=bz[bC]if bD~=bF then aJ(bD)end else if bG<bC and bz
[bG]then aJ(bz[bG])end bC=bG break end until false end P,x,y,z=nil,o,(-4),0 end
end local bv do local function bw(bx,...)for by=math.max(D,J+1),bx do local bz=C
[by]if bz[3]==0 and bz[1]then local bA=(N[bz]or 0)+1 if bA>100 then bp(bz,
'kept re-running')else N[bz]=bA end end end J,K=bx,true end@native local 
function bx(by,bz,bA)if bz==bA+2 and not am and by[1]then local bB=by[bA]if not
bB[2]then local bC=bB[4]if bC~=nil then local bD=bC+1 bB[4],bB[bD+5],by[bA+1]=bD
,by,bD else by[bA+1]=0 end by[4]=bz return elseif bB[4]==false then if a_(bB,by)
then by[bA+1],by[4]=3,bz return end else local bC=a1(bB,by)if bC>=0 then by[bA+1
],by[4]=bC,bz return end end P,Y,X,Q,R=nil,Z,by,bA,nil a3(by,4,bA,bz,nil,true)
return end local bB=R P,Y,X,Q,R=nil,Z,by,bA,nil if by[1]then a3(by,4,bA,if bB
then bB[1]else bz,bB,true)end X=nil if not by[1]then ba(by)end end@native local 
function by()while true do if x~=o then bu()end local bz,bA=D,E if bz>bA then
break end I+=1 if I>32 then bw(bA)end R,V,ad=nil,nil,if not aq then v else-1
local bB=C for bC=bz,bA do local bD=bB[bC]D=bC+1 if bD[3]~=0 or not bD[1]then
continue end if bD[5]then Y=Z a8(bD,5,nil,false)if not bD[1]then if x~=o then
break end continue end end local bE=bD[1]bD[3],S,Y,P,Q=o,-1,bD,bD,6 if as and bD
.ctx~=au then local bF=au ax(bD.ctx)ar=bD.ctx~=nil bE()ax(bF)ar=bF~=nil else bE(
)end local bF,bG=Q,bD[4]if _==bD then _=nil if bD[1]then bq(bD)end end if bF~=bG
then bx(bD,bF,bG)end if x~=o then break end end P,Y=nil,Z if D>E then if E>16384
then C,F={},0 elseif D==2 and E==1 then bB[1]=nil else F=math.max(F,E)table.
clear(bB)end D,E,J=1,0,0 if x==o then break end end end end local bz=nil local 
function bA(bB)bz=bB return i(bB)end local function bB(bC)repeat if bl then bl=
false table.clear(bj)end local bD,bE,bF=P or X,bz,Q P,X,bz,V,ar,Y=nil,nil,nil,
nil,false,Z ax(nil)if bD then bf(bD,bF,R,bE)R=nil local bG=bD[2]if(bG==o and bD[
1])or(bG and bG~=(-1)and bD[7]and not bD[4])then j(`[Flux] suppressed effect error:\n{
bC}`)end end local bG bG,bC=(xpcall)(by,bA)until bG bz=nil end local function bC
()table.clear(M)table.clear(N)K=false if L then table.clear(O)L=false end end
local function bD()local bE,bF,bG,bH,bI,bJ=au,P,Q,R,S,X local bK,bL,bM,bN,bO,bP=
af,ag,Y,_,ad,W local bQ=if bM~=Z then aP(bM,bG,bH,bI,bJ==nil or bJ==bM,bO,false)
else nil P,X,W,V,af,ag,ad,Y,_,ar=nil,nil,false,nil,nil,false,-1,Z,nil,false if
bE~=nil then ax(nil)end local bR,bS=(xpcall)(by,bA)local bT,bU=true,nil if not
bR then bT,bU=pcall(bB,bS)end if K then bC()end I=0 local bV=if bQ~=nil then aQ(
bM,bQ)else false ad,P,Q,R,S,X,V,af,ag=bO,bF,bG,bH,bI,bJ,nil,bK,bL ax(bE)Y,_,W,ar
=bM,if bV then bM else bN,bP,bP or bE~=nil G=false if ah~=nil then aG()end if
not bT then error(bU,0)end end local function bE(bF,bG,bH,bI)local bJ,bK=pcall(
bB,bF)Q,R,S,I=bG,bH,bI,0 if K then bC()end G=false if ah~=nil then aG()end if
not bJ then error(bK,0)end end@native function bv()if G or(x==o and D>E)then
return end G=true if P==nil and X==nil and Y==nil and not ar and not ag and af==
nil then local bF,bG,bH=Q,R,S local bI,bJ=(xpcall)(by,bA)if not bI then bE(bJ,bF
,bG,bH)return end Q,R,S,I=bF,bG,bH,0 if K then bC()end G=false if ah~=nil then
aG()end return end bD()end end@native local function bw(bx)local by=bx[2]local
bz=if by==nil then'owned'elseif by==o then 5 else 10 local bA=bx[bz]or{1}bx[bz]=
bA return bA end local bx do@native local function by(bz,...)local bA=if ar then
az()else(P or U)if bA then local bB=bw(bA)local bC=bB[1]+1 bB[1],bB[bC]=bC,bz if
not ar and P==nil and not G and bA[2]==(-1)then V=bB end end if ar and au~=nil
then local bB,bC=au,bz[2]bz.ctx=bB if bC==o then as=true elseif bC and bC~=(-1)
then local bD=bz[7]bz[7]=function(bE)local bF,bG=au,ar ax(bB)ar=true local bH=
bD(bE)ax(bF)ar=bG return bH end end end end@native function bx(bz)local bA=V if
bA then local bB=bA[1]+1 bA[1],bA[bB]=bB,bz elseif ar or P or U then by(bz)end
end end local by do local bz,bA=0,0@native local function bB(bC,bD,bE,bF,bG,...)
if bF then if bz~=bE then bz=bE for bH=if bD[2]==o then 6 else 11,bF[1]-2,2 do
bD[bH][5]=bE end for bH=3,bF[2]do bF[bH][5]=bE end if bC[5]==bE then return
false end end bC[5]=bE local bH=bF[2]+1 bF[2],bF[bH]=bH,bC return true end local
bH=bA if bz~=bE then bz,bH=bE,if bG<11 or bD[2]==o then 6 else 11 end if bH<bG
then for bI=bH,bG-2,2 do bD[bI][5]=bE end if bC[5]==bE then bA=bG return false
end end bC[5],bA,Q=bE,bG,2 local bI=aZ if bI then aZ,bI[1],bI[2],bI[3],R=nil,bG,
3,bC,bI else R={bG,3,bC}end return true end@native function by(bC)local bD=P if
bC[4]==nil then return false elseif bC==bD then if bC[4]or ag then error(u,0)end
return false end local bE=Q if bE~=2 and bD[bE]==nil and(bE==6 or bE==11)then bD
[bE],bD[bE+1],Q=bC,0,bE+2 return true end local bF=S if bF<=0 then bF=T+1 T,S=bF
,bF end local bG=R if not bG and bD[bE]==nil then local bH=bA if bz~=bF then bz,
bH=bF,if bE<11 or bD[2]==o then 6 else 11 end if bH<bE then for bI=bH,bE-2,2 do
bD[bI][5]=bF end if bC[5]==bF then bA=bE bD[bE]=false bD[bE]=nil return false
end end bC[5],bD[bE],bD[bE+1],Q,bA=bF,bC,0,bE+2,bE+2 return true end return bB(
bC,bD,bF,bG,bE)end end@native local function bz(bA,bB,...)local bC=bB==1 if bB==
2 then local bD,bE=P,Q if(bE==11 or bE==6)and bA[4]~=nil and bA~=bD and bD[bE]==
nil then bD[bE],bD[bE+1],Q,bC=bA,0,bE+2,true else bC=by(bA)end end if bA[3]>y
and bA[3]~=v then bo(bA,bC)end return bA[1]end@native local function bA(bB,bC)if
bC==o then if bB[1]and(bB[3]==0 or x~=o)then bn(bt,bB)end return nil elseif bC~=
(-1)and bB[3]>y and bB[3]~=v then bo(bB)end return bB[1]end@native local 
function bB(bC)local bD=P if bD then local bE=Q if bD[bE]==bC then Q=bE+2 return
bC[1]elseif bC[5]~=S then by(bC)end end return bC[1]end@native local function bC
(bD)local bE=P if bE then local bF=Q if bE[bF]==bD then Q=bF+2 local bG=bD[3]
return if bG<=y or bG==v then bD[1]else(bz(bD,1))elseif bD[5]~=S then return(bz(
bD,2))end end local bF=bD[3]return if bF<=y or bF==v then bD[1]else(bz(bD,0))end
@native local function bD(bE)local bF=bE[2]return if bF==nil then bB(bE)elseif
bF~=o and bF~=(-1)then bC(bE)else bA(bE,bF)end@native local function bE(bF)
return if bF[2]then bA(bF,bF[2])else bF[1]end@native local function bF(bG,bH,bI)
local bJ=P if bJ==nil then return bG(bH,bI)end P=nil local bK,bL=pcall(bG,bH,bI)
P=bJ if not bK then error(bL,0)end return bL end@native local function bG(bH,bI,
bJ)if not bJ then local bK=bH[1]if ap and bH.equals then if bF(bH.equals,bK,bI)
then return bI end elseif bK==bI or(type(bI)=='number'and bI~=bI and type(bK)==
'number'and bK~=bK)then return bI end end local bK=bH[4]if not bK then return bI
end local bL=v+1 bH[1],v,bH[3]=bI,bL,bL if not P and not Y then if bK>0 then
local bM,bN=B,C if bK==1 then local bO=bH[6]if bO[3]~=0 then local bP=bO[2]bO[3]
=0 if bP==o then local bQ=E+1 E,bN[bQ]=bQ,bO elseif not bO[9]then bO[9],bM[bP]=
bM[bP]or true,bO if bP<x then x,y=bP,bP+(-1073741824)end if bP>z then z=bP end
end end else local bO,bP,bQ=E,x,z for bR=6,bK+5 do local bS=bH[bR]if bS[3]~=0
then bS[3]=0 local bT=bS[2]if bT==o then bO+=1 bN[bO]=bS elseif not bS[9]then bS
[9],bM[bT]=bM[bT]or true,bS if bT<bP then bP=bT end if bT>bQ then bQ=bT end end
end end E,z=bO,bQ if bP<x then x,y=bP,bP+(-1073741824)end end if H~=nil and not
G then(H)()end end return bI end if bK>0 then aN(bH,bK)if H~=nil and not G then(
H)()end end aO(bH)return bI end@native local function bH(bI,bJ,bK)local bL=bI[2]
if bL==nil then return bG(bI,bJ,bK)elseif bL~=o and bL~=(-1)then error(
'cannot write to a read-only computed node',3)end return bJ end@native local 
function bI(bJ)local bK=bJ[2]if bK==nil then bG(bJ,bJ[1],true)elseif bK~=o and
bK~=(-1)then error('cannot update a read-only computed node',3)end aw()end local 
function bJ(bK,bL)if aA(bK)then a5({bL},nil,true,'onDestroy')elseif bK.destroys
then table.insert(bK.destroys,bL)else bK.destroys,aj,an={bL},aj+1,true end end
local function bK(bL,bM,bN)if aA(bL)then return nil end local bO=bL.hooks or{[3]
=ay(bL)}if bL.hooks==nil then bL.hooks,ai,am=bO,ai+1,true end local bP=bO[bM]bO[
bM]=if bP then function()bP()bN()end else bN return bO end local bL local bM,bN,
bO=(function()local bM local function bN(bO,bP)local bQ=getmetatable(bO)if bP
and(bQ==nil or type(bQ)~='table'or bQ.__type~=bM)then return bO end local bR=if
bQ~=nil and bQ~=bM then bQ.__refresh else nil if bR~=nil then bR(bO)end return
bD(rawget(bO,1))end@native local function bO(bP,bQ)if bQ~=nil then if type(bQ)~=
'function'then error(`node:update expected a function or nil, got {h(bQ)}`,2)end
local bR=bP:peek()bP:set(if P~=nil then bL(bQ,bR)else bQ(bR))else bI(rawget(bP,1
))end return bP end bM={__call=function(bP,bQ,bR)local bS=rawget(bP,1)return if
bQ==nil and not bR then bD(bS)else bH(bS,bQ,bR)end,__tostring=function(bP)return
tostring(bN(bP,false))end,__unm=function(bP)return-bN(bP,false)end,__lt=function
(bP,bQ)return bN(bP,false)<bN(bQ,false)end,__le=function(bP,bQ)return bN(bP,
false)<=bN(bQ,false)end,__concat=function(bP,bQ)return bN(bP,true)..bN(bQ,true)
end,__add=function(bP,bQ)return bN(bP,true)+bN(bQ,true)end,__sub=function(bP,bQ)
return bN(bP,true)-bN(bQ,true)end,__mul=function(bP,bQ)return bN(bP,true)*bN(bQ,
true)end,__div=function(bP,bQ)return bN(bP,true)/bN(bQ,true)end,__idiv=function(
bP,bQ)return bN(bP,true)//bN(bQ,true)end,__mod=function(bP,bQ)return bN(bP,true)
%bN(bQ,true)end,__pow=function(bP,bQ)return bN(bP,true)^bN(bQ,true)end,peek=
function(bP)return bE(rawget(bP,1))end,get=function(bP)return bD(rawget(bP,1))
end,set=function(bP,bQ,bR)return bH(rawget(bP,1),bQ,bR)end,update=bO,Destroy=
function(bP)a6(rawget(bP,1))end,onDestroy=function(bP,bQ)bJ(rawget(bP,1),bQ)end,
onObserved=function(bP,bQ)bK(rawget(bP,1),1,bQ)end,onUnobserved=function(bP,bQ)
bK(rawget(bP,1),2,bQ)end}bM.__type,bM.__index=bM,bM local function bP(bQ,bR)
local bS=table.clone(bM)if bR then bS.set,bS.update=nil,nil end for bT,bU in bQ
do bS[bT]=bU end bS.__index=bS return table.freeze(bS)end@native local function 
bQ(bR,bS,bT)return bG(rawget(bR,1),bS,bT)end@native local function bR(bS)return
rawget(bS,1)[1]end@native local function bS(bT)local bU=rawget(bT,1)local bV=P
if bV then local bW=Q if bV[bW]==bU then Q=bW+2 return bU[1]elseif bU[5]~=S then
by(bU)end end return bU[1]end@native local function bT(bU,bV,bW)local bX=rawget(
bU,1)if bV==nil and not bW then local bY=P if bY then local bZ=Q if bY[bZ]==bX
then Q=bZ+2 return bX[1]elseif bX[5]~=S then by(bX)end end return bX[1]end
return bG(bX,bV,bW)end@native local function bU(bV)local bW=rawget(bV,1)if bW[3]
>y and bW[3]~=v then bo(bW)end return bW[1]end@native local function bV(bW)local
bX=rawget(bW,1)local bY=P if bY then local bZ=Q if bY[bZ]==bX then Q=bZ+2 local
b_=bX[3]return if b_<=y or b_==v then bX[1]else(bz(bX,1))elseif bX[5]~=S then
return(bz(bX,2))end end local bZ=bX[3]return if bZ<=y or bZ==v then bX[1]else(
bz(bX,0))end@native local function bW(bX,bY,bZ)if bY~=nil or bZ then error(
'cannot write to a read-only computed node',2)end local b_=rawget(bX,1)local b0=
P if b0 then local b1=Q if b0[b1]==b_ then Q=b1+2 local b2=b_[3]return if b2<=y
or b2==v then b_[1]else(bz(b_,1))elseif b_[5]~=S then return(bz(b_,2))end end
local b1=b_[3]return if b1<=y or b1==v then b_[1]else(bz(b_,0))end local bX=bP({
__call=bT,peek=bR,get=bS,set=bQ},false)local bY=bP({__call=bW,peek=bU,get=bV},
true)l(bM,bM.Destroy)l(bX,bM.Destroy)l(bY,bM.Destroy)return bM,bX,bY end)()
@native local function bP()local bQ,bR,bS,bT=P,U,W,X P,V=nil,nil if bQ then if
bT==nil and bQ~=Y then X=bQ end if not bS then U,W,ar=bQ,true,true end end
return bQ,bR,bS,bT end@native local function bQ(bR)local bS=az()if not bS then
error('cannot cleanup outside a reactive owner',2)elseif type(bR)~='function'and
not m(bR)then error(`cannot cleanup given object: {typeof(bR)}`,2)end ao=true
local bT=bw(bS)if bT.fns then table.insert(bT.fns,bR)else bT.fns={bR}end end
local bR=setmetatable({},{__mode='kv'})@native local function bS()local bT,bU=
az(),au if bT~=nil and bT.ctx~=bU then local bV=if bU~=nil then(bU.tokens or
setmetatable({},{__mode='kv'}))else bR if bU~=nil then bU.tokens=bV end local bW
=bV[bT]or{[2]=p,owner=bT,ctx=bU}bV[bT]=bW return bW end return bT end g.
_internal.setOwnerHooks(bS,bQ)@native local function bT(bU,bV,bW,bX,bY,bZ,b_)if
bU then P,U,W,X,V=bV,bW,bX,bZ,b_ ax(bY)ar=bX or bY~=nil end end local function 
bU(bV,bW,bX,bY,bZ,b_,b0,b1,b2,b3,...)bT(true,bV,bW,bX,bY,bZ,b_)if b2 then a6(b2)
elseif b1 and aA(b1)then ba(b1)end if not b3 then local b4=...error(if b0 and
type(b4)=='string'then`error while running {b0}():\n{b4}`else b4,0)end return...
end@native function bL(bV,...)if type(bV)~='function'then error(
'Flux.untrack expects a function',2)end local bW,bX,bY,bZ=bP()return bU(bW,bX,bY
,au,bZ,nil,'untrack',nil,nil,(xpcall)(bV,i,...))end local function bV(bW,bX,bY,
...)al,aq,bW.equals=al+1,true,bY local bZ=false bW[7]=function(b_)local b0=bX(b_
)if bZ then local b1,b2=P,X P,X=nil,bW local b3,b4=pcall(bY,b_,b0)P,X=b1,b2 if
not b3 then error(b4,0)elseif b4 then return if type(b_)=='number'and b_~=b_
then q else b_ end else bZ=true end if aB(b0,b_)and bW[7]~=nil then at=bW end
return b0 end end@native local function bW(bX,bY)local bZ={bX,nil,0,0,0}@native
local function b_()local b0=P if b0 then local b1=Q if b0[b1]==bZ then Q=b1+2
return bZ[1]elseif bZ[5]~=S then by(bZ)end end return bZ[1]end if bY then local
b0=bY return b_,@native function(b1,b2)return if not b2 and bF(b0,bZ[1],b1)then
b1 else bG(bZ,b1,true)end end return b_,@native function(b0,b1)return bG(bZ,b0,
b1)end end@native local function bX(bY)local bZ={bY,o,0,6,false,nil,nil}local b_
=V if b_ then local b0=b_[1]+1 b_[1],b_[b0]=b0,bZ elseif ar or P or U then bx(bZ
)else j(
[[[Flux] Flux.createEffect called outside an owning scope; it will run forever and cannot be disposed]]
)end local b0=E+1 E,C[b0]=b0,bZ if H~=nil and not G and x==o and b0==D then(H)()
end end@native local function bY(bZ)local b_={nil,(-1),o,true,false,false,true,
false,false,false}bx(b_)local b0=setmetatable({b_},bM)local b1,b2,b3,b4,b5,b6=P,
U,W,Q,R,X if b6==nil and b1~=nil and b1~=Y then X=b1 end P,U,W,V=nil,b_,false,
nil local b7,b8=xpcall(bZ,i,b0)P,U,W,Q,R,X,V,ar=b1,b2,b3,b4,b5,b6,nil,b3 or au~=
nil if b_[7]==false then ba(b_)end if not b7 then a6(b_)error(if type(b8)==
'string'then`error while running scope():\n{b8}`else b8,0)end return b0,b8 end
@native local function bZ(b_,b0)local b1={nil,1,0,false,0,0,b_,11,false,false,
nil,nil}if b0 then bV(b1,b_,b0)end bx(b1)return b1 end@native local function b_(
b0,b1)local b2={b0,nil,0,0,0}if b1 then b2.equals,ak,ap=b1,ak+1,true end return
setmetatable({b2},bN)end@native local function b0(b1,b2)return setmetatable({bZ(
b1,b2)},bO)end f.create({computed=b0,signal=b_,onDestroy=bJ,warn=j,runProtected=
function(b1)local b2,b3,b4,b5,b6=P,U,W,au,X local b7,b8=pcall(b1)if b7 then
return true,b8,b2 end bT(true,b2,b3,b4,b5,b6,nil)if b2 and b2[10]then a8(b2,10,
b2[1],false)end return false,b8,if b2 and b2[7]~=nil then b2 else nil end,
recover=function(b1,b2,b3,b4)local b5,b6,b7=P,U,W P,V,U,W,ar=nil,nil,b1,true,
true local b8,b9=pcall(b2,b3,b4)P,V,U,W,ar=b5,nil,b6,b7,b7 or au~=nil if not b8
then error(b9,0)end return b9 end})return{scope=bY,createSignal=bW,createEffect=
bX,flush=bv}end function a.f()local aa=a.cache.f if not aa then aa={c=b()}a.
cache.f=aa end return aa.c end end end local aa=a.f()return{scope=aa.scope,
createSignal=aa.createSignal,createEffect=aa.createEffect,flush=aa.flush}