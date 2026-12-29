/datum/belly_data/basic/shadekin
	escapechance = 25
	digestchance = 0

	emote_lists = list(
			DM_HOLD = list(
				"The walls gently squeeze against you. The wet sounds of shifting flesh against your form fill the air.",
				"The hot, humid air rushes around you for a moment as the creature urps. The walls clench in around you for a moment, before relaxing again.",
				"Your body is soaked in the fluids that cling to the churning walls. They squeeze across your form gently, conforming to your shape.",
				"You can feel the world around you shift and sway as the creature moves! The flesh is stretchy, doughy. You can sink into it a little ways before it bounces back, curling you into a small shape."
			),
			DM_DIGEST = list(
				"The walls slop thick slime across your body! It tingles briefly before the sting and ache sets in!",
				"The sound of your body slipping and sliding against the powerfully churning stomach fills the air!",
				"The grip of that stomach is harsh. Eagerly mushing and rubbing that slime into your body in attempts to break you down!",
				"The intense churning and grinding jostles your around within the thick slime as you're slowly broken down!"
			),
			DM_ABSORB = list(
				"The walls cling to you awfully close... It's almost like you're sinking into them.",
				"You can feel the walls press in tightly against you, clinging to you possessively!",
				"It almost feels like you're sinking into the soft, doughy flesh!",
				"You can feel the walls press in around you. Almost molten, so squishy!!"
			),
		DM_DRAIN = list(
				"The walls churn down on you heavily!! It's hard to move!",
				"You can feel yourself getting weaker with every moment! The doughy walls sap your strength!",
				"You're practically smothered in the oppressive heat of the creature's stomach!",
				"It's hot, wet and tight!"
			),
		DM_HEAL = list(
				"The walls pulse against you almost rhythmically. It feels nice, almost like a massage.",
				"You're gently squeezed in pleasant warmth, softly churned.",
				"The doughy feel of the heavy flesh clinging to you makes you feel a little stronger with every passing moment.",
				"The flesh caresses across your body gently as you're held."
			),
		)
	digest_messages_prey = list(
			"Your body is steadily softened more and more over time! Eventually you pass out. The creature's stomach rumbles powerfully as you are reduced to paste, processed for energy!",
			"The creature's slimy gut lets out a heavy groan as you're slowly melted away. Gushing deeper through the creature.",
			"The stinging and aching gives way to numbness as you're slowly smothered out. Your body is steadily reduced to nutrients and energy for the creature to continue on its way.",
			"The chaos of being digested fades as you're snuffed out by a harsh clench! You're steadily broken down into a thick paste, processed and absorbed by the predator!"
		)

/datum/belly_data/basic/shadekin/red
	desc = "You slip past pointy triangle teeth and down the slick, \
			slippery gullet of the creature. It's warm, and the air is thick. You can hear \
			its body squelch and shift around you as you settle into its stomach! Thick digestive \
			enzymes cling to you within that dark space, tingling and stinging immediately! The weight of \
			the doughy walls press in around you instantly, churning you up as you begin to digest!"

/datum/belly_data/basic/shadekin/red/rakshasa
	desc = "You're floating in a warm, viscous goop, too dark to see. \
			Your efforts to find light have failed. Darkness consumes you. \
			Rakshasa's gelatenous body squeezes over your form, leaving no inch unmolested. \
			The hot goop you float in makes it hard to breathe; all consuming of space and light.  \
			Your body feels hot, growing weaker, more tired. Draining. Darkness coming. \
			You struggle to stay awake while floating helplessly in the goo."

/datum/belly_data/basic/shadekin/red/New(mob/owner)
	return

/datum/belly_data/basic/shadekin/blue
	desc = "You slip past pointy triangle teeth and down the slick, \
			slippery gullet of the creature. It's warm, and the air is thick. You can hear its body \
			squelch and shift around you as you settle into its stomach! It's oddly calm, and very dark. \
			The doughy flesh rolls across your form in gentle waves. The aches and pains across your form slowly begin to \
			diminish, your body is healing much faster than normal! You're also soon soaked in harmless slime."
	digest_mode = DM_HEAL
	escapechance = 75

/datum/belly_data/basic/shadekin/blue/rivyr
	desc = "Blue flesh gleams in the fading light as you slip down the little mar's gullet! \
			Gooey flesh and heat surrounds your form as you're tucked away into the darkness of her stomach! Thick slimes cling \
			to you, but they seem to be harmless. The organ gently churns around you, clinging to your shape and forcing \
			you to curl up a bit. You can feel her rub at you some through the layers of flesh and fluff, while aches \
			and pains begin to fade away across your body."

/datum/belly_data/basic/shadekin/blue/luna
	desc = "Dark blue flesh fills your vision as you slip past the Shadekin's tongue and into the darkness \
			of her gullet. The flesh around you seems squishy and pliable and malleable to say the least, warmth rolling up \
			your body as the humid air rises across the deeper you slide into the darkness of her stomach. As you splash \
			inside, you curl up comfortably inside the walls that churn and squeeze around you, any fidgeting quickly \
			subdued by the strength of the walls, and any movement of your predator seems to coax a light sway from \
			your current prison. The slime inside stuck fairly well, though harmless - your aches and pains slowly soothing \
			up and fading away."

