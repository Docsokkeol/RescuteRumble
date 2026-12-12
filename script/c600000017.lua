--Ancient Sprout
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
	--if they have a monster to move, and if they have a zone to move it to
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
		and Duel.GetLP(tp)>=9000
		and Duel.IsPlayerCanDraw(tp,1)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	
	Duel.PayLPCost(tp,2000)
	Duel.Draw(tp,1,REASON_EFFECT)
end