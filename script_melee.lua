-- =========================================================
-- KNIFE AND BRASS KNUCKLES WORK (option meleeItems)
-- Classic's gear menu (and the trench supply list) sells a knife ("increase
-- damage in hth by up to 25", trench: "bayonet, +25 damage") and brass
-- knuckles ("increase hth skill by 10") for 1 TP each. Vanilla only sets
-- dude.knife / dude.brass = 1 and draws their icon on the tooltip: cqc()
-- never reads either, so both are paid for and do nothing.
-- (The brass knuckles found as loot are a different thing: they add 10 to
-- hthDamage and do work.)
-- qm.toml patches cqc() (urb_engine.lua) to ask these two: the knife adds
-- randNbr(25) damage to a hit, the knuckles add 10 to the attack roll, the
-- same way vanilla's commando bonus does (attack only, not the parry).
-- =========================================================
local HF = happiFixes

function HF.meleeSkill(attacker, aSkill)
    if attacker and attacker.brass == 1 and HF.on("meleeItems") then
        return aSkill + 10
    end
    return aSkill
end

function HF.meleeDamage(attacker, damage)
    if attacker and attacker.knife == 1 and HF.on("meleeItems") then
        return damage + randNbr(25)
    end
    return damage
end
