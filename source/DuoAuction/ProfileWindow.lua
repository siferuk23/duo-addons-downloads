local _,A=...
local P=A.gearProfiles
local U=A.ui
local panel
local function create()
    local f=CreateFrame("Frame",nil,A.panel)
    f:SetAllPoints(A.panel) f:SetFrameLevel(A.panel:GetFrameLevel()+25)
    f:EnableMouse(true) U.skin(f,"Window") f:Hide()
    U.label(f,24,20,480,20,"LEFT","Gear scoring  /  Custom weights",U.mint)
    local function words(x,y,w,h,str,color)
        local t=U.label(f,x,y,w,12,"LEFT",str,color or U.muted)
        t:SetWordWrap(true) t:SetHeight(h)
        return t
    end
    U.btn(f,538,13,28,30,"X",function() f:Hide() end)
    words(24,55,536,44,"Paste a Pawn v1 scale from your Forever simulation or Pawn. No Pawn addon or FLB required for imported weights. Choose the matching spec, level and units.")
    local spec,unit,selected
    local class
    local current=words(24,108,536,36,"",U.mint)
    U.label(f,24,150,230,12,"LEFT","SPEC")
    local specBtn=U.btn(f,24,166,230,30,"",function()
        local all=P.specs[class] or {}
        for i,s in ipairs(all) do if s==spec then spec=all[i%#all+1] break end end
        f.specBtn.txt:SetText(A.specName(spec))
    end)
    f.specBtn=specBtn
    U.label(f,268,150,110,12,"LEFT","LEVEL")
    local level=U.input(268,166,110,2,f)
    U.label(f,24,209,534,12,"LEFT","RATING WEIGHT UNITS")
    local rating,percent
    local function setUnit(v)
        unit=v U.active(rating,v=="rating") U.active(percent,v=="percent")
    end
    rating=U.btn(f,24,226,260,32,"Per rating point (raw sim)",function() setUnit("rating") end)
    percent=U.btn(f,296,226,264,32,"Per 1% (converted scale)",function() setUnit("percent") end)
    words(24,265,536,30,"Confirm your source units; the wrong choice can drastically skew ratings. The scale name comes from the pasted string.")
    local sc=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate")
    U.at(sc,24,302,512,133) U.skin(sc,"Pill",.14,.2,.27)
    local edit=CreateFrame("EditBox",nil,sc) edit:SetMultiLine(true) edit:SetAutoFocus(false)
    edit:SetFont(STANDARD_TEXT_FONT,13,"") edit:SetWidth(492) edit:SetHeight(129) edit:SetMaxLetters(12000)
    edit:SetTextInsets(8,8,6,6) edit:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    sc:SetScrollChild(edit)
    local status=words(24,444,536,64,"",U.amber)
    local saved=U.label(f,24,554,536,12,"LEFT","")
    local function update()
        local p=P.list()[selected or 0]
        local active=P.active()
        current:SetText(active and ("ACTIVE: Pawn / "..active.name.." / Lv "..active.level) or "ACTIVE: Forever Leveling BiS (if installed)")
        saved:SetText(p and ("Saved "..selected.."/"..#P.list().."  •  "..p.name.."  •  Lv "..p.level) or "No saved custom profiles yet")
    end
    local function loadSelected()
        local p=P.list()[selected or 0]
        if p then
            spec=p.spec level:SetText(tostring(p.level)) edit:SetText(p.raw) setUnit(p.unit)
            specBtn.txt:SetText(A.specName(spec))
            status:SetText("Selected saved profile. Use it, or edit the scale and import.")
        end
        update()
    end
    U.btn(f,24,512,260,32,"Import and use",function()
        if A.busy() or A.pending then status:SetText("Finish the current scan or purchase first.") return end
        local n=tonumber(level:GetText())
        local i,p=P.save(edit:GetText(),unit,class,spec,n)
        if not i then status:SetText(p) return end
        selected=i edit:ClearFocus() level:ClearFocus()
        local ok,err=P.activate(i)
        status:SetText(ok and ("Imported "..p.count.." supported weights. Matching cached listings can now be rescored.") or err)
        update()
    end)
    U.btn(f,296,512,264,32,"Use Forever Leveling BiS",function()
        local ok,err=P.activate(nil) status:SetText(ok and "FLB selected. Your imported profiles are retained." or err) update()
    end)
    U.btn(f,24,577,52,30,"Prev",function() local n=#P.list() if n>0 then selected=((selected or 1)-2)%n+1 loadSelected() end end)
    U.btn(f,84,577,52,30,"Next",function() local n=#P.list() if n>0 then selected=(selected or 0)%n+1 loadSelected() end end)
    U.btn(f,146,577,198,30,"Use selected profile",function()
        if not selected then status:SetText("Import a profile first.") return end
        local ok,err=P.activate(selected) status:SetText(ok and "Saved scale selected." or err) update()
    end)
    U.btn(f,354,577,206,30,"New / clear input",function()
        edit:SetText("") level:SetText(tostring(A.playerLevel())) setUnit(nil)
        status:SetText("Paste a new scale. Existing saved profiles are retained.")
    end)
    words(24,621,536,44,"Linear gear estimates only. Stat caps, set bonuses, sockets, proc effects and encounters are not fully modeled. Unsupported non-zero weights are rejected.")
    f:SetScript("OnHide",function() edit:ClearFocus() level:ClearFocus() end)
    f.open=function()
        class=select(2,UnitClass("player"))
        local api=A.api()
        local s=api and api.GetSpec and api.GetSpec()
        spec=P.validSpec(class,s) and s or (P.specs[class] or {})[1]
        if not spec then return A.say("No supported class.",true) end
        specBtn.txt:SetText(A.specName(spec))
        level:SetText(tostring(A.playerLevel())) edit:SetText("") setUnit(nil)
        status:SetText("Choose units before importing. Select the scale's actual level and spec.")
        selected=A.db.pawnActive or (#P.list()>0 and 1 or nil)
        if selected then loadSelected() else update() end
        f:Show()
    end
    return f
end
function A.openProfiles()
    if not panel then panel=create() end
    panel.open()
end
