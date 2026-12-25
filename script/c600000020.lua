--Tiki Graveyard
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	aux.AddSkillProcedure(c,3,false,nil,nil)
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_STARTUP)
	e1:SetCountLimit(1)
	e1:SetRange(0x5f)
	e1:SetLabel(0)
	e1:SetOperation(s.flipop)
	c:RegisterEffect(e1)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	local c=e:GetHandler()
	
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	Duel.RegisterEffect(e1,tp)

	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_SEND_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	e2:SetCountLimit(1)
	Duel.RegisterEffect(e2,tp)
	local g=Group.CreateGroup()
	g:KeepAlive()
	e2:SetLabelObject(g)
end

function s.repfilter(c,tp)
	return c:IsOriginalType(TYPE_TRAP) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup()
		and c:IsReason(REASON_DESTROY) and c:GetDestination()==LOCATION_GRAVE
		and c:GetReasonPlayer()==1-tp and c:GetOwner()==tp and c:IsCanTurnSet()
end

function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local count=eg:FilterCount(s.repfilter,e:GetHandler(),tp)
		return count>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>=count
	end
	if Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_CARD,1-tp,id)
		local replcg=e:GetLabelObject()
		replcg:Clear()
		local g=eg:Filter(s.repfilter,e:GetHandler(),tp)
		
		if #g>0 then local tc=g:Select(tp,0,1,true) end
		
		if tc then 
			Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
			Duel.ChangePosition(tc,POS_FACEDOWN)
			Duel.RaiseEvent(tc,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
		end

		--for tc in g:Iter() do
		--	Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		--end
		--Duel.ChangePosition(g,POS_FACEDOWN)
		--Duel.RaiseEvent(g,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
		replcg:Merge(g)
		return true
	end
	return false
end

function s.repval(e,c)
	return e:GetLabelObject():IsContains(c)
end

function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not se:GetHandler():IsTrapCard()
end