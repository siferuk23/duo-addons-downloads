"""Original Duo world-PvP levelling priorities, reviewed against Forever's 2027-01-02 trees.

These are not imported FLB, Pawn, or PvP leaderboard builds. Each list is an
ordered preference within a specified tree; the generator enforces point gates
and prerequisites and exhausts an explicit budget. Milestones are listed high
so they are purchased as soon as legal. /N optionally limits a talent's ranks.
"""
def phase(tree,budget,priorities):
    return (tree,budget,priorities.split("|"))
def build(main,secondary,required=(),prefix=(),note=""):
    return dict(phases=[main,*secondary],must=list(required),prefix=list(prefix),note=note)
B={}
def add(cls,spec,main,second,must=(),prefix=(),note=""):
    B.setdefault(cls,{})[spec]=build(main,second,must,prefix,note)

# Druid: mobility / gap-close and controllable shift resources early. Cat
# and bear deliberately have distinct capstones and different late talents.
add("druid","feral",phase(2,35,"Shifting Power|Feral Charge|Feral Swiftness|Brutal Impact|Predatory Discipline|Leader of the Pack|Savage Fury|Shredding Attacks|Predatory Strikes|Rend and Tear|Ferocity|Furor|Sharpened Claws|Blood Frenzy|Natural Instinct"),
    [phase(3,16,"Nature's Focus|Heart of the Wild|Natural Shapeshifter|Naturalist|Bloom")],
    ("Shifting Power","Feral Charge","Feral Swiftness","Brutal Impact","Predatory Discipline"),note="Cat mobility, efficient attacks, interrupt, powershifts and self-heal support.")
add("druid","bear",phase(2,35,"Primal Bite|Feral Charge|Feral Swiftness|Brutal Impact|Leader of the Pack|Natural Instinct|Lacerate|Natural Reaction|Thick Hide|Feral Instinct|Savage Fury|Ferocity|Furor|Sharpened Claws|Predatory Strikes"),
    [phase(3,16,"Heart of the Wild|Natural Shapeshifter|Nature's Focus|Naturalist")],
    ("Primal Bite","Feral Charge","Natural Reaction"),note="Durable bear plus mobility; not the fastest solo cat route.")
add("druid","balance",phase(1,33,"Moonkin Form|Insect Swarm|Nature's Reach|Improved Entangling Roots|Nature's Splendor|Nature's Grace|Eclipse|Overgrowth|Moonglow|Nature's Majesty|Starlight Wrath|Genesis|Moon and Stars|Dreamstate"),
    [phase(2,11,"Feral Charge|Feral Swiftness|Brutal Impact|Furor|Ferocity"),phase(3,7,"Nature's Focus|Heart of the Wild|Natural Shapeshifter")],
    ("Moonkin Form","Nature's Reach","Improved Entangling Roots","Feral Charge"),note="Range, roots and interrupts; later mobility dip.")
add("druid","restoration",phase(3,33,"Wild Growth|Nature's Swiftness|Swiftmend|Bloom|Living Spirit|Nature's Focus|Heart of the Wild|Natural Shapeshifter|Naturalist|Improved Rejuvenation|Gift of Nature|Reflection|Tranquil Spirit"),
    [phase(2,18,"Feral Charge|Feral Swiftness|Brutal Impact|Furor|Ferocity|Thick Hide|Savage Fury")],
    ("Wild Growth","Swiftmend","Nature's Swiftness","Feral Charge"),note="Duo healer: instant healing and escape toolkit; slower solo.")

# Hunter: pet control, marksman burst and kiting, distinct ranged trap
# hybrid versus melee Survival (Predator's Edge and Mongoose Bite capstone).
add("hunter","beastmastery",phase(1,34,"Bestial Wrath|Intimidation|Bestial Swiftness|Pathfinding|Spirit Bond|Frenzy|Summon Hawk|Focused Fire|Ferocity|Unleashed Fury|Deadly Aspects|Endurance Training|Improved Mend Pet|Bestial Discipline"),
    [phase(2,17,"Improved Concussive Shot|Hawk Eye|Improved Stings|Lethal Attacks|Efficiency|Careful Aim")],
    ("Bestial Wrath","Intimidation","Bestial Swiftness","Improved Concussive Shot"),note="Pet control, mobility, kill pressure and health sustain.")