/datum/belly_data/basic/shadekin/blue/muninn
	desc = "You're stuck in a warm, tight stomach. \
			A blue glow, as soft as the walls surrounding you, illuminates the cramped chamber. \
			Muninn's walls gently squeeze over your form, like a tight, yet comfortable hug. \
			The gut itself was relatively dry, only slightly damp. \
			As Muninn ambles along, you'd gently sway within. It's quite the nice place to stay for a while."

/datum/belly_data/basic/shadekin/blue/roti
	desc ="You stare into Roti's maw as he moves it towards your head, putting it in and tasting your sweet delicious chocolately flavor. \
			Wet saliva covers your head as he pushes you inward, gulping down your head and shoulders into his pulsating throat. It pulses and eases you downward towards your destination \
			cramming your torso into his maw and taking wet SCHLURP, GLUK, to get it down and up to your waist. Roti continues to taste you all over wanting that succulent flavor \
			to himself. Another loud wet swallow and down goes your waist into his hungry maw, lifting up the legs high into the sky while allowing gravity and his gulps \
			to send you packing away into his chubby gut that now expands to fit you inside of the wet chamber. At least you were safe for now that is."

/datum/belly_data/basic/shadekin/blue/New(mob/owner)
	return

/datum/belly_data/basic/shadekin/purple
	desc = "You slip past pointy triangle teeth and down the slick, slippery gullet of the creature. \
			It's warm, and the air is thick. You can hear its body squelch and shift around you as you settle into its stomach! \
			It's relatively calm inside the dark organ. Wet and almost molten for how gooey your surroundings feel. \
			You can feel the doughy walls cling to you possessively... It's almost like you could sink into them. \
			There is also an ominous gurgling from somewhere nearby..."
	digest_mode = DM_HOLD
	digestchance = 25
	absorbchance = 25

/datum/belly_data/basic/shadekin/purple/zylas
	desc = "You are trapped in a cramped tight space. The color purple seems to dominate your vision. \
			His walls rolled over your form as you lay trapped in his depths. There wasnt a drop of fluid in sight inside that	\
			stomach. Instead, you could feel your energy slowly draining away over time, like... he was leeching off you."

/datum/belly_data/basic/shadekin/purple/muninn
	desc = "You're stuck in a warm, tight stomach. \
			A purple glow, as soft as the walls surrounding you, illuminates the cramped chamber. \
			Muninn's walls gently squeeze over your form, like a tight hug. \
			The gut itself was relatively dry, only slightly damp.  \
			It didn't seem that Muninn was digesting you. More like... sapping your energy and making you feel tired. \
			A nap in this comfortable chamber wouldn't be the worst thing, would it?"

/datum/belly_data/basic/shadekin/purple/anno
	desc = "You're stuck in a warm, tight stomach. \
			A purple glow, as soft as the walls surrounding you, illuminates the cramped chamber. \
			Anno's stomach walls squeeze and hug over your form somewhat tightly. \
			The gut itself was wetish and slightly slick.  \
			The gut seemed somewhat inviting with the warmth and softness, yet there was an ominous feeling to it with all the noises it made.\
			You'll probably be safe in here. Probably."

/datum/belly_data/basic/shadekin/purple/New(mob/owner)
	return

/datum/belly_data/basic/shadekin/yellow
	desc = "You slip past pointy triangle teeth and down the slick, slippery gullet \
			of the creature. It's warm, and the air is thick. You can hear its body squelch and shift around you \
			as you settle into its stomach! The doughy walls within cling to you heavily, churning down on you, wearing \
			you out!! There doesn't appear to be any actual danger here, harmless slime clings to you, but it's getting \
			harder and harder to move as those walls press in on you insistently!"
	digest_mode = DM_DRAIN
	digestchance = 5

/datum/belly_data/basic/shadekin/yellow/New(mob/owner)
	return

/datum/belly_data/basic/shadekin/green
	desc = "You slip past pointy triangle teeth and down the slick, slippery gullet \
			of the creature. It's warm, and the air is thick. You can hear its body squelch and shift around you \
			as you settle into its stomach! The doughy walls within cling to you heavily, churning down on you, wearing \
			you out!! There doesn't appear to be any actual danger here, harmless slime clings to you, but it's getting \
			harder and harder to move as those walls press in on you insistently!"
	digest_mode = DM_DRAIN
	digestchance = 0

/datum/belly_data/basic/shadekin/green/New(mob/owner)
	return

/datum/belly_data/basic/shadekin/orange
	desc = "You slip past pointy triangle teeth and down the slick, \
			slippery gullet of the creature. It's warm, and the air is thick. You can hear \
			its body squelch and shift around you as you settle into its stomach! Thick digestive \
			enzymes cling to you within that dark space, tingling and stinging immediately! The weight of \
			the doughy walls press in around you instantly, churning you up as you begin to digest!"

/datum/belly_data/basic/shadekin/orange/New(mob/owner)
	return
