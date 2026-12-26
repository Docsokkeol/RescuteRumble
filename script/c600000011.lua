--Flip Gyroscope
--Rescute Rumble Custom Skill
--Scripted by Docsokkeol
local s,id=GetID()
function s.initial_effect(c)
	--Add skill procedure, flips immediatedly, once per duel
	aux.AddSkillProcedure(c,3,false,nil,nil)
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_STARTUP)
	e1:SetCountLimit(1)
	e1:SetRange(0x5f)
	e1:SetLabel(0)
	e1:SetOperation(s.flipop)
	c:RegisterEffect(e1)
end

--Function that handles the operation of the activation
function s.flipop(e,tp,eg,ep,ev,re,r,rp)
	--Flip the card over
	Duel.Hint(HINT_SKILL_FLIP,tp,id|(1<<32))
	--Show the card activation
	Duel.Hint(HINT_CARD,tp,id)

	--OPT flips can't be destroyed
	local c=e:GetHandler()
	--local e1=Effect.CreateEffect(c)
	--e1:SetType(EFFECT_TYPE_FIELD)
	--e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	--e1:SetRange(0x5f)
	--e1:SetTargetRange(LOCATION_MZONE,0)
	--e1:SetCountLimit(1)
	--e1:SetValue(function(_,_,r) return r&REASON_BATTLE==REASON_BATTLE end)
	--e1:SetTarget(function(_,c) return c:IsType(TYPE_FLIP) end)
	--Duel.RegisterEffect(e1,tp)
	
	--Flips face-down after resolution
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(0x5f)
	e2:SetCondition(s.fcon)
	e2:SetOperation(s.fop)
	Duel.RegisterEffect(e2,tp)
end

--Function to check if condition of the flip face-down effect is met
function s.fcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=re:GetHandler()
	--Effect passes the filter if it is a flip effect, the monster is controlled by the owner of the skill, and is face up, 
	--and this effect haven't been applied to a monster with the same name
	--Enneacrafts have flip effs that are incorrectly coded as trigger effs, so an exception is made
	return (re:IsHasType(EFFECT_TYPE_FLIP) or (tc:Setcode()==SET_ENNEACRAFT and re:IsHasType(EFFECT_TYPE_TRIGGER_F)))
		and tc:GetControler()==tp
		and tc:IsFaceup()
		and not tc:IsStatus(STATUS_BATTLE_DESTROYED)
		and Duel.GetFlagEffect(tp,id)==0
		--and Duel.GetFlagEffect(tp,id+tc:GetOriginalCode())==0
end

--Function to handle the operation of the flip face-down effect
function s.fop(e,tp,eg,ep,ev,re,r,rp)
	--Get the card that activated
	local cf=re:GetHandler()

	--If no such card, return with no effect
	if not cf then return end
	--Ask user if they want to flip the card back down, and do so if they say yes
	if Duel.SelectEffectYesNo(tp,cf,aux.Stringid(id,0)) then
		Duel.ChangePosition(cf,POS_FACEDOWN_DEFENSE)
		--After the effect has been applied, register a flag that the effect has been applied this turn
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
		--Duel.RegisterFlagEffect(tp,id+cf:GetOriginalCode(),RESET_PHASE|PHASE_END,0,1)
	end
end