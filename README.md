# THE OUTLAW: AFTER DARK

An original open-world driving and city-life game built with **Godot 4**. This project is separate from GLOBAL SOCCER LEAGUE 27.

## Current foundation
- Godot 4 project configured for the mobile-friendly Compatibility renderer.
- Starter city block plus connected outer streets, larger buildings and a small public park.
- Six walking pedestrian characters with varied clothing colours, layered body parts, shoes and swinging-limb walk cycles; four looping ambient traffic cars.
- Third-person player with a more detailed procedural humanoid silhouette, outfit, hair, accessories, shoes and walk/run limb animation.
- Drivable starter car with acceleration, reverse, braking, steering, wheel animation and chase camera.
- Starter vehicle garage with selectable paint colours, rim finishes and adjustable ride height / stance.
- Downtown Motors showroom with three fictional vehicle performance profiles, cash purchases, owned-vehicle selection and saved dealership inventory.
- Character creator with selectable outfit colours, skin-tone presets, three hairstyle looks and accessories; appearance is saved locally.
- Threads clothing store with five outfit collections, earned-cash purchases, wardrobe ownership and saved outfit selection.
- Safehouse property with a permanent purchase option, one-night room rental, enterable interior, bedroom/living-room furniture, warm lighting, sleep interaction and local progress save.
- Articulated player placeholder with separate arms and legs, shoes, and a lightweight procedural idle/walk cycle.
- Refined starter hatchback exterior with mirrors, side trim, bumpers, rear spoiler and animated five-spoke alloy wheels.
- Android touch HUD with movement, look, sprint/brake and enter/exit controls.
- Fictional district load-shedding events that switch streetlights off and on, then restore power.
- Three playable city jobs: courier run, taxi trip and park crew.
- Job kiosks, destination markers, cash wallet, rewards and on-screen objectives.

## Run it
1. Install Godot 4.3 or newer.
2. Clone this repository.
3. In Godot, choose Import and select this folder's `project.godot`.
4. Press F5 to run the main scene.

## Controls
- WASD / Arrow keys: Move and drive
- C: Open or close vehicle customisation while near the car or driving
- P: Open or close character creation
- F near Threads clothing store or Android CLOTHING SHOP button: Browse and purchase outfits
- H near the safehouse or Android HOME / PROPERTY button: Buy or rent a home, sleep and save progress
- Android: tap CHARACTER to edit your look
- E near Downtown Motors or the Android DEALERSHIP button: Open the showroom
- Buy vehicles with cash earned from city jobs; purchased vehicles remain owned after restarting
- Shift: Sprint
- E: Interact, start/finish a job, or enter/exit the starter car
- Hold right mouse button: Capture mouse and look around
- Escape: Release mouse
- Android: on-screen touch controls appear automatically; use GARAGE / CUSTOMISE near the starter car

## Roadmap
1. Test and tune the new job loop and vehicle handling in Godot.
2. Add more traffic behavior, pedestrian variety and connected neighbourhoods.
3. Add more jobs, fictional story missions and city activities.
4. Expand the vehicle garage with more car models, wheel designs and saved builds; then add properties and travel systems.
5. Explore multiplayer only after the single-player foundation is stable.

## Design principles
- Original world, characters, missions and branding.
- No advertisements.
- Build a compact, playable foundation first; expand in tested milestones.
- Fictional missions are for entertainment and do not provide real-world criminal instructions.

A polished, enormous open world with the scale and fidelity of a major AAA release takes a large team and years of production. This project will grow through smaller playable milestones, with performance considered for Android from the beginning.

**Testing note:** Character creator scripts have been committed to GitHub and repository files re-fetched for verification. Godot runtime testing remains pending.

### Traffic signals
- Four animated traffic signals cycle through red, green, and amber at the starter intersection.
- Traffic signal heads are connected to the city power group and go dark during simulated load-shedding, then return when power is restored.

### Night-time building windows
- City buildings now have warm emissive window panes on their visible sides.
- Window glow follows the accelerated day/night cycle and switches off during simulated load-shedding.
- Street lamps and building windows share the same night-light state, while traffic signals remain connected to district power.


### Player profile and saving
- Player wallet, completed job count and selected outfit are saved locally in `user://outlaw_save.cfg`.
- Three outfit colour presets can be cycled with `C` on keyboard.
- The profile HUD displays job progress and the selected outfit.