add("hunter","marksmanship",phase(2,32,"Sniper Shot|Scatter Shot|Trueshot Aura|Mortal Shots|Hawk Eye|Improved Concussive Shot|Improved Stings|Careful Aim|Lethal Attacks|Efficiency|Rapid Killing|Improved Arcane Shot"),
    [phase(3,19,"Deterrence|Counterattack|Improved Wing Clip|Entrapment|Survivalist|Improved Tracking|Deflection|Surefooted")],
    ("Sniper Shot","Scatter Shot","Hawk Eye","Improved Concussive Shot","Deterrence"),note="Ranged burst and trap / root control.")
add("hunter","survival",phase(3,22,"Deterrence|Counterattack|Strider Kick|Improved Wing Clip|Entrapment|Survivalist|Surefooted|Improved Tracking|Deflection|Resourcefulness|Clever Traps"),
    [phase(2,29,"Scatter Shot|Trueshot Aura|Hawk Eye|Improved Concussive Shot|Mortal Shots|Improved Stings|Careful Aim|Lethal Attacks|Efficiency|Improved Arcane Shot")],
    ("Deterrence","Improved Wing Clip","Entrapment","Scatter Shot"),note="Ranged trap/kiting hybrid deliberately skips melee capstone.")
add("hunter","survivalmelee",phase(3,34,"Lacerating Strikes|Strider Kick|Deterrence|Counterattack|Expose Prey|Predator's Edge|Improved Wing Clip|Savage Strikes|Surefooted|Resourcefulness|Entrapment|Deflection|Improved Tracking|Survivalist|Lightning Reflexes"),
    [phase(1,17,"Bestial Swiftness|Pathfinding|Focused Fire|Deadly Aspects|Endurance Training|Unleashed Fury")],
    ("Lacerating Strikes","Strider Kick","Deterrence","Predator's Edge"),note="Melee weave / melee Hunter: movement, defenses, bite and pet support.")

# Mage: early defensive/control points and sustained questing. Frost has
# Ice Block on row 4 and Cold Snap on row 5 in current Forever.
add("mage","frost",phase(3,34,"Ice Barrier|Cold Snap|Ice Block|Ice Lance|Improved Frost Nova|Frostbite|Permafrost|Shatter|Fingers of Frost|Frost Channeling|Arctic Reach|Improved Frostbolt|Ice Shards|Precision|Frost Warding|Improved Cone of Cold"),
    [phase(1,17,"Improved Counterspell|Arcane Shielding|Magic Absorption|Arcane Concentration|Wand Specialization|Arcane Resilience|Improved Channeling")],
    ("Ice Barrier","Ice Block","Cold Snap","Improved Counterspell","Frostbite"),note="Kiting, root-and-shatter bursts and improved interrupt.")
add("mage","fire",phase(2,34,"Combustion|Critical Mass|Blast Wave|Heating Up|Pyroblast|Impact|Burning Soul|Flame Throwing|Ignite|Improved Fire Blast|Incineration|Accelerant|Master of Elements|Fire Power"),
    [phase(3,17,"Ice Block|Improved Frost Nova|Frostbite|Permafrost|Improved Frostbolt|Precision|Frost Warding")],
    ("Combustion","Blast Wave","Impact","Ice Block"),note="Burst, stun procs, pushback resistance and later Ice Block.")
