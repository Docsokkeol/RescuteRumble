--Counter Mitosis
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
	--Return activation condition, 
	--Here those are if turn player can activate a skill, they haven't used this effect this turn, and if at least 1 card on board passes the filter 
	return aux.CanActivateSkill(tp)
		and not Duel.HasFlagEffect(tp,id)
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
	s.cost(e,tp,eg,ep,ev,re,r,rp,1)
	--Count the number of legal targets
	local gc=Duel.GetMatchingGroupCount(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	--Have user target a number of cards (from 1 to 1) that passes the filter on either players board, and store them as tg
	local tg=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	--If there is a targeted card
	if #tg > 0 then
		--Loop over all the targeted cards
		for tc in tg:Iter() do
			--Get a list of the counters the targeted card holds
			local counterlist=tc:GetAllCounters()
			--Loop over the list of counters, and add the amount of that counter that it already holds (doubling the count)
			for key,value in pairs(counterlist) do
				tc:AddCounter(key,value,true)
			end
		end
	end
end

--Filter function to determine if legal target is on board
function s.filter(c)
	--First check if a card has any counters
	if Card.HasCounters(c) then
		--If it does, make a list of all the counters on it
		local counterlist=c:GetAllCounters()
		--Loop through the list, and check if the card can add any of that counter
		--Return true if any valid counter is found
		for key,value in pairs(counterlist) do
			if Card.IsCanAddCounter(c,key,value,true) then return true end
		end
	end
	--Any other case is false
	return false
end

--Cost function
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	--If we're checking if we can pay the cost, return true if there is a discardable card in tp's hand
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	--If we're applying cost, discard a card from tp's hand
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST|REASON_DISCARD,nil)
end