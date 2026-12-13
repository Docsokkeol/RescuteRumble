--Arms Swap
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill procedure
	aux.AddSkillProcedure(c,1,false,s.flipcon,s.flipop)
end

--Function to determine if the skill can be flipped
function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	--Return activation condition, 
	--Here those are if turn player can activate a skill, they haven't used this effect this turn, and if at least 1 card on board passes the filter 
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
		--and Duel.IsExistingMatchingCard(s.efilter,tp,LOCATION_SZONE,0,1,nil)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	
	--Select equip on board
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.efilter,tp,LOCATION_SZONE,0,1,1,nil):GetFirst()
	--Get the monster
	local em=tc:GetEquipTarget()
	--Select equip in grave
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local gc=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,nil,em):GetFirst()

	if Duel.SendtoGrave(tc,REASON_EFFECT)==1 then
		Duel.Equip(tp,gc,em)
	end
end


function s.gyfilter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end

function s.efilter(c)
	if not c:IsEquipCard() then return false end
	local ec=c:GetEquipTarget()
	return Duel.IsExistingMatchingCard(s.gyfilter,c:GetControler(),LOCATION_HAND|LOCATION_GRAVE,0,1,nil,ec)
end