add("mage","arcane",phase(1,34,"Arcane Power|Presence of Mind|Improved Counterspell|Arcane Blast|Arcane Shielding|Magic Absorption|Arcane Concentration|Arcane Wrath|Missile Barrage|Arcane Impact|Arcane Mind|Wand Specialization|Arcane Resilience|Improved Channeling|Arcane Instability"),
    [phase(3,17,"Ice Block|Improved Frost Nova|Frostbite|Permafrost|Precision|Improved Frostbolt|Frost Warding")],
    ("Arcane Power","Presence of Mind","Improved Counterspell","Ice Block"),note="Instant burst and interrupt, mana efficiency and defensive Frost dip.")

# Paladin: early mana management, mitigation, stuns and control.
add("paladin","holy",phase(1,33,"Light's Vigil|Holy Shock|Divine Favor|Oath of Light|Illumination|Reverence|Healing Light|Spiritual Focus|Purifying Power|Infusion of Light|Improved Seals|Holy Conduit|Holy Power|Boundless Light|Divine Strength"),
    [phase(2,18,"Improved Hammer of Justice|Guardian's Favor|Sacred Duty|Divine Intellect|Redoubt|Toughness|Anticipation")],
    ("Light's Vigil","Holy Shock","Improved Hammer of Justice","Spiritual Focus"),note="Duo healer: pushback protection, instant pressure and stun/support.")
add("paladin","protection",phase(2,34,"Shieldsworn|Holy Shield|Improved Hammer of Justice|Guardian's Favor|Templar's Bulwark|Swift Judgement|Stoicism|Toughness|Shield Specialization|Redoubt|Divine Intellect|Sacred Duty|Improved Righteous Fury|Reckoning|Anticipation"),
    [phase(3,17,"Seal of Command|Pursuit of Justice|Unyielding Faith|Benediction|Improved Judgement|Conviction|Deflection")],
    ("Shieldsworn","Holy Shield","Improved Hammer of Justice","Pursuit of Justice"),note="Shield-oriented survival with movement and fear resistance.")
add("paladin","retribution",phase(3,34,"Unsealed Wrath|Repentance|Seal of Command|Pursuit of Justice|Unyielding Faith|Vindication|Vengeance|Improved Judgement|Sanctified Judgement|Conviction|Benediction|Deflection|Two-Handed Weapon Specialization|Sacred Arbiter|Champion of the Light"),
    [phase(2,17,"Improved Hammer of Justice|Guardian's Favor|Precision|Divine Intellect|Redoubt|Sacred Duty|Toughness")],
    ("Unsealed Wrath","Seal of Command","Repentance","Pursuit of Justice","Improved Hammer of Justice"),note="Questing damage, mobility, fear resistance and stuns.")

# Priest: early wands or Spirit Tap, shield/fear, burst or healer utility.
add("priest","discipline",phase(1,34,"Power Infusion|Penance|Soul Warding|Improved Power Word: Shield|Martyrdom|Inner Focus|Meditation|Improved Mana Burn|Mental Agility|Wand Specialization|Twin Disciplines|Power in Light|Mental Strength|Renewed Hope|Divine Aegis|Improved Inner Fire"),
    [phase(3,17,"Improved Psychic Scream|Blackout|Spirit Tap|Shadow Reach|Mind Flay|Improved Shadow Word: Pain|Shadow Focus")],
    ("Power Infusion","Penance","Improved Power Word: Shield","Improved Psychic Scream"),prefix=[("Wand Specialization",2)],note="Duo shields, mana and fear; wand efficiency while levelling.")
add("priest","holy",phase(2,33,"Prayer of Mending|Spirit of Redemption|Holy Binding|Blessed Recovery|Spell Warding|Holy Nova|Improved Renew|Holy Specialization|Divine Fury|Twilight Focus|Spiritual Guidance|Improved Healing|Spiritual Healing|Inspiration|Litany of Light"),
    [phase(1,18,"Improved Power Word: Shield|Martyrdom|Inner Focus|Meditation|Wand Specialization|Twin Disciplines|Power in Light|Mental Strength")],
    ("Prayer of Mending","Spirit of Redemption","Blessed Recovery","Improved Power Word: Shield"),prefix=[("Wand Specialization",2)],note="Duo healer: sustained healing plus shields and wand damage.")
