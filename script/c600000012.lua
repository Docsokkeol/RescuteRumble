--Geminize Oversummon
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill procedure
	aux.AddSkillProcedure(c,1,false,s.flipcon,s.flipop)
end

--Function to determine if the skill can be flipped
function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	--Return activation condition
	--Here those are if turn player can activate a skill, they haven't used this effect this turn, 
	--and they have space on the board, and enough cards remaining in deck
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>3
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	--Reveal the top 4 cards
	Duel.ConfirmDecktop(tp,4)
	--Save those 4 in a group, and filter with s.filter
	local g=Duel.GetDecktopGroup(tp,4):Filter(s.filter,nil,e,tp)
	--Get the count of open monster zones
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	--If g had more than 0 cards
	if #g>0 then
		--If there are no zones to summon to, send the cards to grave
		--if ft<=0 then
		--	Duel.SendtoGrave(g,REASON_EFFECT)
		--If there are more zones than cards to summon
		--elseif ft>=#g then
		--	--For each card in the group, summon it, and apply the cannot attack this turn restriction
		--	for tc in g:Iter() do
		--		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		--			local e1=Effect.CreateEffect(e:GetHandler())
		--			e1:SetDescription(3206)
		--			e1:SetType(EFFECT_TYPE_SINGLE)
		--			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		--			e1:SetCode(EFFECT_CANNOT_ATTACK)
		--			e1:SetReset(RESETS_STANDARD_PHASE_END)
		--			tc:RegisterEffect(e1)
		--		end
		--	end
		--	Duel.SpecialSummonComplete()
		--If there is a non-zero amount of zones, but fewer than the number of cards to be summoned
		--else
			--Have the user choose which monsters to summon
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local sg=g:Select(tp,0,1,true)
			--Loop over those, summon them, and apply the cannot attack this turn restriction
			tc=sg:GetFirst()
			--for tc in sg:Iter() do
				if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetDescription(3206)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
					e1:SetCode(EFFECT_CANNOT_ATTACK)
					e1:SetReset(RESETS_STANDARD_PHASE_END)
					tc:RegisterEffect(e1)
				end
			--end
			--Remove the summoned monsters from the group, and send the rest to grave
			g:Sub(sg)
			--Duel.SendtoGrave(g,REASON_EFFECT)
			Duel.SpecialSummonComplete()
			if tc:IsType(TYPE_GEMINI) then
				Duel.Summon(tp,tc,true,nil)
			end
		--end
	end
	--Shuffle, and apply the can only summon from ed once restriction to tp
	Duel.ShuffleDeck(tp)
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.spcon)
	e2:SetOperation(s.spop)
	e2:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e2,tp)

end

--Filter function to determine if target is legal
function s.filter(c,e,tp)
	return (c:IsType(TYPE_NORMAL) or c:IsType(TYPE_GEMINI))
		and c:IsLevelBelow(4)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

--Functions to handle the one summon from extra for the turn
function s.cfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_EXTRA)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(_,c) return c:IsLocation(LOCATION_EXTRA) end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end