--Elf Tutor
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill procedure
	aux.AddSkillProcedure(c,1,false,s.flipcon,s.flipop)
end

--Function to determine if the skill can be flipped
function s.flipcon(e,tp,eg,ep,ev,re,r,rp)
	--Check once per turn clause
	if Duel.GetFlagEffect(ep,id)>0 then return end
	--Return activation condition
	--Here those are if turn player can activate a skill, they haven't used this effect this turn, 
	--they have a target, and they have enough cards in hand to pay cost
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil)
		and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,nil)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)
	--Update the once per turn flag
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then
		if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEDOWN,true) then
			tc:SetStatus(STATUS_SET_TURN,true)
			Duel.ConfirmCards(1-tp,tc)
			Duel.RaiseEvent(tc,EVENT_SSET,e,0,tp,tp,0)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
			local td=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
			if #td>0 then
				Duel.DisableShuffleCheck()
				Duel.BreakEffect()
				Duel.SendtoDeck(td,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
			end
			
		end
	end
end

--Filter function to determine if legal target is on board
function s.filter(c)
	--Limit Code isn't being treated as an equip trap, so added an exception
	return (c:IsEquipTrap() or c:IsCode(86607583)) and c:IsSSetable()
end