add("priest","shadow",phase(3,34,"Shadowform|Silence|Vampiric Embrace|Mind Flay|Improved Psychic Scream|Devouring Contagion|Shadow Reach|Spirit Tap|Blackout|Improved Shadow Word: Pain|Improved Mind Flay|Shadow Focus|Darkness|Shadow Weaving|Improved Mind Blast|Dark Inspiration"),
    [phase(1,17,"Improved Power Word: Shield|Martyrdom|Meditation|Inner Focus|Wand Specialization|Twin Disciplines|Mental Strength|Power in Light")],
    ("Shadowform","Silence","Vampiric Embrace","Improved Psychic Scream","Improved Power Word: Shield"),prefix=[("Wand Specialization",2)],note="Sustain, stun/fear/silence, Shadowform and shielding.")

# Rogue: poison damage, sustained combat, control sub and distinct dagger
# Ambush opener. Remorseless Attacks is deliberately early in Ambush.
add("rogue","assassination",phase(1,34,"Mutilate|Venom|Cold Blood|Improved Kidney Shot|Improved Gouge|Vigor|Blood Splatter|Relentless Strikes|Malice|Remorseless Attacks|Vile Poisons|Improved Poisons|Lethality|Ruthlessness|Seal Fate"),
    [phase(2,17,"Improved Sprint|Improved Kick|Riposte|Deflection|Lightning Reflexes|Efficient Strikes|Coup de Grace|Precision")],
    ("Mutilate","Venom","Cold Blood","Improved Sprint"),note="Daggers and poison pressure, stun and escape.")
add("rogue","combat",phase(2,34,"Adrenaline Rush|Blade Flurry|Improved Kick|Improved Sprint|Riposte|Endurance|Deflection|Efficient Strikes|Coup de Grace|Lightning Reflexes|Precision|Weapon Expertise|Aggression|Dual Wield Specialization|Hack and Slash|Flash of Steel"),
    [phase(1,17,"Improved Gouge|Cold Blood|Remorseless Attacks|Malice|Vigor|Relentless Strikes|Ruthlessness|Improved Poisons")],
    ("Adrenaline Rush","Blade Flurry","Improved Kick","Improved Sprint","Riposte"),note="Sustained kill speed, parry/disarm, interrupt and escape.")
add("rogue","subtlety",phase(3,34,"Death Mark|Preparation|Hemorrhage|Ghostly Strike|Premeditation|Dirty Tricks|Elusiveness|Quick Getaway|Initiative|Master of Deception|Camouflage|Setup|Serrated Blades|Dirty Deeds|Heightened Senses|Opportunity|Improved Ambush|Boot Knife"),
    [phase(2,17,"Improved Kick|Improved Sprint|Endurance|Lightning Reflexes|Efficient Strikes|Coup de Grace|Precision|Deflection")],
    ("Death Mark","Preparation","Premeditation","Improved Sprint","Improved Kick"),note="Control/escape Subtlety, flexible weapon style. Use Ambush for dagger opener.")
add("rogue","ambush",phase(3,35,"Death Mark|Preparation|Ghostly Strike|Premeditation|Initiative|Improved Ambush|Opportunity|Elusiveness|Camouflage|Master of Deception|Hemorrhage|Dirty Tricks|Quick Getaway|Serrated Blades|Boot Knife|Dirty Deeds|Heightened Senses"),
    [phase(1,16,"Cold Blood|Improved Gouge|Remorseless Attacks|Malice|Vigor|Blood Splatter|Lethality|Ruthlessness")],
    ("Opportunity","Improved Ambush","Initiative","Ghostly Strike","Premeditation","Preparation","Remorseless Attacks","Cold Blood"),prefix=[("Opportunity",5),("Improved Ambush",3),("Remorseless Attacks",2)],note="Main-hand dagger. Max direct opener damage/crit, repeat Ambush, then Cold Blood.")