### Traffic signal behaviour
- Ambient traffic reads the intersection signal phase and slows to a stop before the junction on red and amber.
- Rear brake lights glow while vehicles wait, then traffic accelerates smoothly when the signal turns green.

 
### Pedestrian conversations
- Walk close to a pedestrian to see an interaction prompt; press E or tap the mobile INTERACT button to start a short conversation.
- Only the nearest pedestrian responds, preventing overlapping conversations when several people are nearby.
- Pedestrians briefly face the player and display lightweight ambient dialogue above their heads.


### Vehicle collection garage
- Dealership panel includes a MY GARAGE collection view listing owned vehicles and marking the active ride.
- Selecting an owned vehicle saves the active vehicle profile; owned vehicles remain stored in the local vehicle save.


### City performance workshop
- Performance workshop located in the starter city district; open with U or the Android PERFORMANCE WORKSHOP button when nearby.
- Engine upgrades improve acceleration, handling upgrades improve steering response, and brake upgrades increase braking strength.
- Each category has three paid levels; wallet deductions and upgrade levels are saved locally in `user://outlaw_workshop.cfg`.


### Vehicle damage and repair
- Vehicle obstacle impacts at speed reduce condition and reveal staged exterior damage marks; ordinary road contact does not count as impact.
- Reduced condition limits vehicle acceleration and top speed.
- The Auto Care repair bay restores condition and base handling/performance for $450, using the city-job wallet.
- Open with R on PC or the Android AUTO REPAIR button near the repair bay while in the vehicle.


### Fuel stations and refuelling
- A Fuel Stop is located in the district at the marked pump.
- Driving consumes fuel; the vehicle starts with a full 100% tank.
- When the tank reaches 0%, the engine no longer accelerates until fuel is added.
- Add 25% fuel for $75 or fill the tank, paying $3 per percentage point needed.
- Use F on PC or the Android FUEL STOP button near the pump while inside the car.


### City police patrols
- Two fictional police patrol cars circulate along the outer district roads as ambient traffic.
- Patrol vehicles have alternating roof lights and obey the traffic signal system through the shared traffic-car controller.
- This is ambient city-life activity; there is no player pursuit or real-world evasion mechanic.


### Hospital and emergency services
- A City Hospital landmark has been added to the outer district, with a marked entrance, medical cross and front windows.
- An ambient ambulance drives along an outer district road with alternating emergency lightbar effects.
- Emergency services are currently city-life scenery and traffic; interactive treatment and rescue missions are planned for a later milestone.


### Airport and passport travel
- Outlaw International Airport terminal and runway landmark added to the outer district.
- Passport office issues a saved in-game passport for $300 using the city wallet.
- Three fictional destinations are available from the flight desk, each with its own ticket fare and arrival point.
- Flights require an issued passport and enough in-game cash; travel saves wallet changes and relocates the player to the destination hub.
- This is an in-game travel system with fictional destinations, not a real border or travel guide.
- Android players can open the flight desk with the AIRPORT / FLIGHTS button when at the terminal; keyboard players use E nearby.


### Airport terminal interior
- Added a check-in hall with three counters and screens, a seating area, departure information board and three gate markers.
- Four passenger NPCs now move around the terminal as ambient airport activity.
- A marked two-stand apron and a parked original passenger-aircraft model add airport scale.
- Airport ground-service vehicles, luggage carts and a simple boarding bridge fill out the aircraft stand.
- Flight booking now uses a short boarding countdown before moving the player to the selected fictional destination.
- Airport passengers reuse the game's procedural pedestrian character system and remain fictional background characters.


### Airport check-in and boarding experience
- Added a clearly marked security checkpoint arch and luggage scanner as airport scenery.
- Airport travelers can select a destination, complete check-in and receive a fictional boarding-pass code before boarding.
- Boarding now requires a passport, a selected flight and a completed check-in; the gate displays a short acceptance countdown before travel.
- Added two ambient airport staff NPCs near the check-in and gate areas. Security is represented as a simple, friendly game checkpoint without real-world screening or bypass instructions.


### City police and public safety centre
- Added a public-facing City Police & Public Safety building in the outer district, with an open-front reception hall, service counters, information board and a marked public entrance.
- Two procedural staff NPCs provide ambient activity around the reception area.
- Players can open the public desk nearby with E or the mobile INTERACT button, read community information and register a visit saved to the local profile.
- This is a fictional civic-service location for role-play and community interactions; it does not simulate real police procedures or provide real-world law-enforcement guidance.


