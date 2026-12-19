from pathlib import Path
from struct import unpack
from lupa import LuaRuntime

SOURCE = (Path(__file__).resolve().parents[1] / "MoonWeaverForever" / "MoonWeaverForever.lua").read_text(encoding="utf-8")
MOCK = r'''
now=1000000; messages={}; timers={}; frames={}; felcloth=0; cooldown=nil; learned=true; recipeIDs={18560}; linked=false; guild=false; changing=false
function time() return now end
function print(s) table.insert(messages,s) end
function soundnoop() end
PlaySound=soundnoop; SOUNDKIT={RAID_WARNING=1}
UIParent={}; UIErrorsFrame={AddMessage=function() end}; GameTooltip={SetOwner=function() end, AddLine=function() end, Show=function() end, Hide=function() end}
function CreateFrame(kind,name)
 local f={scripts={},shown=false}
 function f:SetScript(k,v) self.scripts[k]=v end
 function f:RegisterEvent() end
 function f:CreateFontString() return {SetPoint=function() end,SetText=function() end} end
 function f:Show() self.shown=true end
 function f:Hide() self.shown=false end
 function f:GetPoint() return 'CENTER',nil,'CENTER',0,-180 end
 setmetatable(f,{__index=function() return function() end end})
 table.insert(frames,f); if name then _G[name]=f end; return f
end
C_Timer={After=function(_,f) table.insert(timers,f) end}
function flush() local pending=timers; timers={}; for _,f in ipairs(pending) do f() end end
C_Item={GetItemCount=function() return felcloth end}
C_TradeSkillUI={GetAllRecipeIDs=function() return recipeIDs end, GetRecipeInfo=function() return {learned=learned} end, GetRecipeCooldown=function() return cooldown end, IsDataSourceChanging=function() return changing end, IsTradeSkillLinked=function() return linked end, IsTradeSkillGuild=function() return guild end}
function fire(event,...) frames[1].scripts.OnEvent(frames[1],event,...) end
function tick(seconds) now=now+seconds; frames[1].scripts.OnUpdate(frames[1],5) end
SlashCmdList={}; function UnitFactionGroup() return faction or 'Alliance' end
function vector(x,y) return {GetXY=function() return x,y end} end
CreateVector2D=vector
C_Map={GetBestMapForUnit=function() return 1440 end, GetPlayerMapPosition=function() return vector(.601,.728) end,
 GetWorldPosFromMapPos=function(map,p) return 1,vector(map*1000+select(1,p:GetXY()), select(2,p:GetXY())) end,
 CanSetUserWaypointOnMap=function() return true end, SetUserWaypoint=function(point) selected=point; return true end}
UiMapPoint={CreateFromCoordinates=function(map,x,y) return {map=map,x=x,y=y} end}
C_SuperTrack={SetSuperTrackedUserWaypoint=function() end}
'''

def setup(saved=None, initial_felcloth=0):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute(MOCK)
    lua.globals().felcloth = initial_felcloth
    if saved is not None:
        lua.execute('MoonWeaverDB=' + saved)
    lua.execute(SOURCE)
    lua.execute('fire("ADDON_LOADED","MoonWeaverForever"); flush()')
    return lua

