--Fake ID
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
	--Here those are if turn player can activate a skill, they haven't used this effect this turn, 
	--and if they have enough cards in deck to mill
	return aux.CanActivateSkill(tp)
		and not (Duel.GetFlagEffect(tp,id)>1)
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	
	local c=e:GetHandler()
	--Have user target exactly 1 card that passes the filter, and store it as tc
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()

	local op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1))
	--If there is a targeted card
	if tc then
		if op==0 then tc:UpdateLevel(1) end
		if op==1 then tc:UpdateLevel(-1) end
	end
end

function s.filter(c)
	return c:IsFaceup() and c:HasLevel()
end