### Interactive City Hospital
- Reworked the hospital landmark into an open-front interior with a reception counter, visitor waiting seats, two simple patient beds, privacy screens and interior lighting.
- Added three ambient medical staff NPCs and retained the looping ambulance as an exterior city-life vehicle.
- Players can open hospital reception nearby with E or the mobile INTERACT button, read patient-service information and register a visit saved locally in `user://outlaw_hospital.cfg`.
- Hospital services are fictional role-play interactions, not medical advice or a real emergency service.


### Grand City Mall
- Added a new multi-level procedural mall in the expanded civic district, with an upper balcony, escalator-style stairs, storefronts, seating, display counters and ambient customer NPCs.
- Threads Fashion, Tech Hub and City Cafe offer small fictional purchases using the in-game cash wallet.
- Players can open the mall menu with E or the Android INTERACT button while nearby.
- The mall's current architecture and props are procedural starter geometry; detailed art assets and runtime tuning remain future work.

### City Justice Centre and fictional custody storyline
- Added a public courtroom with judge's bench, defence and prosecution desks, gallery seating and ambient visitors.
- The role-play case flow includes a fictional arrest/case opening, a hearing with a judge, defence lawyer and prosecutor, and a timed custody sentence that begins after the hearing.
- A supervised recreation group lets the character meet people and build friendships during the story.
- The storyline focuses on fair hearings and respectful social support; bullying is not depicted as entertainment. Custody is a fictional game mechanic, not a simulation of real legal procedure.

### Metro Police and Moshate Security road patrols
- Added ambient metro-police patrol cars and fictional Moshate Security vehicles to the expanded district roads.
- Patrol vehicles follow set traffic routes as background city activity. They do not pursue the player or provide real-world enforcement or evasion instructions.
- Moshate Security is represented as a fictional in-game company identity.

### Hospital check-up and recovery stay
- Hospital reception now offers a short check-up and recovery stay with a timed completion message.
- Medical care remains a simple, non-graphic fictional interaction; the game does not depict injections or real medical procedures.

## City detention role-play
- City Detention Centre with a visible reception area, simple cell-room layout and supervised recreation space.
- Optional fictional eight-minute custody stay, with a timer and return to the saved entry location when complete.
- Recreation friendship interaction and visitor-request activity.
- This is fictional game role-play, not a simulation of real detention procedures.

### Court-to-detention connection
- Completing the fictional court hearing now transfers the player character directly to the City Detention Centre.
- The court's sentence duration is passed to the detention timer, so both locations use the same in-game custody period.
- The character returns to the location outside the facility when the sentence timer completes.


### NPC friendships and city reputation
- Pedestrian conversations now build a saved friendship score for each named NPC; familiar characters greet the player differently as the friendship grows.
- Each NPC remembers how many conversations they have had with the player, even after restarting the game.
- Regular positive conversations gradually build a shared city reputation score.
- Relationship progress is stored locally in `user://outlaw_relationships.cfg`.
- This is the first social-life foundation; deeper NPC schedules, relationship choices and story consequences remain future work.


### NPC daily routines and city life
- Pedestrians now read the accelerated in-game clock and change their activity labels as the day moves through morning, daytime, evening and night.
- Four lightweight routine profiles add variety: commuters, park walkers, shop workers and students.
- Walking pace and route direction adjust at different times of day, so the streets feel less static.
- Walk near a pedestrian to see their current activity alongside the conversation prompt.
- Routines use the existing day/night clock and lightweight procedural movement to keep the feature suitable for the mobile-friendly foundation.


### City story missions
- Added a persistent three-chapter city story with an in-world mission board, objective HUD and glowing destination markers.
- The opening chapter asks the player to meet a community coordinator at the park, deliver a support package to City Hospital, and take event documents to Outlaw International Airport.
- Completing chapters rewards in-game cash through the existing city wallet; mission progress and the active objective are saved locally in `user://outlaw_story.cfg`.
- Start or resume the next chapter at the CITY STORY board using E or the Android INTERACT button. Reach the blue destination marker and interact to complete each chapter.
- This first story arc focuses on community activities and safe fictional missions. Additional chapters, dialogue scenes and cinematic sequences can be added later.