def run():
    addon = Path(__file__).resolve().parents[1] / "MoonWeaverForever"
    toc = (addon / "MoonWeaverForever.toc").read_text(encoding="utf-8-sig")
    assert "## IconTexture: Interface\\AddOns\\MoonWeaverForever\\Icon.png" in toc
    icon = (addon / "Icon.png").read_bytes()
    assert icon[:8] == b"\x89PNG\r\n\x1a\n" and unpack(">II", icon[16:24]) == (256, 256)
    a=setup()
    a.execute('SlashCmdList.MOONWEAVER("")')
    assert 'MoonWeaver Forever loaded.' in a.globals().messages[1]
    assert 'Open Tailoring' in a.globals().messages[2]
    assert a.globals().MoonWeaverDB.setupMessageShown
    assert not a.globals().MoonWeaverForeverButton.shown
    a.execute('cooldown=7200; fire("TRADE_SKILL_SHOW"); flush()')
    assert a.globals().MoonWeaverDB.readyAt == 1007200
    a.execute('tick(3600)')
    assert any('get 2 more' in msg for _,msg in a.globals().messages.items())
    n=len(a.globals().messages); a.execute('tick(5)'); assert len(a.globals().messages)==n
    a.execute('tick(3595)'); assert a.globals().MoonWeaverForeverButton.shown
    a.execute('fire("UNIT_SPELLCAST_SUCCEEDED","player","cast",18560)')
    assert not a.globals().MoonWeaverForeverButton.shown
    assert a.globals().MoonWeaverDB.readyAt == a.globals().now + 342000
    a.execute('cooldown=nil; flush()')
    assert a.globals().MoonWeaverDB.readyAt == a.globals().now + 342000
    a.execute('cooldown=341950; tick(20); fire("TRADE_SKILL_LIST_UPDATE"); flush()')
    assert a.globals().MoonWeaverDB.readyAt == a.globals().now + 341950
    b=setup('{known=true,readyAt=1001800}', initial_felcloth=2); b.execute('tick(5)')
    assert not any('get 2 more' in msg for _,msg in b.globals().messages.items())
    b.execute('felcloth=1; tick(5)')
    assert any('get 1 more' in msg for _,msg in b.globals().messages.items())
    c=setup('{known=true,readyAt=1006000}'); c.execute('linked=true; cooldown=nil; fire("TRADE_SKILL_SHOW"); flush()')
    assert c.globals().MoonWeaverDB.readyAt == 1006000
    c.execute('linked=false; fire("TRADE_SKILL_CLOSE"); fire("TRADE_SKILL_LIST_UPDATE"); flush()')
    assert c.globals().MoonWeaverDB.readyAt == 1006000
    c.execute('SlashCmdList.MOONWEAVER("well")')
    assert c.globals().selected.map == 1440
    h=setup(); h.execute('faction="Horde"; C_Map.GetBestMapForUnit=function() return 1444 end; C_Map.GetPlayerMapPosition=function() return vector(.896,.463) end; SlashCmdList.MOONWEAVER("well")')
    assert h.globals().selected.map == 1444 and abs(h.globals().selected.x - .896) < .00001
    h.execute('C_Map.GetBestMapForUnit=function() return 1440 end; C_Map.GetPlayerMapPosition=function() return vector(.592,.599) end; SlashCmdList.MOONWEAVER("well")')
    assert not (h.globals().selected.map == 1440 and abs(h.globals().selected.x - .592) < .00001)
    h.execute('C_Map.GetPlayerMapPosition=function() return vector(.536,.461) end; SlashCmdList.MOONWEAVER("well")')
    assert h.globals().selected.map == 1440 and abs(h.globals().selected.x - .536) < .00001
    e=setup('{known=true,readyAt=1006000}'); e.execute('cooldown=nil; fire("TRADE_SKILL_SHOW"); flush()')
    assert e.globals().MoonWeaverDB.readyAt == 1006000
    e.execute('cooldown=0; fire("TRADE_SKILL_LIST_UPDATE"); flush()'); assert e.globals().MoonWeaverDB.readyAt == 1006000
    f=setup('{known=true,readyAt=1006000}'); f.execute('changing=true; cooldown=500; fire("TRADE_SKILL_SHOW"); flush()')
    assert f.globals().MoonWeaverDB.readyAt == 1006000
    f.execute('changing=false; fire("TRADE_SKILL_DATA_SOURCE_CHANGED"); flush()'); assert f.globals().MoonWeaverDB.readyAt == 1000500
    g=setup(); g.execute('cooldown=nil; fire("TRADE_SKILL_SHOW"); flush()'); assert g.globals().MoonWeaverForeverButton.shown
    j=setup(); j.execute('issecretvalue=function() return true end; fire("UNIT_SPELLCAST_SUCCEEDED","player","cast",18560)')
    assert j.globals().MoonWeaverDB.known is None
    k=setup(); k.execute('C_Map.CanSetUserWaypointOnMap=function(id) return id ~= 1440 end; SlashCmdList.MOONWEAVER("well")')
    assert k.globals().selected.map != 1440
    t=setup('{known=true,readyAt=1010000}', initial_felcloth=2)
    t.execute('SlashCmdList.MOONWEAVER("test")')
    assert t.globals().MoonWeaverDB.readyAt == 1010000
    assert any('TEST:' in msg and 'get 2 more' in msg for _,msg in t.globals().messages.items())
    t.execute('tick(15)'); assert t.globals().MoonWeaverForeverButton.shown
    assert any('TEST: Mooncloth cooldown ready' in msg for _,msg in t.globals().messages.items())
    t.execute('tick(10)'); assert not t.globals().MoonWeaverForeverButton.shown
    assert t.globals().MoonWeaverDB.readyAt == 1010000
    u=setup('{known=true,readyAt=1010000}'); u.execute('SlashCmdList.MOONWEAVER("test"); fire("UNIT_SPELLCAST_SUCCEEDED","player","cast",18560)')
    assert u.globals().MoonWeaverDB.readyAt == u.globals().now + 342000
    returning=setup('{setupMessageShown=true,known=true,readyAt=1010000}')
    assert not any('MoonWeaver Forever loaded.' in msg for _,msg in returning.globals().messages.items())
    assert returning.globals().MoonWeaverDB.readyAt == 1010000
    d=setup('{known=true,readyAt=0,provisional=true}'); assert d.globals().MoonWeaverDB.known is None
    print('MoonWeaver: all behavioral tests passed')

if __name__ == '__main__': run()
