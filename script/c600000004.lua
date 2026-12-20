--Pocket Scale
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill and Pendulum procedures
	aux.AddSkillProcedure(c,2,true,s.flipcon,s.flipop)
	Pendulum.AddProcedure(c,false)
end

--Function to determine if the skill can be flipped
function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	--Check once per duel clause
	if Duel.GetFlagEffect(ep,id)>0 then return end
	--Return activation condition, here those are if turn player can activate a skill, and if turn player has an open pend zone
	return aux.CanActivateSkill(tp) and Duel.CheckPendulumZones(tp)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per duel flag
	Duel.RegisterFlagEffect(ep,id,0,0,0)
	--Save the card handler
	local c=e:GetHandler()
	--Create variable to store the number options
	local t={}
	local p=1 --to store array position
	--Fill array with the number options
	for i=0,13 do
		t[p]=i
		p=p+1
	end
	--Ask tp to choose a number, and store it
	local scalenum=Duel.AnnounceNumber(tp,table.unpack(t))
	--Move to the pendulum zone
	Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	--Remove from skill zone
	Duel.Hint(HINT_SKILL_REMOVE,tp,c:GetOriginalCode())
	--Create effect to change left scale to the selected scalenum
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CHANGE_LSCALE)
	e1:SetValue(scalenum)
	c:RegisterEffect(e1)
	--Create effect to change right scale to the selected scalenum, can just mostly clone e1
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CHANGE_RSCALE)
	c:RegisterEffect(e2)
	
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetRange(LOCATION_PZONE)
	e3:SetTargetRange(LOCATION_PZONE, 0)
	e3:SetTarget(function(e,c) return c:IsFaceup() and c:IsCode(id) end)
	e3:SetValue(function(e,te) return te:GetOwner()~=e:GetOwner() end)
	c:RegisterEffect(e3)
end