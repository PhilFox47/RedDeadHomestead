-- Technical hints describe the supplied local RSG defaults, not custom player bindings.
-- Confirmation replies explicitly rely on the player's own report.
HHTutorialLessons = {
    {
        id='welcome', name='Welcome to Valentine',
        intro="I'm Walter Whitmore. Used to keep the trains running. Now I help newcomers find their feet. Get acquainted with the town and its ways before you venture far.",
        description='Learn how to interact, use the radial menu, read the HUD and navigate the journal. Visit the marked spot near Amos Reed, then report back to Walter. Practice each lesson and confirm it with him.',
        finish="You've found your bearings. That's more than some folks manage in a lifetime. Come back if you need advice about supplies, horses or clothing.",
        visit=true,
        steps={
            {id='interact', title='Talk and interact', label='Practice Target and dialogue; report back',
             speech="Most folks will talk if you approach them civilly. Take a moment to see what they have to offer.",
             hint='Hold Left Alt while looking at a person or object. Left-click to focus the options; right-click closes the focused list. Up/Down + Enter or 1-9 selects options. E quick-selects the TOP option while targeting. Do not press E blindly outside Target. Dialogue: choose a reply or press 1-9; leave with Esc or Backspace. Try targeting Walter again.',
             confirm='I practiced targeting and selecting a reply.'},
            {id='menus', title='Radial menu and HUD', label='Explore the radial menu and HUD; report back',
             speech="Keep an eye on yourself as well as your surroundings. An exhausted traveller is little use to anyone.",
             hint='Hold F6 to explore the radial menu; release to close. F9 opens HUD settings. Inspect the health, stamina and needs indicators; /togglehudpct toggles percentages. Try /edithud if you want to reposition the HUD. X raises/lowers hands; hold B to point (default bindings).',
             confirm='I explored the radial menu and HUD.'},
            {id='journal', title='Journal, map and route', label='Practice journal, pin and route; report back',
             speech="A good traveller knows where he's headed. Walk over towards Amos Reed and find your way back here.",
             hint='Open chat and enter /quests. Select this quest and Pin it, then use Route to the marked visit objective near Amos. Stay in the marked area until it counts. Use /questhud to toggle the tracker. Use the normal game map to inspect the route. Return here and confirm. Journal key can be assigned in game settings.',
             confirm='I practiced the journal, map and tracker.'},
        }
    },
    {
        id='supplies', name='Bread and Butter',
        intro="Never set out without a bite to eat and something to drink. The general store can see to that. Best learn how to keep track of your provisions.",
        description='Practice buying food or drink, managing the inventory and consuming provisions. Existing supplies are fine; no forced purchase or delivery. Confirm the exercises with Walter.',
        finish="Good. Keep a little spare for the road. Hunger and thirst have a way of catching up with even the cleverest traveller.",
        steps={
            {id='shop', title='Shop for provisions', label='Inspect a shop and obtain supplies; report back',
             speech="The general store is where I'd begin. Mind the prices; a full purse doesn't stay full for long.",
             hint='At a working general store, use its offered interaction to open the shop. Check prices and obtain an affordable food or drink if you need one. If you already have supplies, just inspect the shop. No specific item, price or purchase is required.',
             confirm='I inspected the store and have provisions.'},
            {id='inventory', title='Inventory and hotbar', label='Practice inventory and hotbar; report back',
             speech="A well-packed satchel saves a great deal of fumbling when you need something in a hurry.",
             hint='Default I opens inventory, Z displays the hotbar. Move a usable item into one of the first five slots; default 1-5 uses the corresponding slot. Inspect item information, weight and the available item actions. You need not give away or drop anything valuable.',
             confirm='I practiced organizing my inventory and hotbar.'},
            {id='consume', title='Food and drink', label='Eat or drink and check needs; report back',
             speech="Don't wait until you're ready to fall over. Stop for a meal or a drink when you need it.",
             hint='Use a food or drink through its inventory action or an assigned hotbar slot. Check the relevant hunger/thirst indicator before and after. Use something you already own if possible. Wait until you actually need it rather than wasting supplies. Well and canteen mechanics are not covered yet.',
             confirm='I used provisions and checked the needs indicator.'},
        }
    },
    {
        id='horse', name='A Faithful Companion',
        intro="A horse is worth more than a fine pair of boots out here. Learn to look after yours and it might just look after you.",
        description='Inspect the stable, call and manage a horse, explore its condition and care, and learn about saddlebags. Keep your existing horse and tack. Confirm the exercises with Walter.',
        finish="Treat that animal kindly. A horse remembers a good hand, and a bad one too.",
        steps={
            {id='stable', title='Stable and active horse', label='Inspect stable and manage a horse; report back',
             speech="The stablehand can show you what's available. No sense buying another mount if you've already got a sound one.",
             hint='Use the stable interaction to inspect owned horses and available mounts. Select or retrieve your existing horse if possible. Only purchase one if you want and can afford it. If you cannot obtain a horse yet, leave this quest active and return later.',
             confirm='I inspected the stable and managed my horse.'},
            {id='call', title='Call, ride and dismiss', label='Practice calling and riding a horse; report back',
             speech="Get to know the animal close to town before you take it into the hills.",
             hint='Use the normal whistle control to call your checked-out horse, then mount, ride a short distance and dismount. Target Flee Horse to send it away; the configured flee mode keeps it checked out, so whistle again. /storehorse is a separate command; use the stable to retrieve a stored horse if necessary.',
             confirm='I practiced calling, riding and dismissing my horse.'},
            {id='care', title='Horse care and condition', label='Inspect horse stats and care options; report back',
             speech="Keep an eye on its condition. A horse needs rest and care just as you do.",
             hint='Target your active horse and select Horse Stats, or use /horseinfo nearby. Brush and Feed are Target options rather than the native prompts on this server. Inspect them and use suitable supplies if needed. Horse Actions or /horseaction opens the action menu nearby; try rest, then /horsestop.',
             confirm='I inspected horse condition and practiced care or rest.'},
            {id='tack', title='Tack and saddlebags', label='Inspect tack and learn the saddlebag requirement; report back',
             speech="A saddle and a pair of bags make a long journey easier. Buy only what you need.",
             hint='Inspect tack at the stable. Saddlebags must be fitted to use horse storage on this server. With bags fitted, target Open Saddlebags near your active horse (or use the native Horse Cargo B prompt when shown). If you have no bags, inspect the requirement and return without buying any. Avoid confusing this contextual B prompt with the pointing control.',
             confirm='I understand tack and the saddlebag requirement.'},
        }
    },
    {
        id='clothing', name='Dressed for the Frontier',
        intro="A change of clothes can do a traveller a world of good. You'll want something suited to the weather and the work.",
        description='Find a working wardrobe, try clothing or an outfit, and learn to keep your preferred outfit available. No purchase is required. Confirm the exercises with Walter.',
        finish="Looking presentable won't keep the wolves away, but it does help when you're dealing with people.",
        steps={
            {id='wardrobe', title='Find a wardrobe', label='Open a working wardrobe; report back',
             speech="Find somewhere you can change in peace. Take a look at what you've already got.",
             hint='Use the wardrobe interaction that works on your server. Inspect the clothing and outfit options. This lesson does not assume a particular wardrobe location, menu key, shop stock or price.',
             confirm='I found and opened a wardrobe.'},
            {id='outfit', title='Change and restore an outfit', label='Practice changing clothing or an outfit; report back',
             speech="Try a different outfit before the next journey. Keep something familiar for when you want to change back.",
             hint='Use the available wardrobe options to change an owned garment or outfit. If the menu offers saving or loading outfits, try it; keep or restore your preferred clothes. Do not delete an outfit or buy anything just to complete the lesson.',
             confirm='I practiced changing or restoring my outfit.'},
        }
    }
}