### Story characters and dialogue scenes
- Added three named story contacts who appear in the city: Thandi Mokoena at the mission board, Kabelo Dlamini near City Hospital and Zola Naidoo near the airport.
- Story contacts use the existing procedural pedestrian characters and can also be approached for ordinary NPC conversations.
- Mission introductions and completion scenes now use a dialogue panel with speaker names, sequential lines and a Continue button.
- Keyboard E and the Android INTERACT control advance dialogue; mission objectives begin after the introduction and rewards are paid after the completion conversation.
- Dialogue is original fictional writing. These are lightweight in-engine scenes rather than pre-rendered cinematics or voice-acted sequences.


## Five new gameplay modules
- **Opening sequence:** a first-launch, three-card cinematic-style introduction with keyboard, mouse and touch controls; it can be advanced or skipped and is remembered locally.
- **District event bulletin:** rotating community-market, city-showcase, evening-life and neighbourhood clean-up announcements.
- **Side activities:** three optional gold-marker activities around the park, mall and airport, each with an in-game cash reward. Completed activities cannot be claimed repeatedly during the same session.
- **Achievement manager:** checks city-job, story-chapter and friendship milestones, awards one-time cash bonuses and saves unlocked achievements locally.
- **Player emotes:** a mobile EMOTE button and keyboard G cycle through wave, cheer and thumbs-up gestures using the player's articulated arm pivots.

**Controls added:** G = cycle player emotes; mobile players can tap EMOTE. The opening sequence accepts E / Enter / Space, mouse click or touch to advance; Escape skips it.

**Implementation note:** These are lightweight procedural/in-engine systems using the existing project foundation. They are committed and wired into the city startup, but Godot runtime testing has not yet been performed. Visual fidelity, timing, mobile layout and save interactions still need an in-engine QA pass.


## Five more player and world systems
- **Golden city tokens:** eight collectible tokens across the district, each awarding $75 once; collection state is saved locally.
- **Landmark discovery:** five named city locations trigger a discovery notice and are saved in the local profile.
- **District compass:** a compact directional compass and player coordinate readout.
- **Player profile panel:** press K to view wallet balance, completed city jobs and story chapter progress.
- **Pause menu:** Escape opens a pause overlay with Resume, Player Profile and Quit to Desktop controls.

These systems are procedural additions to the existing city. Godot runtime testing remains pending; pause/input handling, collectible positions and mobile layout need in-engine QA.


### Locked Vision Production startup splash
- Added a full-screen green-and-white **LOCKED VISION PRODUCTION** studio splash at application startup.
- The emblem is drawn as original in-engine vector artwork inspired by the supplied studio mark, so no external image asset is required.
- The splash fades in, holds briefly, then fades out to reveal the existing **THE OUTLAW: AFTER DARK** story introduction.
- It appears on each fresh game launch; the story introduction retains its separate once-only save behaviour.
- This is a lightweight studio ident, not a Unity engine dependency or a pre-rendered video.
- Godot runtime testing remains pending, including mobile aspect-ratio and transition checks.


## Expanded city and everyday transport update
- **Connected outer neighbourhoods:** the walkable ground footprint now extends beyond the original downtown area, with additional perimeter roads, twelve procedural building blocks and three small green pocket parks.
- **District population:** six additional pedestrian route pairs extend ambient foot traffic into the new neighbourhoods.
- **Traffic density:** four additional ambient vehicle routes extend traffic along the outer connector roads.
- **City bus:** an original procedural public bus follows a loop route across the expanded city and pauses briefly at each end of its route.
- **Weather cycle:** clear, cloudy and misty conditions rotate during play, adjusting ambient light, sun intensity and distance fog.
- **District signage:** five readable road signs identify Downtown, Northside Residential, East Market District, Airport Connector and West Industrial.
- **Public parking markings:** simple marked parking bays and public-parking signs have been added around key destinations.
- **City radio interface:** press J to open the fictional in-game radio selector and cycle between four station identities. This is a station-selection UI; it does not stream licensed music or audio.

**Controls added:** J = open/close City Radio; use the on-screen arrows to change station.

**Implementation note:** The new city geometry, bus, weather, signs, parking and radio systems are procedural Godot systems. Repository commits and file retrieval have been checked, but Godot runtime testing remains pending. In particular, the expanded map needs collision, route, mobile performance, weather-property and UI layout QA. The bus is a lightweight loop-route prototype, not a full traffic-aware public transport simulation.