add("rogue","ambush_pve",phase(3,35,"Death Mark|Ghostly Strike|Premeditation|Initiative|Preparation|Hemorrhage|Improved Ambush|Opportunity|Camouflage|Serrated Blades|Boot Knife|Master of Deception|Elusiveness|Dirty Deeds|Dirty Tricks|Quick Getaway"),
    [phase(1,16,"Cold Blood|Remorseless Attacks|Malice|Vigor|Blood Splatter|Lethality|Ruthlessness|Improved Slice and Dice|Improved Gouge")],
    ("Opportunity","Improved Ambush","Initiative","Ghostly Strike","Premeditation","Remorseless Attacks","Cold Blood"),prefix=[("Opportunity",5),("Improved Ambush",3),("Remorseless Attacks",2)],note="Dagger questing variant: damage, combo points, faster stealth and kill chaining.")

# Shaman: shock, movement and pushback; Ghost Wolf is now a tier-four
# Enhancement talent, never a level-15 assumption.
add("shaman","elemental",phase(1,34,"Lightning Mastery|Call of Thunder|Earthbound|Eye of the Storm|Elemental Warding|Elemental Focus|Lightning Overload|Elemental Alacrity|Reverberation|Convection|Concussion|Elemental Reach|Elemental Fury|Trial by Fire|Call of Flame"),
    [phase(2,17,"Improved Ghost Wolf|Earth's Grasp|Guardian Totems|Shamanistic Focus|Ancestral Knowledge|Thundering Strikes|Mental Dexterity|Anticipation")],
    ("Lightning Mastery","Eye of the Storm","Elemental Warding","Improved Ghost Wolf"),note="Caster pressure, pushback protection, later indoor Wolf.")
add("shaman","enhancement",phase(2,34,"Rage of the Farseer|Improved Ghost Wolf|Stormstrike|Shamanistic Focus|Spirit Weapons|Improved Stormstrike|Mental Quickness|Maelstrom Weapon|Flurry|Mental Dexterity|Earth's Grasp|Thundering Strikes|Guardian Totems|Ancestral Knowledge|Elemental Weapons|Anticipation|Toughness"),
    [phase(1,17,"Elemental Warding|Elemental Focus|Reverberation|Convection|Concussion|Elemental Alacrity")],
    ("Rage of the Farseer","Stormstrike","Improved Ghost Wolf","Shamanistic Focus"),note="Melee burst, shocks and escape; indoor Wolf once its tier opens.")
add("shaman","restoration",phase(3,33,"Riptide|Healing Way|Nature's Swiftness|Mana Tide Totem|Water Shield|Healing Focus|Tidal Focus|Improved Healing Wave|Natural Grace|Mindfulness|Ancestral Healing|Tidal Mastery|Restorative Totems|Purification|Totemic Focus"),
    [phase(2,18,"Improved Ghost Wolf|Earth's Grasp|Guardian Totems|Ancestral Knowledge|Thundering Strikes|Shamanistic Focus|Anticipation|Toughness")],
    ("Riptide","Nature's Swiftness","Water Shield","Improved Ghost Wolf"),note="Duo healer: instant casts, mana, later mobility.")

# Warlock: DoT sustain, pets and fear, caster burst. PvP-specific demon
# control stays separate from Affliction. Drain Life buffs included in review.
add("warlock","affliction",phase(1,34,"Wrack|Siphon Life|Curse of Exhaustion|Amplify Curse|Fel Concentration|Nightfall|Improved Corruption|Improved Life Tap|Grim Reach|Soul Harvest|Improved Drains|Improved Bane of Agony|Pandemic|Soul Siphon|Suppression|Shadow Mastery|Malevolence"),
    [phase(2,17,"Fel Domination|Master Summoner|Improved Sayaad|Demonic Embrace|Fel Vitality|Demonic Aegis|Improved Voidwalker|Unholy Power")],
    ("Wrack","Siphon Life","Curse of Exhaustion","Fel Domination","Improved Corruption"),note="Instant DoTs, slows, drain sustain and emergency pet summon.")
