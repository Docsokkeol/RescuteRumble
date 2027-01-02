--Scripture of the Fiends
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
		and Duel.GetLP(tp)>=500
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	--Pay cost
	--Duel.PayLPCost(tp,500)
	--Declare a card
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)
	s.announce_filter={TYPE_EXTRA,OPCODE_ISTYPE,OPCODE_NOT}
	local ac=Duel.AnnounceCard(tp,s.announce_filter)
	
	Duel.ConfirmDecktop(tp,1)
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	
	if tc:IsCode(ac) then
		local dc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil):GetFirst()
		Duel.Destroy(dc,REASON_EFFECT)
	else Duel.SetLP(tp,Duel.GetLP(tp)-500)
	end

	Duel.ShuffleDeck(tp)
end

function s.filter(c)
	return true
end