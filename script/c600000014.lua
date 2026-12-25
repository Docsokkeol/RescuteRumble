--DNA Injection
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
	
	--Have user declare a race (type) and attribute
	local race=Duel.AnnounceRace(tp,1,RACE_ALL)
	local attr=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL)

	--If user haven't done so this duel, ask if they wish to apply it to all cards they control
	if not Duel.HasFlagEffect(tp,id+100) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		--Set the once per duel flag
		Duel.RegisterFlagEffect(tp,id+100,0,0,0)
		local tg=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,nil)
		--Loop over each face-up monster on users field
		for tc in tg:Iter() do
			--If chosen race is different from the current race of tc, change it
			if tc:IsRaceExcept(race) then
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetCode(EFFECT_CHANGE_RACE)
				e1:SetValue(race)
				e1:SetReset(RESETS_STANDARD_PHASE_END)
				tc:RegisterEffect(e1)
			end
			--If chosen attribute is different from the current attribute of tc, change it
			if tc:IsAttributeExcept(attr) then
				--Change its Attribute
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
				e2:SetValue(attr)
				e2:SetReset(RESETS_STANDARD_PHASE_END)
				tc:RegisterEffect(e2)
			end

		end

		--Add hint that the once per duel eff has been used
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e3:SetDescription(aux.Stringid(id,1))
		e3:SetTargetRange(1,0)
		Duel.RegisterEffect(e3,tp)
		
		return
	end

	--Have user target exactly 1 card that passes the filter, and store it as tc
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	--If there is a targeted card
	if tc then
		--If chosen race is different from the current race of tc, change it
		if tc:IsRaceExcept(race) then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_CHANGE_RACE)
			e1:SetValue(race)
			e1:SetReset(RESETS_STANDARD_PHASE_END)
			tc:RegisterEffect(e1)
		end
		--If chosen attribute is different from the current attribute of tc, change it
		if tc:IsAttributeExcept(attr) then
			--Change its Attribute
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
			e2:SetValue(attr)
			e2:SetReset(RESETS_STANDARD_PHASE_END)
			tc:RegisterEffect(e2)
		end
	end
end

--Filter function to determine if legal target is on board
function s.filter(c)
	return c:IsFaceup()
end