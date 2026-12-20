--No Place Like Home
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill procedure
	aux.AddSkillProcedure(c,2,true,s.flipcon,s.flipop)
end

--Function to determine if the skill can be flipped
function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	--Check once per duel clause
	if Duel.GetFlagEffect(ep,id)>0 then return end
	--Return activation condition, here those are if turn player can activate a skill, if they have a legal target, and a free field zone
	return aux.CanActivateSkill(tp) 
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil)
		and Duel.CheckLocation(tp,LOCATION_FZONE,0)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per duel flag
	Duel.RegisterFlagEffect(ep,id,0,0,0)
	--Ask player to choose a card to place on field
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	--Place that card on the field
	if not tc then return end
	Duel.PlaceFieldSpell(tc,tp)
end

function s.filter(c)
	return c:IsFieldSpell() and not c:IsForbidden()
end