## GPS, navigation and city-life expansion
- **City GPS:** cycle through Downtown, City Hospital, International Airport, Grand City Mall and Northside Park using G; the GPS displays destination distance and a visible in-world beacon. On-screen previous/next buttons are included.
- **Mini-map HUD:** a compact top-right district map marks the player, key roads and major destinations.
- **Vehicle dashboard:** when driving, a lower-left dashboard displays live speed in km/h, fuel percentage and vehicle condition.
- **Vehicle headlights:** the starter vehicle now has two front spotlights that can be toggled with L on keyboard or the Android HEADLIGHTS button.
- **Transport hubs:** taxi rank, Northside bus stop, airport shuttle and mall pick-up point have marked signs and waiting pads.
- **Street market:** three procedural market stalls add a produce stand, general market and street-goods stall to the East Market area.

**New controls:** G = next GPS destination; L = toggle vehicle headlights; Android HEADLIGHTS button = toggle vehicle headlights.

**Implementation and QA note:** These are procedural gameplay/UI additions. GitHub commits and file retrieval are checked, but no Godot runtime test has been performed. GPS destination placement, minimap scaling, vehicle light rendering, Android HUD overlap and new landmark placement still require in-engine QA. The minimap is currently a schematic district map, not a turn-by-turn road-routing system.


## Streetscape and city-life expansion
- **Street furniture:** six procedural public benches and four litter bins add everyday detail around parks and pedestrian routes.
- **Bus shelters:** three marked shelters have been added at Northside, Airport Link and South Market stops.
- **City billboards:** three original branded signs advertise Moshate Security, Grand City Mall and Outlaw International.
- **Pedestrian crossings:** six sets of high-visibility zebra crossing markings have been placed at central and district roads.
- **Expanded city jobs:** Airport Shuttle pays $650 for the market-to-airport route; Northside Delivery pays $425 for a community supply delivery.
- **Reactive brake lights:** the starter vehicle's rear brake lamps brighten when the player brakes or slows to a stop using reverse input.

**Implementation note:** These are procedural world and gameplay additions. The new scripts are integrated into the world loader and the job definitions have been expanded. GitHub file commits and retrieval are checked; Godot runtime testing remains pending. Landmark placement, collision, lighting, job distances, and mobile performance still need in-engine QA.


## Vehicle lighting and commercial district update
- **Turn indicators:** the starter vehicle now has animated front and rear amber indicator lamps. Press Z for left and X for right; press the same direction again to switch the indicator off. Android has separate left and right signal buttons.
- **Hazard flashers:** press V to toggle both sides together.
- **Reverse lamps:** two white rear lamps illuminate when reverse is selected at low speed.
- **Commercial storefronts:** added three original district shop exteriors: Corner Mart (groceries), Threads (streetwear) and City Cuts (barber). These are currently visual landmarks; full shop interiors and purchase interactions are a separate future feature.

**Controls:** Z = left indicator; X = right indicator; V = hazard flashers. Android LEFT SIGNAL and SIGNAL RIGHT buttons control turn indicators.

**QA note:** The vehicle lighting and storefront scripts are committed and integrated. Repository file retrieval has been checked. Godot runtime testing is still pending, including indicator blink timing, Android button layout, lamp visibility, and storefront placement. The new storefronts are exterior scenery, not yet enterable shops.


## Interactive commercial district
- **Corner Mart:** approach the store and press E or Android INTERACT to open a purchase menu for City Snack ($15), Water Bottle ($10) or Travel Pack ($45).
- **Threads:** purchase Street Tee ($120), City Hoodie ($240) or Premium Jacket ($390).
- **City Cuts:** purchase Fresh Cut ($65), Style Update ($95) or Premium Cut ($140).
- Purchases deduct money from the existing CityJobs wallet and save purchase counts locally in `user://outlaw_shop_purchases.cfg`.
- Threads purchases now apply and save a matching character outfit: Street Tee uses City Athletic, City Hoodie uses Sunset Hoodie, and Premium Jacket uses Golden Hour.
- City Cuts purchases now apply and save the matching hairstyle: Fresh Cut (Low Fade), Style Update (Curl Top) and Premium Cut (Buzz Cut).
- Shop menus show the current wallet balance and explain when the player needs more cash. Corner Mart purchases are still recorded only; consumable effects are not implemented yet. Store interiors are not yet enterable.

