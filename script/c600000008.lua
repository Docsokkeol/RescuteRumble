--Ultimate Seance
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add the Skill procedure
	aux.AddContinuousSkillProcedure(c,4,false,true)
	--Create the normal summon effect
	local e1=Effect.CreateEffect(c)
	--It's a quick effect that can activate freely
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	--It summons
	e1:SetCategory(CATEGORY_SUMMON)
	--Can be activated when this card is in the S/T zone
	e1:SetRange(LOCATION_SZONE)
	--Sets the activation condition, cost, and limits to once per chain
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetCountLimit(2)
	e1:SetHintTiming(0,TIMING_BATTLE_END)
	--Sets targets and operation of the effect
	e1:SetTarget(s.nstg)
	e1:SetOperation(s.flipop)
	--Register the effect
	c:RegisterEffect(e1)
	
	--Create the immunity effect
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_SZONE,0)
	e2:SetTarget(function(e,c) return c:IsFaceup() and c:IsCode(id) end)
	e2:SetValue(function(e,te) return te:GetOwner()~=e:GetOwner() end)
	c:RegisterEffect(e2)

	--Add an activity counter for how many non-spirits were special summoned this turn
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c) return c:IsType(TYPE_SPIRIT) end)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
	--Ask user to pick a valid card to summon
	local sc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
	if sc then
		--Summon the card
		Duel.Summon(tp,sc,true,nil)
		--Apply a special summoning restriction to the player
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_OATH)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		--Exclude Spirits from the restriction
		e1:SetTarget(function(e,c) return not c:IsType(TYPE_SPIRIT) end)
		--Remove the restriction at the end phase
		e1:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
	
end

--Function to handle activation restriction
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local tn=Duel.GetTurnPlayer()
	--Allow activation if in correct phase (owner's main/opponents battle), and
	--a legal target exists, and they haven't special summoned non-spirits
	return ((tn==tp and Duel.IsMainPhase()) or (tn~=tp and Duel.IsBattlePhase())) 
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND,0,1,nil)
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
end

--Cost function
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:HasFlagEffect(id) and Duel.CheckLPCost(tp,500) end
	c:RegisterFlagEffect(id,RESET_CHAIN,0,1)
	Duel.PayLPCost(tp,500)
end

--Filter function
function s.filter(c)
	return c:IsType(TYPE_SPIRIT) and c:IsSummonable(true,nil)
end

--Target function
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND,0,1,nil) end
end