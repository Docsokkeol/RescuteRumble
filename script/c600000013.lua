--Master of Logistics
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
	--Here that means that the condition on either of the two effs are met
	return s.mcon(tp) or s.pcon(tp)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Ask user which effect to use
	local op=Duel.SelectEffect(tp,{s.mcon(tp),aux.Stringid(id,0)},{s.pcon(tp),aux.Stringid(id,1)})
	--If they chose to move, run mop, if they chose to change position, run pop
	if op==1 then
		s.mop(tp)
	end
	if op==2 then
		s.pop(tp)
	end
end

--Filter function to determine if legal target for the move eff is on board
function s.mfilter(c)
	return true
end

--Condition function of the move effect, here it requires the player being able to activate a skill,
--the player not having used the effect this turn, there being a legal target, 
--and there being an empty zone to move to
function s.mcon(tp)
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
		and Duel.IsExistingMatchingCard(s.mfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
--Operation function of the move effect
function s.mop(tp)
	--Have user target exactly 1 card that passes the filter, and store it as tc
	local tc=Duel.SelectMatchingCard(tp,s.mfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	--If there is a targeted card
	if tc then
		--Have the user choose the zone for it to move to, and move it there
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
		Duel.MoveSequence(tc,math.log(Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0),2))
		--Update the once per turn flag
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	end
end

--Filter function to determine if legal target for the position eff is on board
function s.pfilter(c)
	return c:IsCanChangePosition()
end
--Condition function of the position effect, here it requires the player being able to activate a skill,
--the player not having used the effect this turn, and there being a legal target
function s.pcon(tp)
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id+100)
		and Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_MZONE,0,1,nil)
end
--Operation function of the position effect
function s.pop(tp)
	--Have user target exactly 1 card that passes the filter, and store it as tc
	local tc=Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	--If there is a targeted card
	if tc then
		--Change the battle position
		Duel.ChangePosition(tc,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK,true)
		--Update the once per turn flag
		Duel.RegisterFlagEffect(tp,id+100,RESET_PHASE|PHASE_END,0,1)
	end
end