**QA note:** The shop interaction script is integrated into the world loader and uses the existing CityJobs wallet. GitHub changes are checked by re-fetching files; Godot runtime testing remains pending. Proximity, UI layout, wallet persistence and Android interaction still need in-engine QA.


### Taxi passenger pickup and drop-off
- City Taxi now spawns a visible fictional passenger at a dedicated pickup point after the job is accepted.
- The player must reach the passenger and interact before the drop-off destination becomes active.
- The passenger is removed from the pickup point after boarding; the destination marker and HUD switch to the drop-off stage.
- Payment is awarded only after reaching the drop-off point and interacting. The taxi job reward remains $500.
- This is a lightweight passenger-job prototype; passenger seating inside vehicle models and runtime testing remain future work.


### Vehicle collection and driving feel update
- Downtown Motors now offers five fictional vehicle setups: City Hatch, Street Sport, Grand Tourer, Northstar SUV and Rally RS.
- Each purchasable setup has its own price, paint, acceleration, top speed, reverse response, braking, steering and coasting characteristics.
- Vehicle steering input is smoothed, and steering sensitivity reduces as speed rises to make high-speed cornering more controlled.
- Vehicle profiles apply their handling values when selected from the dealership; ownership and active selection continue to save locally.
- These are distinct handling profiles on the current shared procedural starter-car mesh, not five separate detailed 3D vehicle models. Runtime testing in Godot remains pending.


### Vehicle cabin and driver display update
- Added a visible procedural cabin with front seats, rear seat shapes, dashboard fascia, illuminated centre display, centre console and a steering wheel that turns with player steering input.
- Expanded the driving HUD into a driver display with live speed, fuel, vehicle condition, a simulated gear indicator and estimated engine RPM bar.
- Cabin geometry is a lightweight visual prototype inside the existing shared car mesh; it is not a fully modelled or animated interior, and no first-person cockpit camera is included yet.
- Godot runtime testing remains pending.


### Driving camera options
- Added three prototype driving views: **CHASE** (the existing follow camera), **HOOD** (a close forward-facing view) and **COCKPIT** (a first-person-style view positioned inside the current procedural cabin).
- Press **B** while driving to cycle views; Android players can use the **CAMERA / VIEW** touch button. The camera returns to the chase view when exiting and re-entering the vehicle.
- The cockpit view is a camera-placement prototype using the existing simple cabin geometry; detailed interior assets, mirrors, animated instruments and runtime camera tuning remain future work.
- GitHub file retrieval can verify the committed code, but Godot runtime testing has not yet been performed.


### Three-mode driving camera update
- Added three selectable vehicle views: third-person chase, close hood view and a prototype cockpit view positioned near the driver's seat.
- Keyboard **B** cycles the driving camera modes while inside a vehicle.
- Android HUD includes a **CAMERA / VIEW** button that cycles the same modes.
- Camera mode resets to the chase view when entering or leaving a vehicle; the driving HUD remains available.
- The cockpit view uses the current simple procedural cabin geometry. It is a camera prototype, not a finished first-person interior or animated driver experience.
- GitHub files were re-fetched to verify the camera-mode logic and mobile button wiring. Godot runtime testing remains pending; camera clipping, visibility through the windshield, touch-look behaviour and mobile layout need in-engine QA.

### Animated vehicle door entry and exit
- Added separate hinged front-door panels and window sections to the starter vehicle.
- Entering the car now opens the driver-side door, transitions the character into the cabin, activates the driving camera, then closes the door.
- Exiting is allowed while the vehicle is nearly stopped; the door opens, the character appears beside the vehicle, and the door closes.
- Keyboard **E** and the Android **INTERACT / CAR** button use the same transition. Repeated interaction is ignored while a door animation is in progress.
- This is a lightweight procedural animation prototype. Character walking-to-door motion, detailed door handles/hinges and collision-aware door clearance remain future polish. Godot runtime testing remains pending.

### Character slide-in and slide-out vehicle transitions
- Vehicle entry and exit now include a short eased character movement between the nearby standing position and the driver's seat area while the door is open.
- The character is temporarily held out of physics/collision during the scripted transition, then hidden for driving or restored beside the vehicle after exiting.
- The movement uses a small vertical arc to soften the transition rather than an instant position snap.
- This remains a procedural transition prototype: it does not yet use a full skeletal sit/stand animation, hand-on-door interaction or foot placement. Godot runtime testing remains pending.