add("warlock","demonology",phase(2,34,"Demonic Pact|Soul Link|Fel Domination|Master Summoner|Demonic Sacrifice|Improved Sayaad|Improved Felhunter|Demonic Embrace|Fel Vitality|Demonic Aegis|Improved Voidwalker|Unholy Power|Master Demonologist|Demonic Knowledge|Demonic Energies|Improved Health Funnel"),
    [phase(1,17,"Improved Corruption|Fel Concentration|Improved Life Tap|Grim Reach|Improved Drains|Soul Harvest|Suppression")],
    ("Demonic Pact","Soul Link","Fel Domination","Master Summoner","Improved Corruption"),note="Pet durability and fast resummon with instant DoTs and drain.")
add("warlock","destruction",phase(3,34,"Incinerate|Bane of Havoc|Conflagrate|Shadowburn|Pyroclasm|Intensity|Molten Skin|Aftermath|Destructive Reach|Bane|Ruin|Fire and Brimstone|Agonizing Flames|Shadow and Flame|Cataclysm|Improved Shadow Bolt"),
    [phase(2,17,"Fel Domination|Master Summoner|Improved Sayaad|Demonic Embrace|Fel Vitality|Demonic Aegis|Improved Voidwalker|Unholy Power")],
    ("Incinerate","Shadowburn","Conflagrate","Molten Skin","Fel Domination"),note="Burst, disruption, mitigation and pet control.")

# Warrior: stance mobility, anti-kite and rage economy; actual Forever
# names (Improved Tactical Mastery, not old Tactical Mastery).
add("warrior","arms",phase(1,34,"Mortal Strike|Sweeping Strikes|Spearing Strike|Improved Hamstring|Anger Management|Improved Tactical Mastery|Improved Charge|Improved Overpower|Deep Wounds|Impale|Improved Rend|Deflection|Bloodthrill|Two-Handed Weapon Specialization|Weaponmaster|Improved Heroic Strike"),
    [phase(2,17,"Piercing Howl|Blood Craze|Enrage|Cruelty|Lingering Rage|Unbridled Wrath|Booming Voice")],
    ("Mortal Strike","Sweeping Strikes","Improved Hamstring","Improved Tactical Mastery","Piercing Howl"),note="MS, stance swaps, anti-kite and sustain.")
add("warrior","fury",phase(2,34,"Bloodthirst|Death Wish|Reckless Swings|Piercing Howl|Blood Craze|Improved Intercept|Flurry|Enrage|Furious Precision|Cruelty|Lingering Rage|Unbridled Wrath|Dual Wield Specialization|Improved Berserker Rage|Gore Drinker|Improved Whirlwind"),
    [phase(1,17,"Anger Management|Improved Tactical Mastery|Improved Charge|Improved Overpower|Deep Wounds|Deflection|Improved Rend|Improved Heroic Strike")],
    ("Bloodthirst","Death Wish","Piercing Howl","Improved Intercept","Improved Tactical Mastery"),note="Sustain and chase, with stance control.")
add("warrior","protection",phase(3,34,"Shield Slam|Concussion Blow|Last Stand|Improved Shield Bash|Improved Disarm|Iron Will|Improved Revenge|Master of Defense|Shield Specialization|Improved Bloodrage|Improved Thunder Clap|Anticipation|Defiance|Focused Rage|Vanguard|Bastion"),
    [phase(1,17,"Anger Management|Improved Tactical Mastery|Improved Charge|Improved Overpower|Deep Wounds|Deflection|Improved Rend|Improved Heroic Strike")],
    ("Shield Slam","Concussion Blow","Last Stand","Improved Shield Bash","Iron Will","Improved Tactical Mastery"),note="Shield pressure, stun/interrupt, disarm and defensive cooldown.")

